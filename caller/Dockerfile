# Stage 1: Base Image with Cached Dependencies
FROM maven:3.8.4-openjdk-17 AS maven_cache
WORKDIR /app

# Copy only the pom.xml first, to cache dependencies
COPY pom.xml .
RUN mvn -B dependency:go-offline

# Stage 2: Build the Application
FROM maven:3.8.4-openjdk-17 AS builder
WORKDIR /app

# Copy cached dependencies to reuse them
COPY --from=maven_cache /root/.m2 /root/.m2
COPY . .
RUN mvn -U clean package -DskipTests

# Stage 3: Create the Final Runtime Image
FROM openjdk:17-jdk-slim
WORKDIR /app
COPY --from=builder /app/target/*.jar caller.jar
ENTRYPOINT ["java", "-jar", "caller.jar"]
