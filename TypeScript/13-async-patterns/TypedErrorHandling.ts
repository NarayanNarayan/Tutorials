/**
 * Demonstrates Typed Error Handling in TypeScript
 *
 * Key concepts:
 * - Result/Either pattern with discriminated unions
 * - Typed custom errors
 * - Narrowing in catch blocks
 */

type AppError =
  | { kind: "NotFound"; resource: string }
  | { kind: "Validation"; field: string; message: string }
  | { kind: "Network"; statusCode: number };

type Result<T, E = AppError> =
  | { ok: true; value: T }
  | { ok: false; error: E };

function ok<T>(value: T): Result<T, never> {
  return { ok: true, value };
}

function err<E>(error: E): Result<never, E> {
  return { ok: false, error };
}

async function fetchResource(id: string): Promise<Result<{ id: string; data: string }>> {
  await new Promise((r) => setTimeout(r, 20));

  if (id === "missing") {
    return err({ kind: "NotFound", resource: id });
  }
  if (id === "bad") {
    return err({ kind: "Validation", field: "id", message: "Invalid format" });
  }
  return ok({ id, data: `content-for-${id}` });
}

function formatError(error: AppError): string {
  switch (error.kind) {
    case "NotFound":
      return `Not found: ${error.resource}`;
    case "Validation":
      return `Validation error on ${error.field}: ${error.message}`;
    case "Network":
      return `Network error: HTTP ${error.statusCode}`;
  }
}

async function demonstrateResultPattern(): Promise<void> {
  console.log("--- Result Pattern ---");

  for (const id of ["abc", "missing", "bad"]) {
    const result = await fetchResource(id);
    if (result.ok) {
      console.log(`  ${id}: ${JSON.stringify(result.value)}`);
    } else {
      console.log(`  ${id}: ${formatError(result.error)}`);
    }
  }
  console.log();
}

async function demonstrateTryCatch(): Promise<void> {
  console.log("--- try/catch with unknown ---");

  try {
    throw new Error("Something went wrong");
  } catch (e: unknown) {
    const message = e instanceof Error ? e.message : String(e);
    console.log(`  caught: ${message}`);
  }
  console.log();
}

async function main(): Promise<void> {
  console.log("=== Typed Error Handling ===\n");
  await demonstrateResultPattern();
  await demonstrateTryCatch();
}

main();
