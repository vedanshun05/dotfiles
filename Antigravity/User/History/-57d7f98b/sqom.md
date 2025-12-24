# Swagger Implementation Plan

## Goal
Implement full Swagger/OpenAPI documentation for the RideShare application using `springdoc-openapi` version 2.7.0.

## Steps

### 1. Dependencies
#### [MODIFY] [pom.xml](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/pom.xml)
- Add `springdoc-openapi-starter-webmvc-ui` version `2.7.0`.

### 2. Configuration
#### [NEW] [application.yaml](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/resources/application.yaml)
- Convert existing `application.properties` to YAML.
- Add `springdoc` configuration groups and settings.
#### [DELETE] [application.properties](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/resources/application.properties)
- Remove old properties file.

#### [NEW] [OpenApiConfig.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/config/OpenApiConfig.java)
- Configure global OpenAPI info (title, version, server).

### 3. Security
#### [MODIFY] [SecurityConfig.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/config/SecurityConfig.java)
- Allow public access to Swagger UI and API docs endpoints *before* other rules.

### 4. Exception Handling
#### [MODIFY] [GlobalExceptionHandler.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/exception/GlobalExceptionHandler.java)
- Add `@Hidden` to class.
- Set `basePackages` in `@RestControllerAdvice`.

### 5. Controller Annotations
#### [MODIFY] [AuthController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/AuthController.java)
#### [MODIFY] [RideController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/RideController.java)
#### [MODIFY] [DriverController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/DriverController.java)
#### [MODIFY] [AnalyticsController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/AnalyticsController.java)
- Add `@Tag` and `@Operation` annotations for better documentation.

## Verification
- Build project (`mvn clean install`).
- Check if Swagger UI would be accessible (code verification).
