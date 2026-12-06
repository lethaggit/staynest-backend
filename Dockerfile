# Stage 1: Build Spring Boot application
FROM maven:3.9.9-eclipse-temurin-17 AS build
WORKDIR /app

COPY pom.xml .
RUN mvn -B dependency:go-offline || true

COPY src ./src
RUN mvn -B -DskipTests package

# Stage 2: Runtime image (Jammy JRE ensures full AWT/ImageIO/PDF support)
FROM eclipse-temurin:17-jre-jammy
WORKDIR /app

RUN mkdir -p /app/uploads/hotel

COPY --from=build /app/target/hotelmanagement-*.jar /app/app.jar

ENV JAVA_OPTS="-Xms96m -Xmx256m -XX:+UseSerialGC -XX:TieredStopAtLevel=1 -Djava.awt.headless=true"

EXPOSE 8080

ENTRYPOINT ["sh", "-c", "java $JAVA_OPTS -jar /app/app.jar"]
