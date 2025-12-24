# RideShare Backend Implementation Plan

## Goal Description
Build a mini Ride Sharing backend using Spring Boot and MongoDB, following the provided "Student Helper Document". This includes JWT authentication, ride management (request, accept, complete), and analytics using MongoDB aggregations.

## User Review Required
- **Existing Files**: There are existing files in the project. The plan assumes we should overwrite/modify them to match the student assignment requirements exactly.
- **Testing**: The request says "NO TESTING VERSION", so we will focus on implementation and manual verification via Curl/Postman rather than writing JUnit tests.

## Proposed Changes

### Configuration
#### [MODIFY] [pom.xml](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/pom.xml)
- Verified dependencies.

### Models
#### [NEW] [User.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/model/User.java)
- Implement `User` entity with `id`, `username`, `password`, `role`.
#### [MODIFY] [Ride.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/model/Ride.java)
- Ensure `Ride` entity matches specific fields: `passengerUsername`, `driverUsername`, `pickupLocation`, `dropLocation`, `fare`, `status`.

### Repositories
#### [MODIFY] [UserRepository.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/repository/UserRepository.java)
- Add `findByUsername`.
#### [MODIFY] [RideRepository.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/repository/RideRepository.java)
- Ensure basic `MongoRepository`.

### Security
#### [NEW] [JwtUtil.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/util/JwtUtil.java)
- Implement token generation, extraction, and validation.
#### [NEW] [JwtFilter.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/config/JwtFilter.java)
- Implement request filtering for JWT.
#### [NEW] [SecurityConfig.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/config/SecurityConfig.java)
- Configure security chain, password encoder, and auth manager.

### Services
#### [MODIFY] [UserService.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/service/UserService.java)
- Implement `register` and `loadUserByUsername`.
#### [MODIFY] [RideService.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/service/RideService.java)
- Implement `createRide`, `acceptRide`, `completeRide`.
#### [NEW] [AnalyticsService.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/service/AnalyticsService.java)
- Implement `totalEarnings` using aggregation.

### Controllers
#### [MODIFY] [AuthController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/AuthController.java)
- Login and Register endpoints.
#### [MODIFY] [RideController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/RideController.java)
- `createRide`, `accept`, `complete`.
#### [NEW] [AnalyticsController.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/controller/AnalyticsController.java)
- Driver earnings endpoint.

### Advanced
- Implement additional search/filter/analytics endpoints as described in the "Master Table".

## Verification Plan
### Manual Verification
- Use `curl` to:
    - Register a user and driver.
    - Login to get tokens.
    - Create a ride as user.
    - Accept ride as driver.
    - Complete ride.
    - Check analytics.
