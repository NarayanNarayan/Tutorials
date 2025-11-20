# PostgreSQL Security Tutorial

This folder covers security features in PostgreSQL.

## Topics Covered

1. **Users and Roles** - Managing database users and roles
2. **Permissions** - Granting and revoking privileges
3. **Row-Level Security** - Row-level access control
4. **Encryption** - Data encryption at rest and in transit
5. **Audit Logging** - Logging database activities

## Files

- `UsersRoles.sql` - User and role management
- `Permissions.sql` - Permission management
- `RowLevelSecurity.sql` - Row-level security examples
- `Encryption.sql` - Encryption examples
- `AuditLogging.sql` - Audit logging examples

## Key Concepts

### Users and Roles

PostgreSQL uses roles for authentication and authorization. Users are roles with login privilege.

### Permissions

GRANT and REVOKE statements control access to database objects.

### Row-Level Security

Policies that restrict access to specific rows based on user identity or other conditions.

### Encryption

Protecting data at rest (disk encryption) and in transit (SSL/TLS).

### Audit Logging

Recording database activities for security and compliance purposes.

## Best Practices

1. Use least privilege principle
2. Regularly review permissions
3. Enable row-level security when needed
4. Use SSL for connections
5. Encrypt sensitive data
6. Enable audit logging
7. Keep PostgreSQL updated
8. Use strong passwords

