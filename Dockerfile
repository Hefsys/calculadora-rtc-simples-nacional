FROM alpine/git AS flyway
RUN git clone --depth 1 https://github.com/ReceitaFederal/calculadora-rtc-regime-regular.git /rr

FROM eclipse-temurin:25-jdk AS build
WORKDIR /src
COPY . .
COPY --from=flyway /rr/flyway ./flyway
RUN chmod +x mvnw \
 && mkdir -p calculadora/db \
 && ./mvnw -B flyway:migrate -Dflyway.configFiles=./flyway/flyway-pro.conf --errors \
 && ./mvnw -B -DskipTests package

FROM eclipse-temurin:25-jre
WORKDIR /app
COPY --from=build /src/target/api-simples-nacional.jar app.jar
COPY --from=build /src/calculadora/db ./calculadora/db
ENV SERVER_PORT=8080
EXPOSE 8080
ENTRYPOINT ["java", "-XX:-UseBASE64Intrinsics", "-Dspring.profiles.active=offline", "-jar", "app.jar"]
