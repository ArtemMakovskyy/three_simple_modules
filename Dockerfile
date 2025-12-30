# Stage 1: Сборка проекта
FROM maven:3.9.6-eclipse-temurin-21-alpine AS build
WORKDIR /app

# 1. Копируем родительский pom.xml и pom-файлы модулей для кеширования зависимостей
COPY pom.xml .
COPY application/pom.xml application/
COPY notification-service/pom.xml notification-service/
COPY common-module/pom.xml common-module/

# Скачиваем зависимости (этот слой закешируется, если pom-файлы не менялись)
RUN mvn dependency:go-offline -B

# 2. Копируем исходный код
COPY application/src application/src/
COPY notification-service/src notification-service/src
COPY common-module/src common-module/src

# Сборка проекта (пропускаем тесты для ускорения)
RUN mvn clean package -DskipTests

# Stage 2: Финальный образ для запуска
FROM eclipse-temurin:21-jre-alpine
WORKDIR /app

# Создаем не-root пользователя для безопасности
RUN addgroup -S spring && adduser -S spring -G spring
USER spring:spring

# Копируем только собранный JAR-файл из стадии сборки
# Имя файла может отличаться в зависимости от настроек в вашем pom.xml
COPY --from=build /app/application/target/*.jar app.jar

# Порт, который слушает ваше приложение (измените, если другой)
EXPOSE 8080

ENTRYPOINT ["java", "-jar", "app.jar"]