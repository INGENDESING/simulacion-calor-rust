# Dockerfile para desplegar Rust en Render
# GLM-5: Compilacion optimizada para produccion

# Stage 1: Compilacion
FROM rust:1.75-slim as builder

WORKDIR /app

# Copiar archivos de dependencias primero (para cache de Docker)
COPY Cargo.toml ./

# Crear dummy para compilar dependencias
RUN mkdir src && \
    echo "fn main() {}" > src/main.rs && \
    cargo build --release && \
    rm -rf src

# Copiar codigo fuente real
COPY src ./src

# Compilar aplicacion
RUN cargo build --release

# Stage 2: Imagen final (minima)
FROM debian:bookworm-slim

WORKDIR /app

# Instalar dependencias minimas
RUN apt-get update && \
    apt-get install -y ca-certificates && \
    rm -rf /var/lib/apt/lists/*

# Copiar binario compilado
COPY --from=builder /app/target/release/simulacion-calor-rust /app/

# Copiar interfaz HTML
COPY index.html /app/

# Exponer puerto
EXPOSE 8080

# Ejecutar
CMD ["./simulacion-calor-rust"]
