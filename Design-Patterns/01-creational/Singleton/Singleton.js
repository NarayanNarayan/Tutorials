/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */

class AppConfig {
  static #instance;
  constructor() {
    if (AppConfig.#instance) return AppConfig.#instance;
    this.environment = "production";
    this.settings = { theme: "light", locale: "en-US" };
    console.log("[Singleton] AppConfig constructed");
    AppConfig.#instance = this;
  }
  static getInstance() {
    return new AppConfig();
  }
  get(key) { return this.settings[key]; }
  set(key, value) { this.settings[key] = value; }
}

function main() {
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
