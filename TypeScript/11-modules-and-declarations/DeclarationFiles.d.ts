/**
 * Ambient declaration file for a fictional legacy library.
 * .d.ts files describe types without providing implementation.
 */

declare module "legacy-analytics" {
  export interface AnalyticsConfig {
    trackingId: string;
    debug?: boolean;
  }

  export function init(config: AnalyticsConfig): void;
  export function track(event: string, data?: Record<string, unknown>): void;
}

declare const BUILD_VERSION: string;

declare namespace NodeJS {
  interface ProcessEnv {
    APP_ENV: "development" | "staging" | "production";
    API_KEY?: string;
  }
}

export {};
