/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */

public class Singleton {
    static final class AppConfig {
        private static volatile AppConfig instance;
        private final String environment;
        private final java.util.Map<String, String> settings = new java.util.HashMap<>();

        private AppConfig() {
            environment = "production";
            settings.put("theme", "light");
            settings.put("locale", "en-US");
            System.out.println("[Singleton] AppConfig constructed");
        }

        static AppConfig getInstance() {
            if (instance == null) {
                synchronized (AppConfig.class) {
                    if (instance == null) {
                        instance = new AppConfig();
                    }
                }
            }
            return instance;
        }

        String get(String key) { return settings.get(key); }
        void set(String key, String value) { settings.put(key, value); }
        String environment() { return environment; }
    }

    public static void main(String[] args) {
        System.out.println("=== Singleton Demo ===");
        AppConfig first = AppConfig.getInstance();
        AppConfig second = AppConfig.getInstance();
        System.out.println("Same instance: " + (first == second));
        first.set("theme", "dark");
        System.out.println("Environment: " + second.environment());
        System.out.println("Theme from second ref: " + second.get("theme"));
        System.out.println("=== Done ===");
    }
}
