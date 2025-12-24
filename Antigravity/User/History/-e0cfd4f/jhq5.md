# Debugging 403 Forbidden on Login

The user is receiving a 403 Forbidden error when attempting to login. Since recursion is fixed, this indicates an authorization or authentication failure.

## Proposed Changes
### Debugging
- Add `System.out.println` logs in:
    - `SecurityConfig` (to verify filter chain setup)
    - `JwtFilter` (to see if it blocks requests)
    - `AuthController` (to see if request reaches it)
    - `UserService` (to see if user is loaded)

### Potential Fixes
1. **Ensure `AuthenticationProvider` is registered**: I might need to explicitly set the `AuthenticationProvider` in the `AuthenticationManager` bean or `HttpSecurity`.
2. **Check CSRF**: Ensure it is definitely disabled.
3. **Check Exception Handling**: See if exceptions are being swallowed or mapped to 403.

## Verification Plan
### Manual Verification
- Attempt to login via `curl` or external tool (User action).
- Check logs for the print statements.
