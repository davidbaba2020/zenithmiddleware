FROM public.ecr.aws/docker/library/maven:3.9.5-amazoncorretto-21 AS build

COPY src /app/src
WORKDIR /app
COPY pom.xml /app

RUN mvn clean install -DskipTests
RUN ls -lh /app/target

# ---- Package stage ----
FROM public.ecr.aws/docker/library/amazoncorretto:21.0.1-alpine3.18
WORKDIR /app

COPY --from=build /app/target/zenithMiddleware.jar zenithMiddleware.jar
EXPOSE 8080

ENTRYPOINT ["java","-jar","zenithMiddleware.jar"]
