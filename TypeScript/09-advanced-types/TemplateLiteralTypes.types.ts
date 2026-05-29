/**
 * Demonstrates Template Literal Types in TypeScript
 * Verified via: npm run typecheck
 *
 * Key concepts:
 * - String literal type templates
 * - Union distribution in templates
 * - Intrinsic string manipulation types
 */

type EventName = "click" | "focus" | "blur";
type EventHandler = `on${Capitalize<EventName>}`;
// "onClick" | "onFocus" | "onBlur"

type HttpMethod = "GET" | "POST" | "PUT" | "DELETE";
type ApiRoute<M extends HttpMethod, P extends string> = `${M} /api/${P}`;

type GetUsers = ApiRoute<"GET", "users">; // "GET /api/users"
type PostUsers = ApiRoute<"POST", "users">; // "POST /api/users"

type CSSProperty = "margin" | "padding";
type CSSDirection = "Top" | "Right" | "Bottom" | "Left";
type CSSPropertyWithDirection = `${CSSProperty}${CSSDirection}`;
// "marginTop" | "marginRight" | ... | "paddingLeft"

// Extract prefix/suffix with template literals
type ExtractRouteParams<T extends string> =
  T extends `${string}:${infer Param}/${infer Rest}`
    ? Param | ExtractRouteParams<Rest>
    : T extends `${string}:${infer Param}`
      ? Param
      : never;

type Params = ExtractRouteParams<"/users/:userId/posts/:postId">;
// "userId" | "postId"

export type { EventHandler, ApiRoute, CSSPropertyWithDirection, ExtractRouteParams };
