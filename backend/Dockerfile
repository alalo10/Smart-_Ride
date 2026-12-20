# ---------- Etapa 1: compilar ----------
FROM eclipse-temurin:21-jdk AS build
WORKDIR /app

# Primero solo lo necesario para descargar librerías (Docker reutiliza este paso si el pom.xml no cambia)
COPY .mvn/ .mvn/
COPY mvnw pom.xml ./
RUN chmod +x mvnw && ./mvnw -q dependency:go-offline

# Después el código, y se genera el .jar
COPY src/ src/
RUN ./mvnw -q package -DskipTests

# ---------- Etapa 2: ejecutar ----------
FROM eclipse-temurin:21-jre
WORKDIR /app

# Usuario sin privilegios y carpeta para las fotos
RUN useradd --system --uid 10001 smartride \
    && mkdir -p /data/fotos && chown smartride /data/fotos

COPY --from=build /app/target/*.jar app.jar
USER smartride
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
