# Etapa 1: compilar el JAR
FROM maven:3.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -q dependency:go-offline
COPY src ./src
# Las pruebas usan Testcontainers (necesitan Docker), por eso se saltan en el build
RUN mvn -q package -DskipTests

# Etapa 2: imagen final, solo con Java y el JAR
FROM eclipse-temurin:21-jre
WORKDIR /app
RUN useradd -r -u 1001 fitclub && mkdir archivos-dev && chown fitclub archivos-dev
COPY --from=build /app/target/*.jar app.jar
USER fitclub
EXPOSE 8080
ENTRYPOINT ["java", "-jar", "app.jar"]
