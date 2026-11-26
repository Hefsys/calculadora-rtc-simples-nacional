FROM alpine/git AS flyway
RUN git clone --depth 1 https://github.com/ReceitaFederal/calculadora-rtc-regime-regular.git /rr

FROM maven:3.9-eclipse-temurin-25 AS build
WORKDIR /src
COPY . .
COPY --from=flyway /rr/flyway ./flyway
RUN mkdir -p calculadora/db \
 && mvn -B flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --errors \
 && mvn -B -DskipTests package

FROM eclipse-temurin:25-jre
# curl para o healthcheck do Coolify (a imagem do Java 25 não traz curl nem wget).
RUN apt-get update && apt-get install -y --no-install-recommends curl && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY --from=build /src/target/api-simples-nacional.jar app.jar
COPY --from=build /src/calculadora/db ./calculadora/db
ENV SERVER_PORT=8080
EXPOSE 8080
ENTRYPOINT ["java", "-XX:-UseBASE64Intrinsics", "-Dspring.profiles.active=offline", "-jar", "app.jar"]
