# Rideshare Application with Swagger Documentation

This is a Spring Boot application demonstrating the integration of Swagger/OpenAPI for API documentation.

## Prerequisites

- Java 17
- Maven

## Setup & Run

1.  **Build the project:**
    ```bash
    mvn clean install
    ```

2.  **Run the application:**
    ```bash
    mvn spring-boot:run
    ```

    The application will start on `http://localhost:8081`.

## Swagger UI

Access the interactive API documentation here:
**[http://localhost:8081/swagger-ui.html](http://localhost:8081/swagger-ui.html)**

## API Testing

You can use the provided `test_api.sh` script to test the endpoints.

```bash
chmod +x test_api.sh
./test_api.sh
```

## Features

- **Swagger UI Integration**: Interactive documentation for all APIs.
- **API Grouping**: APIs are organized into groups (Auth, V1, V2, Core Rides, Core Analytics).
- **Security Configuration**: Swagger paths are explicitly permitted in Spring Security.
- **Global Exception Handling**: configured with `@Hidden` to avoid Swagger issues.
