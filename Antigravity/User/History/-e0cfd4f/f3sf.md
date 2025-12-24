# Debugging Silent Authentication Failure

The user reports that `gui_user` login does not log "Authentication successful". This suggests `manager.authenticate()` is throwing an exception that is not being logged or caught locally.

## Proposed Changes
### Debugging
- **Check `GlobalExceptionHandler`**: Ensure it logs exceptions before returning error responses.
- **Update `AuthController`**: Wrap the `authenticate` call in a try-catch block to specifically log `AuthenticationException` and other errors.

### Component Logic
- **`AuthController.java`**:
  - Add `try-catch` around `manager.authenticate`.
  - Log `error` on failure.
  - Rethrow exception to maintain API behavior (or handle it if preferred, but rethrow is safer for now).

## Verification Plan
### Manual Verification
- User attempts login again.
- Logs should now show *why* authentication failed (e.g., `BadCredentialsException`, `LockedException`).
