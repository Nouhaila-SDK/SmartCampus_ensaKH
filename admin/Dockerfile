# Etape 1 : construire le JAR
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY auth-admin/pom.xml auth-admin/pom.xml
RUN mvn -B -f auth-admin/pom.xml dependency:go-offline
COPY auth-admin/src auth-admin/src
RUN mvn -B -f auth-admin/pom.xml clean package -DskipTests

# Etape 2 : ne garder que Java et le JAR
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN adduser -D -u 10001 app
COPY --from=build /app/auth-admin/target/smartcampus-auth-admin-0.0.1-SNAPSHOT.jar app.jar
USER app
EXPOSE 8082
ENTRYPOINT ["java", "-jar", "app.jar"]
