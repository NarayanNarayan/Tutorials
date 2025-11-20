# PostgreSQL Triggers Tutorial

This folder covers triggers in PostgreSQL for automated actions.

## Topics Covered

1. **Before Triggers** - Execute before the triggering event
2. **After Triggers** - Execute after the triggering event
3. **Instead Of Triggers** - Replace the triggering event (for views)
4. **Trigger Functions** - Functions called by triggers
5. **Event Triggers** - Database-level event triggers

## Files

- `BeforeTriggers.sql` - BEFORE trigger examples
- `AfterTriggers.sql` - AFTER trigger examples
- `InsteadOfTriggers.sql` - INSTEAD OF trigger examples
- `TriggerFunctions.sql` - Trigger function examples
- `EventTriggers.sql` - Event trigger examples

## Key Concepts

### Triggers

Automated actions that execute in response to database events (INSERT, UPDATE, DELETE).

### Before Triggers

Execute before the triggering event. Can modify data or prevent the operation.

### After Triggers

Execute after the triggering event. Useful for logging, notifications, etc.

### Instead Of Triggers

Replace the triggering event. Used with views to make them updatable.

### Trigger Functions

Functions that contain the logic executed by triggers. Return TRIGGER type.

### Event Triggers

Database-level triggers that fire on DDL events (CREATE, DROP, ALTER).

## Best Practices

1. Use triggers sparingly - they can impact performance
2. Keep trigger functions simple and fast
3. Use BEFORE triggers for validation
4. Use AFTER triggers for side effects
5. Document trigger behavior
6. Test triggers thoroughly
7. Consider alternatives (application logic, constraints)

