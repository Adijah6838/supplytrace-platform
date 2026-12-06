FROM rust:1.75-alpine AS build
RUN apk add --no-cache musl-dev
WORKDIR /app
COPY . .
RUN cargo build --release

FROM alpine:latest
WORKDIR /app
COPY --from=build /app/target/release/genealogy .
EXPOSE 8084
CMD ["./genealogy"]