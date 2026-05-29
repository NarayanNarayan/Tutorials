# Decorators

Class, method, and property decorators using TypeScript's experimental decorator support.

## Files

- `ClassDecorators.ts` — @sealed, @logged class decorators
- `MethodDecorators.ts` — @log, @validate method decorators
- `PropertyDecorators.ts` — @readonly, @format property decorators

## Run

```bash
npx tsx 12-decorators/ClassDecorators.ts
npx tsx 12-decorators/MethodDecorators.ts
npx tsx 12-decorators/PropertyDecorators.ts
```

Note: Requires `experimentalDecorators: true` in tsconfig.json.
