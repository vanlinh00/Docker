# Stage 1: Build
FROM maven:3.9-eclipse-temurin-17 AS build
ARG PROFILE=default
WORKDIR /app

# Copy source code
COPY . .

RUN pwd
RUN ls -al

# Build jar with profile
RUN mvn clean package -P${PROFILE}

# Stage 2: Runtime
FROM amazoncorretto:17.0.21-alpine
WORKDIR /app

RUN apk add --no-cache \
      ttf-dejavu \
      ttf-liberation \
      freetype \
      fontconfig \
      libx11 \
      libxext \
      libxrender \
      libxtst \
      libxi \
      ca-certificates \
 && fc-cache -f

ENV PROFILE=${PROFILE}
ENV PROFILE_ACTIVE=${PROFILE_ACTIVE}

# Copy jar from stage build (update folder names to match your repository)
COPY --from=build /app/aifaire_api/target/*.jar ./aifaire_api.jar
COPY --from=build /app/aifaire_oauth/target/*.jar ./aifaire_oauth.jar

# Run app with profile
ENTRYPOINT ["sh", "-c", "java -Djava.awt.headless=true -jar aifaire_api.jar --spring.profiles.active=${PROFILE_ACTIVE} & java -Djava.awt.headless=true -Dspring.liquibase.enabled=false -jar aifaire_oauth.jar --spring.profiles.active=${PROFILE_ACTIVE}"]
