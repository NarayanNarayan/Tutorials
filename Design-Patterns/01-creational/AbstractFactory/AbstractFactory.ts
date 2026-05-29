/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */

interface Button { render(): void; }
interface Toolbar { show(): void; }

interface UIFactory {
  createButton(): Button;
  createToolbar(): Toolbar;
}

class LightThemeFactory implements UIFactory {
  createButton(): Button {
    return { render: () => console.log("[LightButton] Primary action") };
  }
  createToolbar(): Toolbar {
    return { show: () => console.log("[LightToolbar] Save | Export") };
  }
}

class DarkThemeFactory implements UIFactory {
  createButton(): Button {
    return { render: () => console.log("[DarkButton] Primary action") };
  }
  createToolbar(): Toolbar {
    return { show: () => console.log("[DarkToolbar] Save | Export") };
  }
}

class DocumentEditor {
  constructor(factory: UIFactory) {
    this.button = factory.createButton();
    this.toolbar = factory.createToolbar();
  }
  private button: Button;
  private toolbar: Toolbar;
  paint(): void {
    console.log("--- Document Editor ---");
    this.toolbar.show();
    this.button.render();
  }
}

function main(): void {
  console.log("=== Abstract Factory Demo ===");
  new DocumentEditor(new LightThemeFactory()).paint();
  new DocumentEditor(new DarkThemeFactory()).paint();
  console.log("=== Done ===");
}

main();
