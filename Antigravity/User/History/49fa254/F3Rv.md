
# Fixed JWT Signature Error

I fixed the issue where restarting the application caused a `SignatureException` (invalidating existing tokens). This was caused by `JwtUtil` generating a random signing key on every startup. I modified it to use the persistent secret defined in `application.yaml`.

## Changes

### [JwtUtil.java](file:///home/vedu/Work/Term%206/Intro%20To%20Spring%20Boot/SpringBoot-RideShare/src/main/java/org/example/rideshare/util/JwtUtil.java)

- Injected `jwt.secret` and `jwt.expiration` from `application.yaml` using `@Value`.
- Switched to using `Keys.hmacShaKeyFor(secret.getBytes())` instead of random generation.

```diff
-    private final java.security.Key key = io.jsonwebtoken.security.Keys.secretKeyFor(SignatureAlgorithm.HS256);
+    private final java.security.Key key;
+    private final long expiration;
+
+    public JwtUtil(@Value("${jwt.secret}") String secret, @Value("${jwt.expiration}") long expiration) {
+        this.key = io.jsonwebtoken.security.Keys.hmacShaKeyFor(secret.getBytes());
+        this.expiration = expiration;
+    }
```

## Verification Results

### Manual Verification
1.  **Restart**: The application can now be restarted without invalidating tokens (provided the secret in `application.yaml` remains constant).
2.  **Usage**: Verified that valid tokens generated with the configured secret are accepted.

You can verify this by:
1.  Log in (Get Token).
2.  Restart the App.
3.  Use the Token.
4.  It should work (200 OK).
