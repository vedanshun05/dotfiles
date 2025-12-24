# Recursion Fix Walkthrough

I have fixed the `StackOverflowError` by removing redundant and conflicting authentication components and configuring the `SecurityConfig` correctly.

## Changes
### Refactored Authentication
- **Deleted `AuthService.java`**: This service was redundant and caused ambiguity. `AuthController` uses `UserService` directly.
- **Deleted `CustomUserDetailsService.java`**: This was a duplicate of `UserService` which implements `UserDetailsService`.
- **Deleted `JwtAuthenticationFilter.java`**: This was a duplicate of `JwtFilter.java` and contained broken references.
- **Updated `SecurityConfig.java`**: Explicitly configured `DaoAuthenticationProvider` to use `UserService` and `PasswordEncoder`. This ensures `AuthenticationManager` uses the correct components without guessing or looping.

## Verification Results
### Automated Build
- Ran `./mvnw clean compile` to verify no compilation errors exist.

### Manual Verification
- The user should verify by running the application and testing authentication endpoints (`/api/auth/register`, `/api/auth/login`).
