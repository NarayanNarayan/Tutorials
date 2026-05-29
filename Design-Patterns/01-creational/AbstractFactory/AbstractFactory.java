/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */

interface Button { void render(); }
interface Toolbar { void show(); }

class LightButton implements Button {
    public void render() { System.out.println("[LightButton] Primary action"); }
}
class DarkButton implements Button {
    public void render() { System.out.println("[DarkButton] Primary action"); }
}
class LightToolbar implements Toolbar {
    public void show() { System.out.println("[LightToolbar] Save | Export"); }
}
class DarkToolbar implements Toolbar {
    public void show() { System.out.println("[DarkToolbar] Save | Export"); }
}

interface UIFactory {
    Button createButton();
    Toolbar createToolbar();
}

class LightThemeFactory implements UIFactory {
    public Button createButton() { return new LightButton(); }
    public Toolbar createToolbar() { return new LightToolbar(); }
}

class DarkThemeFactory implements UIFactory {
    public Button createButton() { return new DarkButton(); }
    public Toolbar createToolbar() { return new DarkToolbar(); }
}

class DocumentEditor {
    private final Button button;
    private final Toolbar toolbar;
    DocumentEditor(UIFactory factory) {
        button = factory.createButton();
        toolbar = factory.createToolbar();
    }
    void paint() {
        System.out.println("--- Document Editor ---");
        toolbar.show();
        button.render();
    }
}

public class AbstractFactory {
    public static void main(String[] args) {
        System.out.println("=== Abstract Factory Demo ===");
        new DocumentEditor(new LightThemeFactory()).paint();
        new DocumentEditor(new DarkThemeFactory()).paint();
        System.out.println("=== Done ===");
    }
}
