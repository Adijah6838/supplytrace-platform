package main

import (
"encoding/json"
"log"
"net/http"
"sync"

"github.com/gorilla/websocket"
)

var upgrader = websocket.Upgrader{
CheckOrigin: func(r *http.Request) bool { return true },
}

type Hub struct {
clients   map[*websocket.Conn]bool
broadcast chan []byte
mu        sync.Mutex
}

func newHub() *Hub {
return &Hub{
clients:   make(map[*websocket.Conn]bool),
broadcast: make(chan []byte),
}
}

func (h *Hub) run() {
for {
message := <-h.broadcast
h.mu.Lock()
for client := range h.clients {
err := client.WriteMessage(websocket.TextMessage, message)
if err != nil {
client.Close()
delete(h.clients, client)
}
}
h.mu.Unlock()
}
}

func wsHandler(hub *Hub) http.HandlerFunc {
return func(w http.ResponseWriter, r *http.Request) {
conn, err := upgrader.Upgrade(w, r, nil)
if err != nil {
return
}
hub.mu.Lock()
hub.clients[conn] = true
hub.mu.Unlock()
log.Println("Client connected to WebSocket")
}
}

func broadcastHandler(hub *Hub) http.HandlerFunc {
return func(w http.ResponseWriter, r *http.Request) {
if r.Method != http.MethodPost {
http.Error(w, "Method not allowed", http.StatusMethodNotAllowed)
return
}
var payload map[string]interface{}
if err := json.NewDecoder(r.Body).Decode(&payload); err != nil {
http.Error(w, "Invalid JSON", http.StatusBadRequest)
return
}
msgBytes, _ := json.Marshal(payload)
hub.broadcast <- msgBytes
w.Header().Set("Content-Type", "application/json")
w.Write([]byte(`{"status":"broadcasted"}`))
}
}

func main() {
hub := newHub()
go hub.run()

mux := http.NewServeMux()
mux.HandleFunc("/health", func(w http.ResponseWriter, r *http.Request) {
w.Write([]byte(`{"status":"UP","service":"gateway"}`))
})
mux.HandleFunc("/ws", wsHandler(hub))
mux.HandleFunc("/events", broadcastHandler(hub))

log.Println("gateway listening on :8081")
http.ListenAndServe(":8081", mux)
}