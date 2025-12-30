Окей, давай сделаем простую докеризацию твоего Spring Boot приложения. Я напишу `Dockerfile` и команды для сборки и запуска контейнера.

---


// file: Dockerfile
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


---

2. **Сборка Docker образа:**
    

docker build -t my-modular-app .

---

3. **Запуск контейнера:**
    

docker run -p 8080:8080 my-modular-app

---


После этого твой REST endpoint будет доступен по адресу:

http://localhost:8080/application/test

---
### 1. Остановка конкретного контейнера

Если вы запустили контейнер и он занимает терминал, самый быстрый способ — нажать **`Ctrl + C`**.

Если терминал свободен, используйте команды:

- **Остановить один или несколько контейнеров:**
    
    Bash
    
    ```
    docker stop <container_id_или_имя>
    ```
    
    _(Команда посылает сигнал SIGTERM, давая приложению время завершить работу)._
    
- **Принудительно убить контейнер (мгновенно):**
    
    Bash
    
    ```
    docker kill <container_id_или_имя>
    ```
    
- **Остановить ВЫЕ все запущенные контейнеры:**
    
    Bash
    
    ```
    docker stop $(docker ps -q)
    ```
    

---

### 2. Остановка Docker Compose

Если вы запускали проект через `docker-compose up`, используйте:

- **В том же терминале:** Нажмите **`Ctrl + C`**.
    
- **В другом терминале (в папке проекта):**
    
    Bash
    
    ```
    docker-compose stop
    ```
    
- **Остановить и сразу удалить контейнеры, сети и образы проекта:**
    
    Bash
    
    ```
    docker-compose down
    ```
    

---

### 3. Остановка самого приложения (Docker Desktop)

Если вы используете Docker Desktop на Windows или macOS:

1. Найдите иконку кита в системном трее (возле часов).
    
2. Нажмите правой кнопкой мыши.
    
3. Выберите **Quit Docker Desktop**.
    

---

### 4. Остановка службы через командную строку (Linux)

Если Docker установлен на сервере Linux, можно остановить сам процесс (демона):

Bash

```
sudo systemctl stop docker
```

_Чтобы Docker не запускался автоматически после перезагрузки:_

Bash

```
sudo systemctl disable docker
```

---

### Как проверить, что всё остановилось?

Введите команду:

Bash

```
docker ps
```

Если список пуст, значит, запущенных контейнеров нет. Чтобы увидеть вообще все контейнеры (включая остановленные), используйте `docker ps -a`.

**Что именно вам сейчас нужно остановить?** Если контейнер «завис» и не реагирует на `stop`, я могу подсказать, как очистить зависшие процессы.