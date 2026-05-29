/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */
#include <iostream>
#include <memory>

struct Button { virtual ~Button() = default; virtual void render() const = 0; };
struct Toolbar { virtual ~Toolbar() = default; virtual void show() const = 0; };

struct LightButton : Button { void render() const override { std::cout << "[LightButton] Primary action\n"; } };
struct DarkButton : Button { void render() const override { std::cout << "[DarkButton] Primary action\n"; } };
struct LightToolbar : Toolbar { void show() const override { std::cout << "[LightToolbar] Save | Export\n"; } };
struct DarkToolbar : Toolbar { void show() const override { std::cout << "[DarkToolbar] Save | Export\n"; } };

struct UIFactory {
    virtual ~UIFactory() = default;
    virtual std::unique_ptr<Button> createButton() const = 0;
    virtual std::unique_ptr<Toolbar> createToolbar() const = 0;
};

struct LightThemeFactory : UIFactory {
    std::unique_ptr<Button> createButton() const override { return std::make_unique<LightButton>(); }
    std::unique_ptr<Toolbar> createToolbar() const override { return std::make_unique<LightToolbar>(); }
};

struct DarkThemeFactory : UIFactory {
    std::unique_ptr<Button> createButton() const override { return std::make_unique<DarkButton>(); }
    std::unique_ptr<Toolbar> createToolbar() const override { return std::make_unique<DarkToolbar>(); }
};

struct DocumentEditor {
    std::unique_ptr<Button> button;
    std::unique_ptr<Toolbar> toolbar;
    explicit DocumentEditor(const UIFactory& factory)
        : button(factory.createButton()), toolbar(factory.createToolbar()) {}
    void paint() const {
        std::cout << "--- Document Editor ---\n";
        toolbar->show();
        button->render();
    }
};

int main() {
    std::cout << "=== Abstract Factory Demo ===\n";
    DocumentEditor light(LightThemeFactory{});
    DocumentEditor dark(DarkThemeFactory{});
    light.paint();
    dark.paint();
    std::cout << "=== Done ===\n";
    return 0;
}
