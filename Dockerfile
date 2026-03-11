# PolyON-BPMN — Operaton(Spring Boot) 실행 JAR 빌드/런

FROM maven:3.9-eclipse-temurin-17 AS builder
WORKDIR /workspace
COPY pom.xml .
COPY src/ src/
RUN mvn -q -DskipTests package

FROM eclipse-temurin:17-jre
WORKDIR /app

COPY --from=builder /workspace/target/polyon-bpmn-0.1.0.jar /app/app.jar
COPY --chmod=755 entrypoint.sh /entrypoint.sh
COPY polyon-module/ /polyon-module/

EXPOSE 8080

ENTRYPOINT ["/entrypoint.sh"]
