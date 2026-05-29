/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */
#include <iostream>
#include <map>
#include <mutex>
#include <string>

class AppConfig {
public:
    static AppConfig& getInstance() {
        static AppConfig instance;
        return instance;
    }

    std::string get(const std::string& key) const {
        auto it = settings_.find(key);
        return it == settings_.end() ? "" : it->second;
    }

    void set(const std::string& key, const std::string& value) {
        settings_[key] = value;
    }

    const std::string& environment() const { return environment_; }

private:
    AppConfig() : environment_("production") {
        settings_["theme"] = "light";
        settings_["locale"] = "en-US";
        std::cout << "[Singleton] AppConfig constructed\n";
    }

    AppConfig(const AppConfig&) = delete;
    AppConfig& operator=(const AppConfig&) = delete;

    std::string environment_;
    std::map<std::string, std::string> settings_;
};

int main() {
    std::cout << "=== Singleton Demo ===\n";
    AppConfig& first = AppConfig::getInstance();
    AppConfig& second = AppConfig::getInstance();
    std::cout << "Same instance: " << std::boolalpha << (&first == &second) << "\n";
    first.set("theme", "dark");
    std::cout << "Environment: " << second.environment() << "\n";
    std::cout << "Theme from second ref: " << second.get("theme") << "\n";
    std::cout << "=== Done ===\n";
    return 0;
}
