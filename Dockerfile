# Stage 1: Build the JAR using Gradle and Java 21
FROM eclipse-temurin:21-jdk-alpine AS build

WORKDIR /app

# Copy Gradle wrapper and build config files first to leverage Docker layer caching
COPY gradlew .
COPY gradle gradle
COPY build.gradle* settings.gradle* ./

# Ensure gradlew is executable and download dependencies
RUN chmod +x gradlew && ./gradlew dependencies --no-daemon

# Copy the source code and build the executable JAR
COPY src src
RUN ./gradlew bootJar --no-daemon -x test

# Stage 2: Run the JAR in a smaller Java 21 JRE image
FROM eclipse-temurin:21-jre-alpine

WORKDIR /app

# Copy the built JAR from the build stage
COPY --from=build /app/build/libs/*.jar app.jar

# Expose Spring Boot's default port
EXPOSE 8080

# Run the application
ENTRYPOINT ["java", "-jar", "app.jar"]