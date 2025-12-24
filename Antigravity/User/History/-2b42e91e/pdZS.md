
# Fix JWT Persistence

## Goal Description
The `JwtUtil` class currently generates a random secret key on every application startup. This causes all tokens issued before the restart to become invalid (SignatureException). The goal is to use the persistent secret defined in `application.yaml` so tokens remain valid across restarts.

## Proposed Changes

### Configuration
#### [MODIFY] [JwtUtil.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/util/JwtUtil.java)
- Inject `jwt.secret` using `@Value`.
- Use this secret to create the signing key instead of `Keys.secretKeyFor()`.

## Verification Plan

### Manual Verification
1.  Complete the code change.
2.  Use the `Wait for restart` (implicit).
3.  Login (Get Token 1).
4.  Restart the application (Simulated or actual).
5.  Use Token 1 to Request a resource.
6.  Expect `200 OK` instead of `403/SignatureException`.
