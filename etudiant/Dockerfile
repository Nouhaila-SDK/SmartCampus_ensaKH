# Etape 1 : construire le JAR
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
RUN mvn -B dependency:go-offline
COPY src src
RUN mvn -B clean package -DskipTests

# Etape 2 : ne garder que Java et le JAR
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN adduser -D -u 10001 app
COPY --from=build /app/target/reservation-0.0.1-SNAPSHOT.jar app.jar
USER app
EXPOSE 8084
ENTRYPOINT ["java", "-jar", "app.jar"]
