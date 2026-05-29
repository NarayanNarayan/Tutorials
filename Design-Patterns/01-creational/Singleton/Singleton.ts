/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */

class AppConfig {
  private static instance: AppConfig | null = null;
  readonly environment = "production";
  private settings: Record<string, string> = { theme: "light", locale: "en-US" };

  private constructor() {
    console.log("[Singleton] AppConfig constructed");
  }

  static getInstance(): AppConfig {
    if (!AppConfig.instance) {
      AppConfig.instance = new AppConfig();
    }
    return AppConfig.instance;
  }

  get(key: string): string | undefined {
    return this.settings[key];
  }

  set(key: string, value: string): void {
    this.settings[key] = value;
  }
}

function main(): void {
  console.log("=== Singleton Demo ===");
  const first = AppConfig.getInstance();
  const second = AppConfig.getInstance();
  console.log("Same instance:", first === second);
  first.set("theme", "dark");
  console.log("Environment:", first.environment);
  console.log("Theme from second ref:", second.get("theme"));
  console.log("=== Done ===");
}

main();
