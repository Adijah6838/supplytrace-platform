FROM golang:1.21-alpine AS build
WORKDIR /app
COPY . .
RUN go build -o gateway .

FROM alpine:latest
WORKDIR /app
COPY --from=build /app/gateway .
EXPOSE 8081
CMD ["./gateway"]