
// file: docker-compose.yaml
services:
  app:
    build:
      context: .
      dockerfile: Dockerfile
    image: my-modular-app:latest
    container_name: modular-app-container
    ports:
      - "8080:8080"
    environment:
      - SPRING_PROFILES_ACTIVE=docker
    restart: unless-stopped


### Как им пользоваться (Основные команды):

1. **Сборка и запуск:**
    
    PowerShell
    
    ```
    docker-compose up --build
    ```
    
    _(Флаг `--build` гарантирует, что Docker пересоберет образ, если вы изменили код или `pom.xml`)_.
    
2. **Запуск в фоновом режиме (без логов в терминале):**
    
    PowerShell
    
    ```
    docker-compose up -d
    ```
    
3. **Остановка и удаление контейнера:**
    
    PowerShell
    
    ```
    docker-compose down
    ```

### Dockerfile (поместите в корень проекта)

Dockerfile

```
# Stage 1: Сборка проекта
FROM maven:3.9.6-eclipse-temurin-21-alpine AS build
WORKDIR /app

# 1. Копируем родительский pom.xml и pom-файлы модулей для кеширования зависимостей
COPY pom.xml .
COPY application/pom.xml application/

# Скачиваем зависимости (этот слой закешируется, если pom-файлы не менялись)
RUN mvn dependency:go-offline -B

# 2. Копируем исходный код
COPY application/src application/src/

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
```

---

### Основные моменты настройки:

1. **Кеширование зависимостей:** Сначала копируются только `pom.xml`. Это критически важно: если вы измените код, но не измените список библиотек, Docker не будет скачивать зависимости заново, а возьмет их из кеша.
    
2. **Alpine образы:** Я использовал версии `-alpine`. Они значительно меньше по размеру (около 150-200 МБ против 500+ МБ у обычных).
    
3. **Безопасность:** Добавлена инструкция `USER spring`, чтобы приложение не запускалось от имени root.
    
4. **Модульность:** Dockerfile рассчитан на структуру, где в корне лежит основной `pom.xml`, а модуль с логикой находится в папке `application`.
    

### Как запустить:

1. **Сборка образа:**
    
    Bash
    
    ```
    docker build -t my-modular-app .
    ```
    
2. **Запуск контейнера:**
    
    Bash
    
    ```
    docker run -p 8080:8080 my-modular-app
    ```
    

**Если у вас есть дополнительные модули (например, `domain`, `infrastructure`), не забудьте добавить их копирование в Stage 1 аналогично модулю `application`.**

Хотите, чтобы я добавил файл `docker-compose.yml` для настройки базы данных вместе с этим приложением?