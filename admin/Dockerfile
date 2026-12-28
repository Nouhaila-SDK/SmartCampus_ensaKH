# Etape 1 : construire le JAR
FROM maven:3.9.9-eclipse-temurin-21 AS build
WORKDIR /app
COPY pom.xml .
COPY auth-admin/pom.xml auth-admin/pom.xml
# Bibliotheques : trois essais, car une coupure reseau ferait tout recommencer
RUN for essai in 1 2 3; do mvn -B -U -f auth-admin/pom.xml test-compile && exit 0; sleep 10; done; exit 1
COPY auth-admin/src auth-admin/src
RUN for essai in 1 2 3; do mvn -B -U -f auth-admin/pom.xml clean package -DskipTests && exit 0; sleep 10; done; exit 1

# Etape 2 : ne garder que Java et le JAR
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app
RUN adduser -D -u 10001 app
COPY --from=build /app/auth-admin/target/smartcampus-auth-admin-0.0.1-SNAPSHOT.jar app.jar
USER app
EXPOSE 8082
ENTRYPOINT ["java", "-jar", "app.jar"]
