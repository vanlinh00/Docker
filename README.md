# Docker Core Components Guide

## 1. Dockerfile
A `Dockerfile` is a text file with steps that tell Docker how to build an app. This example builds a Java app and keeps only the final `.jar` file (the packaged Java program):

```dockerfile
FROM maven:3.9-eclipse-temurin-17 AS build
WORKDIR /app
COPY pom.xml .
COPY src ./src
RUN mvn clean package -DskipTests

FROM amazoncorretto:17.0.21-alpine
WORKDIR /app
COPY --from=build /app/target/*.jar ./app.jar
ENTRYPOINT ["java", "-jar", "app.jar"]
```

* **How it works:** The first part (`AS build`) uses Maven and Java 17 to build the code into a `.jar` file. The second part (`FROM amazoncorretto...`) starts a small Linux base with only Java to run the app, then copies `app.jar` from the first part. This keeps the final app smaller.

## Build vs Run

**`FROM maven:3.9-eclipse-temurin-17 AS build`** — **Main job: Build the app**

* You take your source code and tools (like Maven) and put them together into a finished file (like a `.jar` file) or a Docker image.
* Example: `mvn clean package` or `docker build -t aifaire-api:1.0 .`

**`FROM amazoncorretto:17.0.21-alpine`** — **Main job: Run the app**

* You take the finished package or Docker image and start it so users or other programs can use it.
* Example: `java -jar app.jar` or `docker run -p 8080:8080 aifaire-api:1.0`

**Easy way to remember:** Build makes the car in the factory; run drives the car on the road.

## 2. Image
An **image** is a saved package of your app that cannot be changed. You build it with a name and version tag:

```bash
docker build -t aifaire-api:1.0 .
```

* **How it works:** The command reads the `Dockerfile` in the current folder (`.`), runs each step, and saves the result as `aifaire-api:1.0`. You can use this image to start many containers.

## 3. Container
A **container** is a running program made from an image:

```bash
docker run -d --name aifaire-api-ctr -p 8080:8080 aifaire-api:1.0
```

* **How it works:** `docker run` starts a container from `aifaire-api:1.0`. `-d` runs it in the background, `--name` gives it a clear name, and `-p 8080:8080` connects port `8080` on your computer to port `8080` inside the container.

## 4. Docker Daemon (`dockerd`)
The **Docker daemon** is a background program on your computer that does the main work, such as building images and running containers. You can manage it with Docker Desktop or system tools like `systemctl` on Linux:

```bash
docker info
```

* **How it works:** `docker info` checks the daemon and shows its status, running containers, and system details. If the daemon is stopped, Docker commands will not work.

## 5. Docker Client (`docker` CLI)
The **Docker client** is the command-line tool (`docker`) you type into your terminal. It sends your commands to the Docker daemon:

```bash
docker ps
docker logs -f aifaire-api-ctr
```

* **How it works:** `docker ps` shows running containers, and `docker logs -f aifaire-api-ctr` shows live messages from your app so you can watch how it runs.

## 6. Registry
A **registry** is an online place (like Docker Hub) where people store and share images. You can upload your image or download one to another computer:

```bash
docker tag aifaire-api:1.0 yourusername/aifaire-api:1.0
docker push yourusername/aifaire-api:1.0
docker pull yourusername/aifaire-api:1.0
```

* **How it works:** `docker tag` adds your username and image name, `docker push` uploads the image, and `docker pull` downloads it to another machine.

## 7. Volumes & Networks
**Volumes** save data safely even if you delete a container. **Networks** help containers talk to each other by name:

```bash
docker volume create aifaire-data
docker network create aifaire-net

docker run -d --name aifaire-db --network aifaire-net -v aifaire-data:/var/lib/postgresql/data postgres:16
docker run -d --name aifaire-api --network aifaire-net aifaire-api:1.0
```

* **How it works:** `aifaire-data` keeps database files safe when `aifaire-db` is replaced. Because both containers are in `aifaire-net`, `aifaire-api` can connect to the database by using the name `aifaire-db`.