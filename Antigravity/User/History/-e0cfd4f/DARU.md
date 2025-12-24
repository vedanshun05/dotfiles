# Fixing Duplicate User Data

The user cannot login because "gui_user" has duplicate entries in MongoDB.

## Proposed Changes
### Data Cleanup
- Create a `CommandLineRunner` bean (temporary or permanent) in a new file `DataCleanupRunner.java` that:
    1. Fetches all users.
    2. Groups them by username.
    3. If any username has > 1 entry, deletes the extras (keeping the latest one or similar).
    
### Schema Improvement
- Modify `User.java` to ensure `username` is indexed as unique. This works if `spring.data.mongodb.auto-index-creation=true`.

## Verification Plan
### Automated
- The cleanup runner will log its actions on startup.
- Login should succeed afterwards.
