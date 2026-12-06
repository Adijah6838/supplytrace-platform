import { defineConfig } from 'vite'
import react from '@vitejs/plugin-react'

export default defineConfig({
  plugins: [react()],
  server: {
    port: 5173,
    proxy: {
      '/api/analytics': { target: 'http://localhost:8082', changeOrigin: true },
      '/api/trace': { target: 'http://localhost:8084', changeOrigin: true },
      '/api': { target: 'http://localhost:8080', changeOrigin: true },
      '/ws': { target: 'ws://localhost:8081', ws: true }
    }
  }
})