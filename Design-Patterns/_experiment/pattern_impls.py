"""GoF design pattern implementations for all tutorial languages."""

from __future__ import annotations

IMPLEMENTATIONS: dict[str, dict[str, str]] = {
    "Singleton": {
        "java": """/*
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
""",
        "js": """/*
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
""",
        "ts": """/*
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
""",
        "cpp": """/*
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
        std::cout << "[Singleton] AppConfig constructed\\n";
    }

    AppConfig(const AppConfig&) = delete;
    AppConfig& operator=(const AppConfig&) = delete;

    std::string environment_;
    std::map<std::string, std::string> settings_;
};

int main() {
    std::cout << "=== Singleton Demo ===\\n";
    AppConfig& first = AppConfig::getInstance();
    AppConfig& second = AppConfig::getInstance();
    std::cout << "Same instance: " << std::boolalpha << (&first == &second) << "\\n";
    first.set("theme", "dark");
    std::cout << "Environment: " << second.environment() << "\\n";
    std::cout << "Theme from second ref: " << second.get("theme") << "\\n";
    std::cout << "=== Done ===\\n";
    return 0;
}
""",
        "cs": """/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */
sealed class AppConfig
{
    private static readonly Lazy<AppConfig> InstanceField = new(() => new AppConfig());
    public static AppConfig Instance => InstanceField.Value;

    public string Environment { get; } = "production";
    private readonly Dictionary<string, string> settings = new()
    {
        ["theme"] = "light",
        ["locale"] = "en-US",
    };

    private AppConfig()
    {
        Console.WriteLine("[Singleton] AppConfig constructed");
    }

    public string Get(string key) => settings.TryGetValue(key, out var v) ? v : "";
    public void Set(string key, string value) => settings[key] = value;
}

Console.WriteLine("=== Singleton Demo ===");
var first = AppConfig.Instance;
var second = AppConfig.Instance;
Console.WriteLine($"Same instance: {ReferenceEquals(first, second)}");
first.Set("theme", "dark");
Console.WriteLine($"Environment: {second.Environment}");
Console.WriteLine($"Theme from second ref: {second.Get("theme")}");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */
package main

import (
	"fmt"
	"sync"
)

type AppConfig struct {
	Environment string
	settings    map[string]string
}

var (
	configOnce sync.Once
	configInst *AppConfig
)

func GetAppConfig() *AppConfig {
	configOnce.Do(func() {
		configInst = &AppConfig{
			Environment: "production",
			settings: map[string]string{
				"theme":  "light",
				"locale": "en-US",
			},
		}
		fmt.Println("[Singleton] AppConfig constructed")
	})
	return configInst
}

func (c *AppConfig) Get(key string) string { return c.settings[key] }
func (c *AppConfig) Set(key, value string) { c.settings[key] = value }

func main() {
	fmt.Println("=== Singleton Demo ===")
	first := GetAppConfig()
	second := GetAppConfig()
	fmt.Printf("Same instance: %v\\n", first == second)
	first.Set("theme", "dark")
	fmt.Printf("Environment: %s\\n", second.Environment)
	fmt.Printf("Theme from second ref: %s\\n", second.Get("theme"))
	fmt.Println("=== Done ===")
}
""",
        "py": """\"\"\"
Singleton Pattern (creational)
Theme: AppConfig / Document creation
Ensure a single AppConfig instance with global access.
\"\"\"

from __future__ import annotations

from threading import Lock
from typing import ClassVar


class AppConfig:
    _instance: ClassVar[AppConfig | None] = None
    _lock: ClassVar[Lock] = Lock()

    def __init__(self) -> None:
        self.environment = "production"
        self.settings = {"theme": "light", "locale": "en-US"}
        print("[Singleton] AppConfig constructed")

    @classmethod
    def get_instance(cls) -> AppConfig:
        if cls._instance is None:
            with cls._lock:
                if cls._instance is None:
                    cls._instance = cls()
        return cls._instance


def main() -> None:
    print("=== Singleton Demo ===")
    first = AppConfig.get_instance()
    second = AppConfig.get_instance()
    print(f"Same instance: {first is second}")
    first.settings["theme"] = "dark"
    print(f"Environment: {second.environment}")
    print(f"Theme from second ref: {second.settings['theme']}")
    print("=== Done ===")


if __name__ == "__main__":
    main()
""",
    },
    "FactoryMethod": {
        "java": """/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */

interface Document {
    void open();
    String type();
}

class HtmlDocument implements Document {
    public void open() { System.out.println("[HtmlDocument] Rendering HTML report"); }
    public String type() { return "HTML"; }
}

class PdfDocument implements Document {
    public void open() { System.out.println("[PdfDocument] Rendering PDF report"); }
    public String type() { return "PDF"; }
}

abstract static class DocumentCreator {
    abstract Document createDocument();
    void deliver() {
        Document doc = createDocument();
        System.out.println("Delivering " + doc.type() + " document");
        doc.open();
    }
}

static class WebCreator extends DocumentCreator {
    Document createDocument() { return new HtmlDocument(); }
}

static class PrintCreator extends DocumentCreator {
    Document createDocument() { return new PdfDocument(); }
}

public class FactoryMethod {
    public static void main(String[] args) {
        System.out.println("=== Factory Method Demo ===");
        DocumentCreator web = new WebCreator();
        DocumentCreator print = new PrintCreator();
        web.deliver();
        print.deliver();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */

class HtmlDocument {
  open() { console.log("[HtmlDocument] Rendering HTML report"); }
  type() { return "HTML"; }
}

class PdfDocument {
  open() { console.log("[PdfDocument] Rendering PDF report"); }
  type() { return "PDF"; }
}

class DocumentCreator {
  createDocument() { throw new Error("override createDocument"); }
  deliver() {
    const doc = this.createDocument();
    console.log(`Delivering ${doc.type()} document`);
    doc.open();
  }
}

class WebCreator extends DocumentCreator {
  createDocument() { return new HtmlDocument(); }
}

class PrintCreator extends DocumentCreator {
  createDocument() { return new PdfDocument(); }
}

function main() {
  console.log("=== Factory Method Demo ===");
  new WebCreator().deliver();
  new PrintCreator().deliver();
  console.log("=== Done ===");
}

main();
""",
        "ts": """/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */

interface Document {
  open(): void;
  type(): string;
}

class HtmlDocument implements Document {
  open(): void { console.log("[HtmlDocument] Rendering HTML report"); }
  type(): string { return "HTML"; }
}

class PdfDocument implements Document {
  open(): void { console.log("[PdfDocument] Rendering PDF report"); }
  type(): string { return "PDF"; }
}

abstract class DocumentCreator {
  abstract createDocument(): Document;
  deliver(): void {
    const doc = this.createDocument();
    console.log(`Delivering ${doc.type()} document`);
    doc.open();
  }
}

class WebCreator extends DocumentCreator {
  createDocument(): Document { return new HtmlDocument(); }
}

class PrintCreator extends DocumentCreator {
  createDocument(): Document { return new PdfDocument(); }
}

function main(): void {
  console.log("=== Factory Method Demo ===");
  new WebCreator().deliver();
  new PrintCreator().deliver();
  console.log("=== Done ===");
}

main();
""",
        "cpp": """/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */
#include <iostream>
#include <memory>
#include <string>

struct Document {
    virtual ~Document() = default;
    virtual void open() const = 0;
    virtual std::string type() const = 0;
};

struct HtmlDocument : Document {
    void open() const override { std::cout << "[HtmlDocument] Rendering HTML report\\n"; }
    std::string type() const override { return "HTML"; }
};

struct PdfDocument : Document {
    void open() const override { std::cout << "[PdfDocument] Rendering PDF report\\n"; }
    std::string type() const override { return "PDF"; }
};

struct DocumentCreator {
    virtual ~DocumentCreator() = default;
    virtual std::unique_ptr<Document> createDocument() const = 0;
    void deliver() const {
        auto doc = createDocument();
        std::cout << "Delivering " << doc->type() << " document\\n";
        doc->open();
    }
};

struct WebCreator : DocumentCreator {
    std::unique_ptr<Document> createDocument() const override { return std::make_unique<HtmlDocument>(); }
};

struct PrintCreator : DocumentCreator {
    std::unique_ptr<Document> createDocument() const override { return std::make_unique<PdfDocument>(); }
};

int main() {
    std::cout << "=== Factory Method Demo ===\\n";
    WebCreator web;
    PrintCreator print;
    web.deliver();
    print.deliver();
    std::cout << "=== Done ===\\n";
    return 0;
}
""",
        "cs": """/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */
interface IDocument
{
    void Open();
    string Type();
}

sealed class HtmlDocument : IDocument
{
    public void Open() => Console.WriteLine("[HtmlDocument] Rendering HTML report");
    public string Type() => "HTML";
}

sealed class PdfDocument : IDocument
{
    public void Open() => Console.WriteLine("[PdfDocument] Rendering PDF report");
    public string Type() => "PDF";
}

abstract class DocumentCreator
{
    protected abstract IDocument CreateDocument();
    public void Deliver()
    {
        var doc = CreateDocument();
        Console.WriteLine($"Delivering {doc.Type()} document");
        doc.Open();
    }
}

sealed class WebCreator : DocumentCreator
{
    protected override IDocument CreateDocument() => new HtmlDocument();
}

sealed class PrintCreator : DocumentCreator
{
    protected override IDocument CreateDocument() => new PdfDocument();
}

Console.WriteLine("=== Factory Method Demo ===");
new WebCreator().Deliver();
new PrintCreator().Deliver();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * FactoryMethod Pattern (creational)
 * Theme: AppConfig / Document creation
 * Subclasses decide which Document product to create.
 */
package main

import "fmt"

type Document interface {
	Open()
	Type() string
}

type HtmlDocument struct{}

func (HtmlDocument) Open()  { fmt.Println("[HtmlDocument] Rendering HTML report") }
func (HtmlDocument) Type() string { return "HTML" }

type PdfDocument struct{}

func (PdfDocument) Open()  { fmt.Println("[PdfDocument] Rendering PDF report") }
func (PdfDocument) Type() string { return "PDF" }

type DocumentCreator interface {
	CreateDocument() Document
	Deliver()
}

type WebCreator struct{}

func (WebCreator) CreateDocument() Document { return HtmlDocument{} }
func (c WebCreator) Deliver() {
	doc := c.CreateDocument()
	fmt.Printf("Delivering %s document\\n", doc.Type())
	doc.Open()
}

type PrintCreator struct{}

func (PrintCreator) CreateDocument() Document { return PdfDocument{} }
func (c PrintCreator) Deliver() {
	doc := c.CreateDocument()
	fmt.Printf("Delivering %s document\\n", doc.Type())
	doc.Open()
}

func main() {
	fmt.Println("=== Factory Method Demo ===")
	var web DocumentCreator = WebCreator{}
	var print DocumentCreator = PrintCreator{}
	web.Deliver()
	print.Deliver()
	fmt.Println("=== Done ===")
}
""",
        "py": """\"\"\"
FactoryMethod Pattern (creational)
Theme: AppConfig / Document creation
Subclasses decide which Document product to create.
\"\"\"

from __future__ import annotations

from abc import ABC, abstractmethod


class Document(ABC):
    @abstractmethod
    def open(self) -> None: ...

    @abstractmethod
    def type(self) -> str: ...


class HtmlDocument(Document):
    def open(self) -> None:
        print("[HtmlDocument] Rendering HTML report")

    def type(self) -> str:
        return "HTML"


class PdfDocument(Document):
    def open(self) -> None:
        print("[PdfDocument] Rendering PDF report")

    def type(self) -> str:
        return "PDF"


class DocumentCreator(ABC):
    @abstractmethod
    def create_document(self) -> Document: ...

    def deliver(self) -> None:
        doc = self.create_document()
        print(f"Delivering {doc.type()} document")
        doc.open()


class WebCreator(DocumentCreator):
    def create_document(self) -> Document:
        return HtmlDocument()


class PrintCreator(DocumentCreator):
    def create_document(self) -> Document:
        return PdfDocument()


def main() -> None:
    print("=== Factory Method Demo ===")
    WebCreator().deliver()
    PrintCreator().deliver()
    print("=== Done ===")


if __name__ == "__main__":
    main()
""",
    },
    "AbstractFactory": {
        "java": """/*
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
""",
        "js": """/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */

const lightFactory = {
  createButton: () => ({ render: () => console.log("[LightButton] Primary action") }),
  createToolbar: () => ({ show: () => console.log("[LightToolbar] Save | Export") }),
};

const darkFactory = {
  createButton: () => ({ render: () => console.log("[DarkButton] Primary action") }),
  createToolbar: () => ({ show: () => console.log("[DarkToolbar] Save | Export") }),
};

function DocumentEditor(factory) {
  this.button = factory.createButton();
  this.toolbar = factory.createToolbar();
}
DocumentEditor.prototype.paint = function () {
  console.log("--- Document Editor ---");
  this.toolbar.show();
  this.button.render();
};

function main() {
  console.log("=== Abstract Factory Demo ===");
  new DocumentEditor(lightFactory).paint();
  new DocumentEditor(darkFactory).paint();
  console.log("=== Done ===");
}

main();
""",
        "ts": """/*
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
""",
        "cpp": """/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */
#include <iostream>
#include <memory>

struct Button { virtual ~Button() = default; virtual void render() const = 0; };
struct Toolbar { virtual ~Toolbar() = default; virtual void show() const = 0; };

struct LightButton : Button { void render() const override { std::cout << "[LightButton] Primary action\\n"; } };
struct DarkButton : Button { void render() const override { std::cout << "[DarkButton] Primary action\\n"; } };
struct LightToolbar : Toolbar { void show() const override { std::cout << "[LightToolbar] Save | Export\\n"; } };
struct DarkToolbar : Toolbar { void show() const override { std::cout << "[DarkToolbar] Save | Export\\n"; } };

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
        std::cout << "--- Document Editor ---\\n";
        toolbar->show();
        button->render();
    }
};

int main() {
    std::cout << "=== Abstract Factory Demo ===\\n";
    DocumentEditor light(LightThemeFactory{});
    DocumentEditor dark(DarkThemeFactory{});
    light.paint();
    dark.paint();
    std::cout << "=== Done ===\\n";
    return 0;
}
""",
        "cs": """/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */
interface IButton { void Render(); }
interface IToolbar { void Show(); }

interface IUIFactory
{
    IButton CreateButton();
    IToolbar CreateToolbar();
}

sealed class LightThemeFactory : IUIFactory
{
    public IButton CreateButton() => new LightButton();
    public IToolbar CreateToolbar() => new LightToolbar();
}

sealed class DarkThemeFactory : IUIFactory
{
    public IButton CreateButton() => new DarkButton();
    public IToolbar CreateToolbar() => new DarkToolbar();
}

sealed class LightButton : IButton { public void Render() => Console.WriteLine("[LightButton] Primary action"); }
sealed class DarkButton : IButton { public void Render() => Console.WriteLine("[DarkButton] Primary action"); }
sealed class LightToolbar : IToolbar { public void Show() => Console.WriteLine("[LightToolbar] Save | Export"); }
sealed class DarkToolbar : IToolbar { public void Show() => Console.WriteLine("[DarkToolbar] Save | Export"); }

class DocumentEditor
{
    private readonly IButton button;
    private readonly IToolbar toolbar;
    public DocumentEditor(IUIFactory factory)
    {
        button = factory.CreateButton();
        toolbar = factory.CreateToolbar();
    }
    public void Paint()
    {
        Console.WriteLine("--- Document Editor ---");
        toolbar.Show();
        button.Render();
    }
}

Console.WriteLine("=== Abstract Factory Demo ===");
new DocumentEditor(new LightThemeFactory()).Paint();
new DocumentEditor(new DarkThemeFactory()).Paint();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * AbstractFactory Pattern (creational)
 * Theme: AppConfig / Document creation
 * Create families of related UI widgets for a Document editor theme.
 */
package main

import "fmt"

type Button interface{ Render() }
type Toolbar interface{ Show() }

type UIFactory interface {
	CreateButton() Button
	CreateToolbar() Toolbar
}

type lightButton struct{}
func (lightButton) Render() { fmt.Println("[LightButton] Primary action") }

type darkButton struct{}
func (darkButton) Render() { fmt.Println("[DarkButton] Primary action") }

type lightToolbar struct{}
func (lightToolbar) Show() { fmt.Println("[LightToolbar] Save | Export") }

type darkToolbar struct{}
func (darkToolbar) Show() { fmt.Println("[DarkToolbar] Save | Export") }

type LightThemeFactory struct{}
func (LightThemeFactory) CreateButton() Button  { return lightButton{} }
func (LightThemeFactory) CreateToolbar() Toolbar { return lightToolbar{} }

type DarkThemeFactory struct{}
func (DarkThemeFactory) CreateButton() Button  { return darkButton{} }
func (DarkThemeFactory) CreateToolbar() Toolbar { return darkToolbar{} }

type DocumentEditor struct {
	button  Button
	toolbar Toolbar
}

func NewDocumentEditor(f UIFactory) DocumentEditor {
	return DocumentEditor{button: f.CreateButton(), toolbar: f.CreateToolbar()}
}

func (e DocumentEditor) Paint() {
	fmt.Println("--- Document Editor ---")
	e.toolbar.Show()
	e.button.Render()
}

func main() {
	fmt.Println("=== Abstract Factory Demo ===")
	NewDocumentEditor(LightThemeFactory{}).Paint()
	NewDocumentEditor(DarkThemeFactory{}).Paint()
	fmt.Println("=== Done ===")
}
""",
        "py": """\"\"\"
AbstractFactory Pattern (creational)
Theme: AppConfig / Document creation
Create families of related UI widgets for a Document editor theme.
\"\"\"

from __future__ import annotations

from abc import ABC, abstractmethod


class Button(ABC):
    @abstractmethod
    def render(self) -> None: ...


class Toolbar(ABC):
    @abstractmethod
    def show(self) -> None: ...


class LightButton(Button):
    def render(self) -> None:
        print("[LightButton] Primary action")


class DarkButton(Button):
    def render(self) -> None:
        print("[DarkButton] Primary action")


class LightToolbar(Toolbar):
    def show(self) -> None:
        print("[LightToolbar] Save | Export")


class DarkToolbar(Toolbar):
    def show(self) -> None:
        print("[DarkToolbar] Save | Export")


class UIFactory(ABC):
    @abstractmethod
    def create_button(self) -> Button: ...

    @abstractmethod
    def create_toolbar(self) -> Toolbar: ...


class LightThemeFactory(UIFactory):
    def create_button(self) -> Button:
        return LightButton()

    def create_toolbar(self) -> Toolbar:
        return LightToolbar()


class DarkThemeFactory(UIFactory):
    def create_button(self) -> Button:
        return DarkButton()

    def create_toolbar(self) -> Toolbar:
        return DarkToolbar()


class DocumentEditor:
    def __init__(self, factory: UIFactory) -> None:
        self._button = factory.create_button()
        self._toolbar = factory.create_toolbar()

    def paint(self) -> None:
        print("--- Document Editor ---")
        self._toolbar.show()
        self._button.render()


def main() -> None:
    print("=== Abstract Factory Demo ===")
    DocumentEditor(LightThemeFactory()).paint()
    DocumentEditor(DarkThemeFactory()).paint()
    print("=== Done ===")


if __name__ == "__main__":
    main()
""",
    },
    "Builder": {
        "java": """/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */

class Document {
    private String title = "Untitled";
    private String author = "Anonymous";
    private boolean includeToc;
    private boolean includeIndex;

    void summary() {
        System.out.println("Document{title='" + title + "', author='" + author
            + "', toc=" + includeToc + ", index=" + includeIndex + "}");
    }

    static class Builder {
        private final Document doc = new Document();
        Builder title(String t) { doc.title = t; return this; }
        Builder author(String a) { doc.author = a; return this; }
        Builder withToc() { doc.includeToc = true; return this; }
        Builder withIndex() { doc.includeIndex = true; return this; }
        Document build() { return doc; }
    }
}

public class Builder {
    public static void main(String[] args) {
        System.out.println("=== Builder Demo ===");
        Document manual = new Document.Builder()
            .title("Design Patterns Guide")
            .author("GoF Team")
            .withToc()
            .withIndex()
            .build();
        manual.summary();
        Document draft = new Document.Builder().title("Draft Notes").build();
        draft.summary();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */

class DocumentBuilder {
  constructor() {
    this.doc = { title: "Untitled", author: "Anonymous", includeToc: false, includeIndex: false };
  }
  title(t) { this.doc.title = t; return this; }
  author(a) { this.doc.author = a; return this; }
  withToc() { this.doc.includeToc = true; return this; }
  withIndex() { this.doc.includeIndex = true; return this; }
  build() { return this.doc; }
}

function summary(doc) {
  console.log(`Document{title='${doc.title}', author='${doc.author}', toc=${doc.includeToc}, index=${doc.includeIndex}}`);
}

function main() {
  console.log("=== Builder Demo ===");
  const manual = new DocumentBuilder()
    .title("Design Patterns Guide")
    .author("GoF Team")
    .withToc()
    .withIndex()
    .build();
  summary(manual);
  summary(new DocumentBuilder().title("Draft Notes").build());
  console.log("=== Done ===");
}

main();
""",
        "ts": """/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */

interface Document {
  title: string;
  author: string;
  includeToc: boolean;
  includeIndex: boolean;
}

class DocumentBuilder {
  private doc: Document = {
    title: "Untitled",
    author: "Anonymous",
    includeToc: false,
    includeIndex: false,
  };

  title(t: string): this { this.doc.title = t; return this; }
  author(a: string): this { this.doc.author = a; return this; }
  withToc(): this { this.doc.includeToc = true; return this; }
  withIndex(): this { this.doc.includeIndex = true; return this; }
  build(): Document { return { ...this.doc }; }
}

function summary(doc: Document): void {
  console.log(`Document{title='${doc.title}', author='${doc.author}', toc=${doc.includeToc}, index=${doc.includeIndex}}`);
}

function main(): void {
  console.log("=== Builder Demo ===");
  const manual = new DocumentBuilder()
    .title("Design Patterns Guide")
    .author("GoF Team")
    .withToc()
    .withIndex()
    .build();
  summary(manual);
  summary(new DocumentBuilder().title("Draft Notes").build());
  console.log("=== Done ===");
}

main();
""",
        "cpp": """/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */
#include <iostream>
#include <string>

struct Document {
    std::string title = "Untitled";
    std::string author = "Anonymous";
    bool includeToc = false;
    bool includeIndex = false;

    void summary() const {
        std::cout << "Document{title='" << title << "', author='" << author
                  << "', toc=" << std::boolalpha << includeToc
                  << ", index=" << includeIndex << "}\\n";
    }
};

struct DocumentBuilder {
    Document doc;
    DocumentBuilder& title(const std::string& t) { doc.title = t; return *this; }
    DocumentBuilder& author(const std::string& a) { doc.author = a; return *this; }
    DocumentBuilder& withToc() { doc.includeToc = true; return *this; }
    DocumentBuilder& withIndex() { doc.includeIndex = true; return *this; }
    Document build() const { return doc; }
};

int main() {
    std::cout << "=== Builder Demo ===\\n";
    Document manual = DocumentBuilder{}
        .title("Design Patterns Guide")
        .author("GoF Team")
        .withToc()
        .withIndex()
        .build();
    manual.summary();
    DocumentBuilder{}.title("Draft Notes").build().summary();
    std::cout << "=== Done ===\\n";
    return 0;
}
""",
        "cs": """/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */
class Document
{
    public string Title { get; set; } = "Untitled";
    public string Author { get; set; } = "Anonymous";
    public bool IncludeToc { get; set; }
    public bool IncludeIndex { get; set; }

    public void Summary() =>
        Console.WriteLine($"Document{{title='{Title}', author='{Author}', toc={IncludeToc}, index={IncludeIndex}}}");
}

class DocumentBuilder
{
    private readonly Document doc = new();
    public DocumentBuilder Title(string t) { doc.Title = t; return this; }
    public DocumentBuilder Author(string a) { doc.Author = a; return this; }
    public DocumentBuilder WithToc() { doc.IncludeToc = true; return this; }
    public DocumentBuilder WithIndex() { doc.IncludeIndex = true; return this; }
    public Document Build() => doc;
}

Console.WriteLine("=== Builder Demo ===");
new DocumentBuilder()
    .Title("Design Patterns Guide")
    .Author("GoF Team")
    .WithToc()
    .WithIndex()
    .Build()
    .Summary();
new DocumentBuilder().Title("Draft Notes").Build().Summary();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Builder Pattern (creational)
 * Theme: AppConfig / Document creation
 * Step-by-step construction of a complex Document.
 */
package main

import "fmt"

type Document struct {
	Title        string
	Author       string
	IncludeToc   bool
	IncludeIndex bool
}

func (d Document) Summary() {
	fmt.Printf("Document{title='%s', author='%s', toc=%t, index=%t}\\n",
		d.Title, d.Author, d.IncludeToc, d.IncludeIndex)
}

type DocumentBuilder struct{ doc Document }

func NewDocumentBuilder() DocumentBuilder {
	return DocumentBuilder{doc: Document{Title: "Untitled", Author: "Anonymous"}}
}

func (b DocumentBuilder) Title(t string) DocumentBuilder { b.doc.Title = t; return b }
func (b DocumentBuilder) Author(a string) DocumentBuilder { b.doc.Author = a; return b }
func (b DocumentBuilder) WithToc() DocumentBuilder { b.doc.IncludeToc = true; return b }
func (b DocumentBuilder) WithIndex() DocumentBuilder { b.doc.IncludeIndex = true; return b }
func (b DocumentBuilder) Build() Document { return b.doc }

func main() {
	fmt.Println("=== Builder Demo ===")
	NewDocumentBuilder().
		Title("Design Patterns Guide").
		Author("GoF Team").
		WithToc().
		WithIndex().
		Build().
		Summary()
	NewDocumentBuilder().Title("Draft Notes").Build().Summary()
	fmt.Println("=== Done ===")
}
""",
        "py": """\"\"\"
Builder Pattern (creational)
Theme: AppConfig / Document creation
Step-by-step construction of a complex Document.
\"\"\"

from __future__ import annotations

from dataclasses import dataclass, field


@dataclass
class Document:
    title: str = "Untitled"
    author: str = "Anonymous"
    include_toc: bool = False
    include_index: bool = False

    def summary(self) -> None:
        print(
            f"Document{{title='{self.title}', author='{self.author}', "
            f"toc={self.include_toc}, index={self.include_index}}}"
        )


class DocumentBuilder:
    def __init__(self) -> None:
        self._doc = Document()

    def title(self, value: str) -> DocumentBuilder:
        self._doc.title = value
        return self

    def author(self, value: str) -> DocumentBuilder:
        self._doc.author = value
        return self

    def with_toc(self) -> DocumentBuilder:
        self._doc.include_toc = True
        return self

    def with_index(self) -> DocumentBuilder:
        self._doc.include_index = True
        return self

    def build(self) -> Document:
        return self._doc


def main() -> None:
    print("=== Builder Demo ===")
    DocumentBuilder().title("Design Patterns Guide").author("GoF Team").with_toc().with_index().build().summary()
    DocumentBuilder().title("Draft Notes").build().summary()
    print("=== Done ===")


if __name__ == "__main__":
    main()
""",
    },
    "Prototype": {
        "java": """/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */

interface Prototype<T> { T copy(); }

class Document implements Prototype<Document> {
    String title;
    java.util.List<String> sections;

    Document(String title, java.util.List<String> sections) {
        this.title = title;
        this.sections = new java.util.ArrayList<>(sections);
    }

    public Document copy() {
        return new Document(title, sections);
    }

    void addSection(String s) { sections.add(s); }

    void show() {
        System.out.println(title + " -> " + sections);
    }
}

class DocumentRegistry {
    private final java.util.Map<String, Document> templates = new java.util.HashMap<>();
    void register(String key, Document doc) { templates.put(key, doc); }
    Document create(String key) { return templates.get(key).copy(); }
}

public class Prototype {
    public static void main(String[] args) {
        System.out.println("=== Prototype Demo ===");
        DocumentRegistry registry = new DocumentRegistry();
        Document invoice = new Document("Invoice", new java.util.ArrayList<>(java.util.List.of("Header", "Line Items")));
        registry.register("invoice", invoice);
        Document copy = registry.create("invoice");
        copy.addSection("Totals");
        System.out.println("Template:");
        invoice.show();
        System.out.println("Clone:");
        copy.show();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */

class Document {
  constructor(title, sections) {
    this.title = title;
    this.sections = [...sections];
  }
  copy() { return new Document(this.title, this.sections); }
  addSection(s) { this.sections.push(s); }
  show() { console.log(`${this.title} -> ${JSON.stringify(this.sections)}`); }
}

class DocumentRegistry {
  constructor() { this.templates = new Map(); }
  register(key, doc) { this.templates.set(key, doc); }
  create(key) { return this.templates.get(key).copy(); }
}

function main() {
  console.log("=== Prototype Demo ===");
  const registry = new DocumentRegistry();
  const invoice = new Document("Invoice", ["Header", "Line Items"]);
  registry.register("invoice", invoice);
  const copy = registry.create("invoice");
  copy.addSection("Totals");
  console.log("Template:");
  invoice.show();
  console.log("Clone:");
  copy.show();
  console.log("=== Done ===");
}

main();
""",
        "ts": """/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */

interface Prototype<T> { copy(): T; }

class Document implements Prototype<Document> {
  constructor(public title: string, public sections: string[]) {}
  copy(): Document { return new Document(this.title, [...this.sections]); }
  addSection(section: string): void { this.sections.push(section); }
  show(): void { console.log(`${this.title} -> ${JSON.stringify(this.sections)}`); }
}

class DocumentRegistry {
  private templates = new Map<string, Document>();
  register(key: string, doc: Document): void { this.templates.set(key, doc); }
  create(key: string): Document { return this.templates.get(key)!.copy(); }
}

function main(): void {
  console.log("=== Prototype Demo ===");
  const registry = new DocumentRegistry();
  const invoice = new Document("Invoice", ["Header", "Line Items"]);
  registry.register("invoice", invoice);
  const copy = registry.create("invoice");
  copy.addSection("Totals");
  console.log("Template:");
  invoice.show();
  console.log("Clone:");
  copy.show();
  console.log("=== Done ===");
}

main();
""",
        "cpp": """/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */
#include <iostream>
#include <map>
#include <memory>
#include <string>
#include <vector>

struct Document {
    std::string title;
    std::vector<std::string> sections;

    Document copy() const { return Document{title, sections}; }
    void addSection(const std::string& s) { sections.push_back(s); }
    void show() const {
        std::cout << title << " -> [";
        for (size_t i = 0; i < sections.size(); ++i) {
            if (i) std::cout << ", ";
            std::cout << sections[i];
        }
        std::cout << "]\\n";
    }
};

struct DocumentRegistry {
    std::map<std::string, Document> templates;
    void registerTemplate(const std::string& key, Document doc) { templates[key] = std::move(doc); }
    Document create(const std::string& key) const { return templates.at(key).copy(); }
};

int main() {
    std::cout << "=== Prototype Demo ===\\n";
    DocumentRegistry registry;
    registry.registerTemplate("invoice", Document{"Invoice", {"Header", "Line Items"}});
    Document copy = registry.create("invoice");
    copy.addSection("Totals");
    std::cout << "Template:\\n";
    registry.create("invoice").show();
    std::cout << "Clone:\\n";
    copy.show();
    std::cout << "=== Done ===\\n";
    return 0;
}
""",
        "cs": """/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */
class Document
{
    public string Title { get; }
    public List<string> Sections { get; }

    public Document(string title, IEnumerable<string> sections)
    {
        Title = title;
        Sections = sections.ToList();
    }

    public Document Copy() => new(Title, Sections);
    public void AddSection(string section) => Sections.Add(section);
    public void Show() => Console.WriteLine($"{Title} -> [{string.Join(", ", Sections)}]");
}

class DocumentRegistry
{
    private readonly Dictionary<string, Document> templates = new();
    public void Register(string key, Document doc) => templates[key] = doc;
    public Document Create(string key) => templates[key].Copy();
}

Console.WriteLine("=== Prototype Demo ===");
var registry = new DocumentRegistry();
var invoice = new Document("Invoice", new[] { "Header", "Line Items" });
registry.Register("invoice", invoice);
var copy = registry.Create("invoice");
copy.AddSection("Totals");
Console.WriteLine("Template:");
invoice.Show();
Console.WriteLine("Clone:");
copy.Show();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Prototype Pattern (creational)
 * Theme: AppConfig / Document creation
 * Clone Document templates instead of rebuilding from scratch.
 */
package main

import "fmt"

type Document struct {
	Title    string
	Sections []string
}

func (d Document) Copy() Document {
	sections := make([]string, len(d.Sections))
	copy(sections, d.Sections)
	return Document{Title: d.Title, Sections: sections}
}

func (d *Document) AddSection(s string) { d.Sections = append(d.Sections, s) }

func (d Document) Show() { fmt.Printf("%s -> %v\\n", d.Title, d.Sections) }

type DocumentRegistry struct{ templates map[string]Document }

func NewDocumentRegistry() *DocumentRegistry {
	return &DocumentRegistry{templates: make(map[string]Document)}
}

func (r *DocumentRegistry) Register(key string, doc Document) { r.templates[key] = doc }
func (r *DocumentRegistry) Create(key string) Document { return r.templates[key].Copy() }

func main() {
	fmt.Println("=== Prototype Demo ===")
	registry := NewDocumentRegistry()
	registry.Register("invoice", Document{Title: "Invoice", Sections: []string{"Header", "Line Items"}})
	copyDoc := registry.Create("invoice")
	copyDoc.AddSection("Totals")
	fmt.Println("Template:")
	registry.templates["invoice"].Show()
	fmt.Println("Clone:")
	copyDoc.Show()
	fmt.Println("=== Done ===")
}
""",
        "py": """\"\"\"
Prototype Pattern (creational)
Theme: AppConfig / Document creation
Clone Document templates instead of rebuilding from scratch.
\"\"\"

from __future__ import annotations

import copy
from dataclasses import dataclass, field


@dataclass
class Document:
    title: str
    sections: list[str] = field(default_factory=list)

    def copy(self) -> Document:
        return Document(self.title, self.sections.copy())

    def add_section(self, section: str) -> None:
        self.sections.append(section)

    def show(self) -> None:
        print(f"{self.title} -> {self.sections}")


class DocumentRegistry:
    def __init__(self) -> None:
        self._templates: dict[str, Document] = {}

    def register(self, key: str, doc: Document) -> None:
        self._templates[key] = doc

    def create(self, key: str) -> Document:
        return self._templates[key].copy()


def main() -> None:
    print("=== Prototype Demo ===")
    registry = DocumentRegistry()
    invoice = Document("Invoice", ["Header", "Line Items"])
    registry.register("invoice", invoice)
    cloned = registry.create("invoice")
    cloned.add_section("Totals")
    print("Template:")
    invoice.show()
    print("Clone:")
    cloned.show()
    print("=== Done ===")


if __name__ == "__main__":
    main()
""",
    },
    "Adapter": {
        "java": """/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
interface Widget { void draw(); }
class LegacyCircle { void drawCircle(int x, int y, int r){ System.out.println("LegacyCircle("+x+","+y+","+r+")"); } }
class CircleAdapter implements Widget {
    private final LegacyCircle legacy; private final int x,y,r;
    CircleAdapter(LegacyCircle legacy, int x, int y, int r){ this.legacy=legacy; this.x=x; this.y=y; this.r=r; }
    public void draw(){ legacy.drawCircle(x,y,r); }
}
public class Adapter {
    public static void main(String[] args){
        System.out.println("=== Adapter Demo ===");
        Widget cardAvatar = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
        cardAvatar.draw();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
class LegacyCircle { drawCircle(x, y, r) { console.log(`LegacyCircle(${x},${y},${r})`); } }
class CircleAdapter {
  constructor(legacy, x, y, r) { this.legacy = legacy; this.x = x; this.y = y; this.r = r; }
  draw() { this.legacy.drawCircle(this.x, this.y, this.r); }
}
function main() {
  console.log("=== Adapter Demo ===");
  const cardAvatar = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
  cardAvatar.draw();
  console.log("=== Done ===");
}
main();
""",
        "ts": """/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
interface Widget { draw(): void; }
class LegacyCircle { drawCircle(x: number, y: number, r: number): void { console.log(`LegacyCircle(${x},${y},${r})`); } }
class CircleAdapter implements Widget {
  constructor(private legacy: LegacyCircle, private x: number, private y: number, private r: number) {}
  draw(): void { this.legacy.drawCircle(this.x, this.y, this.r); }
}
function main(): void {
  console.log("=== Adapter Demo ===");
  const cardAvatar: Widget = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
  cardAvatar.draw();
  console.log("=== Done ===");
}
main();
""",
        "cpp": """/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
#include <iostream>
struct Widget { virtual ~Widget() = default; virtual void draw() const = 0; };
struct LegacyCircle { void drawCircle(int x, int y, int r) const { std::cout << "LegacyCircle("<<x<<","<<y<<","<<r<<")\\n"; } };
struct CircleAdapter : Widget {
    LegacyCircle legacy; int x, y, r;
    CircleAdapter(LegacyCircle l, int x0, int y0, int r0) : legacy(l), x(x0), y(y0), r(r0) {}
    void draw() const override { legacy.drawCircle(x, y, r); }
};
int main() {
    std::cout << "=== Adapter Demo ===\\n";
    CircleAdapter cardAvatar(LegacyCircle{}, 20, 12, 8);
    cardAvatar.draw();
    std::cout << "=== Done ===\\n";
}
""",
        "cs": """/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
interface IWidget { void Draw(); }
sealed class LegacyCircle { public void DrawCircle(int x, int y, int r) => Console.WriteLine($"LegacyCircle({x},{y},{r})"); }
sealed class CircleAdapter : IWidget {
    private readonly LegacyCircle legacy; private readonly int x, y, r;
    public CircleAdapter(LegacyCircle legacy, int x, int y, int r){ this.legacy = legacy; this.x = x; this.y = y; this.r = r; }
    public void Draw() => legacy.DrawCircle(x, y, r);
}
Console.WriteLine("=== Adapter Demo ===");
IWidget cardAvatar = new CircleAdapter(new LegacyCircle(), 20, 12, 8);
cardAvatar.Draw();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
package main
import "fmt"
type Widget interface{ Draw() }
type LegacyCircle struct{}
func (LegacyCircle) DrawCircle(x, y, r int){ fmt.Printf("LegacyCircle(%d,%d,%d)\\n", x, y, r) }
type CircleAdapter struct{ legacy LegacyCircle; x, y, r int }
func (a CircleAdapter) Draw(){ a.legacy.DrawCircle(a.x, a.y, a.r) }
func main(){
    fmt.Println("=== Adapter Demo ===")
    var cardAvatar Widget = CircleAdapter{legacy: LegacyCircle{}, x: 20, y: 12, r: 8}
    cardAvatar.Draw()
    fmt.Println("=== Done ===")
}
""",
        "py": """\"\"\"
Adapter Pattern (structural)
Theme: UI widgets and shapes
Convert a legacy shape API into a widget renderer interface.
\"\"\"
from __future__ import annotations
from dataclasses import dataclass
class LegacyCircle:
    def draw_circle(self, x: int, y: int, r: int) -> None:
        print(f"LegacyCircle({x},{y},{r})")
@dataclass
class CircleAdapter:
    legacy: LegacyCircle
    x: int; y: int; r: int
    def draw(self) -> None:
        self.legacy.draw_circle(self.x, self.y, self.r)
def main() -> None:
    print("=== Adapter Demo ===")
    card_avatar = CircleAdapter(LegacyCircle(), 20, 12, 8)
    card_avatar.draw()
    print("=== Done ===")
if __name__ == "__main__":
    main()
""",
    },
    "Bridge": {
        "java": """/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
interface Renderer { void renderCircle(float radius); }
class SvgRenderer implements Renderer { public void renderCircle(float radius){ System.out.println("SVG circle r=" + radius); } }
class CanvasRenderer implements Renderer { public void renderCircle(float radius){ System.out.println("Canvas circle r=" + radius); } }
abstract class Shape { protected final Renderer renderer; protected Shape(Renderer r){ renderer=r; } abstract void draw(); }
class Circle extends Shape { private final float radius; Circle(Renderer r,float radius){ super(r); this.radius=radius; } void draw(){ renderer.renderCircle(radius); } }
public class Bridge {
    public static void main(String[] args){
        System.out.println("=== Bridge Demo ===");
        new Circle(new SvgRenderer(), 10).draw();
        new Circle(new CanvasRenderer(), 10).draw();
        System.out.println("=== Done ===");
    }
}
""",
        "js": """/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
class SvgRenderer { renderCircle(radius) { console.log(`SVG circle r=${radius}`); } }
class CanvasRenderer { renderCircle(radius) { console.log(`Canvas circle r=${radius}`); } }
class Circle { constructor(renderer, radius) { this.renderer = renderer; this.radius = radius; } draw() { this.renderer.renderCircle(this.radius); } }
function main() { console.log("=== Bridge Demo ==="); new Circle(new SvgRenderer(), 10).draw(); new Circle(new CanvasRenderer(), 10).draw(); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
interface Renderer { renderCircle(radius: number): void; }
class SvgRenderer implements Renderer { renderCircle(radius: number): void { console.log(`SVG circle r=${radius}`); } }
class CanvasRenderer implements Renderer { renderCircle(radius: number): void { console.log(`Canvas circle r=${radius}`); } }
class Circle { constructor(private renderer: Renderer, private radius: number) {} draw(): void { this.renderer.renderCircle(this.radius); } }
function main(): void { console.log("=== Bridge Demo ==="); new Circle(new SvgRenderer(), 10).draw(); new Circle(new CanvasRenderer(), 10).draw(); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
#include <iostream>
#include <memory>
struct Renderer { virtual ~Renderer() = default; virtual void renderCircle(float radius) const = 0; };
struct SvgRenderer : Renderer { void renderCircle(float radius) const override { std::cout << "SVG circle r=" << radius << "\\n"; } };
struct CanvasRenderer : Renderer { void renderCircle(float radius) const override { std::cout << "Canvas circle r=" << radius << "\\n"; } };
struct Circle { std::shared_ptr<Renderer> renderer; float radius; void draw() const { renderer->renderCircle(radius); } };
int main(){ std::cout<<"=== Bridge Demo ===\\n"; Circle{std::make_shared<SvgRenderer>(),10}.draw(); Circle{std::make_shared<CanvasRenderer>(),10}.draw(); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
interface IRenderer { void RenderCircle(float radius); }
sealed class SvgRenderer : IRenderer { public void RenderCircle(float radius) => Console.WriteLine($"SVG circle r={radius}"); }
sealed class CanvasRenderer : IRenderer { public void RenderCircle(float radius) => Console.WriteLine($"Canvas circle r={radius}"); }
sealed class Circle { private readonly IRenderer renderer; private readonly float radius; public Circle(IRenderer renderer, float radius){ this.renderer=renderer; this.radius=radius; } public void Draw()=>renderer.RenderCircle(radius); }
Console.WriteLine("=== Bridge Demo ===");
new Circle(new SvgRenderer(), 10).Draw();
new Circle(new CanvasRenderer(), 10).Draw();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
package main
import "fmt"
type Renderer interface{ RenderCircle(radius float64) }
type SvgRenderer struct{}; func (SvgRenderer) RenderCircle(radius float64){ fmt.Printf("SVG circle r=%.1f\\n", radius) }
type CanvasRenderer struct{}; func (CanvasRenderer) RenderCircle(radius float64){ fmt.Printf("Canvas circle r=%.1f\\n", radius) }
type Circle struct{ renderer Renderer; radius float64 }
func (c Circle) Draw(){ c.renderer.RenderCircle(c.radius) }
func main(){ fmt.Println("=== Bridge Demo ==="); Circle{renderer: SvgRenderer{}, radius: 10}.Draw(); Circle{renderer: CanvasRenderer{}, radius: 10}.Draw(); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Bridge Pattern (structural)
Theme: UI widgets and shapes
Separate shape abstraction from renderer implementation.
\"\"\"
from __future__ import annotations
from dataclasses import dataclass
class Renderer:
    def render_circle(self, radius: float) -> None: raise NotImplementedError
class SvgRenderer(Renderer):
    def render_circle(self, radius: float) -> None: print(f"SVG circle r={radius}")
class CanvasRenderer(Renderer):
    def render_circle(self, radius: float) -> None: print(f"Canvas circle r={radius}")
@dataclass
class Circle:
    renderer: Renderer; radius: float
    def draw(self) -> None: self.renderer.render_circle(self.radius)
def main() -> None:
    print("=== Bridge Demo ===")
    Circle(SvgRenderer(), 10).draw(); Circle(CanvasRenderer(), 10).draw()
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Composite": {
        "java": """/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
interface Widget { void render(int depth); }
class Button implements Widget { private final String name; Button(String name){this.name=name;} public void render(int depth){ System.out.println("  ".repeat(depth)+"- Button:"+name); } }
class Panel implements Widget {
    private final String name; private final java.util.List<Widget> children = new java.util.ArrayList<>();
    Panel(String name){this.name=name;} void add(Widget w){children.add(w);}
    public void render(int depth){ System.out.println("  ".repeat(depth)+"+ Panel:"+name); for (Widget c: children) c.render(depth+1); }
}
public class Composite { public static void main(String[] args){
    System.out.println("=== Composite Demo ===");
    Panel root = new Panel("Dashboard"); root.add(new Button("Refresh")); Panel toolbar=new Panel("Toolbar"); toolbar.add(new Button("Save")); toolbar.add(new Button("Export")); root.add(toolbar); root.render(0);
    System.out.println("=== Done ===");
}}
""",
        "js": """/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
class Button { constructor(name) { this.name = name; } render(depth) { console.log(`${"  ".repeat(depth)}- Button:${this.name}`); } }
class Panel { constructor(name) { this.name = name; this.children = []; } add(w) { this.children.push(w); } render(depth) { console.log(`${"  ".repeat(depth)}+ Panel:${this.name}`); this.children.forEach((c) => c.render(depth + 1)); } }
function main() { console.log("=== Composite Demo ==="); const root = new Panel("Dashboard"); root.add(new Button("Refresh")); const toolbar = new Panel("Toolbar"); toolbar.add(new Button("Save")); toolbar.add(new Button("Export")); root.add(toolbar); root.render(0); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
interface Widget { render(depth: number): void; }
class Button implements Widget { constructor(private name: string) {} render(depth: number): void { console.log(`${"  ".repeat(depth)}- Button:${this.name}`); } }
class Panel implements Widget {
  private children: Widget[] = [];
  constructor(private name: string) {}
  add(w: Widget): void { this.children.push(w); }
  render(depth: number): void { console.log(`${"  ".repeat(depth)}+ Panel:${this.name}`); this.children.forEach((c) => c.render(depth + 1)); }
}
function main(): void { console.log("=== Composite Demo ==="); const root = new Panel("Dashboard"); root.add(new Button("Refresh")); const toolbar = new Panel("Toolbar"); toolbar.add(new Button("Save")); toolbar.add(new Button("Export")); root.add(toolbar); root.render(0); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct Widget{ virtual ~Widget()=default; virtual void render(int depth) const=0; };
struct Button: Widget{ std::string name; explicit Button(std::string n):name(std::move(n)){} void render(int d) const override{ std::cout<<std::string(d*2,' ')<<"- Button:"<<name<<"\\n"; } };
struct Panel: Widget{
    std::string name; std::vector<std::shared_ptr<Widget>> children; explicit Panel(std::string n):name(std::move(n)){}
    void add(std::shared_ptr<Widget> w){ children.push_back(std::move(w)); }
    void render(int d) const override{ std::cout<<std::string(d*2,' ')<<"+ Panel:"<<name<<"\\n"; for (auto& c: children) c->render(d+1); }
};
int main(){ std::cout<<"=== Composite Demo ===\\n"; auto root=std::make_shared<Panel>("Dashboard"); root->add(std::make_shared<Button>("Refresh")); auto tb=std::make_shared<Panel>("Toolbar"); tb->add(std::make_shared<Button>("Save")); tb->add(std::make_shared<Button>("Export")); root->add(tb); root->render(0); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
interface IWidget { void Render(int depth); }
sealed class Button(string name) : IWidget { public void Render(int depth) => Console.WriteLine($"{new string(' ', depth * 2)}- Button:{name}"); }
sealed class Panel(string name) : IWidget {
    private readonly List<IWidget> children = [];
    public void Add(IWidget child) => children.Add(child);
    public void Render(int depth){ Console.WriteLine($"{new string(' ', depth * 2)}+ Panel:{name}"); foreach (var c in children) c.Render(depth + 1); }
}
Console.WriteLine("=== Composite Demo ===");
var root = new Panel("Dashboard"); root.Add(new Button("Refresh")); var toolbar = new Panel("Toolbar"); toolbar.Add(new Button("Save")); toolbar.Add(new Button("Export")); root.Add(toolbar); root.Render(0);
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Composite Pattern (structural)
 * Theme: UI widgets and shapes
 * Compose widgets into trees and render uniformly.
 */
package main
import ("fmt"; "strings")
type Widget interface{ Render(depth int) }
type Button struct{ name string }; func (b Button) Render(depth int){ fmt.Printf("%s- Button:%s\\n", strings.Repeat("  ", depth), b.name) }
type Panel struct{ name string; children []Widget }
func (p *Panel) Add(w Widget){ p.children = append(p.children, w) }
func (p Panel) Render(depth int){ fmt.Printf("%s+ Panel:%s\\n", strings.Repeat("  ", depth), p.name); for _, c := range p.children { c.Render(depth+1) } }
func main(){ fmt.Println("=== Composite Demo ==="); root:=&Panel{name:"Dashboard"}; root.Add(Button{name:"Refresh"}); tb:=&Panel{name:"Toolbar"}; tb.Add(Button{name:"Save"}); tb.Add(Button{name:"Export"}); root.Add(tb); root.Render(0); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Composite Pattern (structural)
Theme: UI widgets and shapes
Compose widgets into trees and render uniformly.
\"\"\"
from __future__ import annotations
from dataclasses import dataclass, field
class Widget:
    def render(self, depth: int) -> None: raise NotImplementedError
@dataclass
class Button(Widget):
    name: str
    def render(self, depth: int) -> None: print(f"{'  '*depth}- Button:{self.name}")
@dataclass
class Panel(Widget):
    name: str
    children: list[Widget] = field(default_factory=list)
    def add(self, w: Widget) -> None: self.children.append(w)
    def render(self, depth: int) -> None:
        print(f"{'  '*depth}+ Panel:{self.name}")
        for child in self.children: child.render(depth + 1)
def main() -> None:
    print("=== Composite Demo ===")
    root = Panel("Dashboard"); root.add(Button("Refresh")); toolbar = Panel("Toolbar"); toolbar.add(Button("Save")); toolbar.add(Button("Export")); root.add(toolbar); root.render(0)
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Decorator": {
        "java": """/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
interface Widget { String draw(); }
class TextView implements Widget { public String draw(){ return "TextView"; } }
abstract class WidgetDecorator implements Widget { protected final Widget inner; WidgetDecorator(Widget w){ inner=w; } }
class BorderDecorator extends WidgetDecorator { BorderDecorator(Widget w){ super(w); } public String draw(){ return inner.draw()+" + Border"; } }
class ShadowDecorator extends WidgetDecorator { ShadowDecorator(Widget w){ super(w); } public String draw(){ return inner.draw()+" + Shadow"; } }
public class Decorator { public static void main(String[] args){
    System.out.println("=== Decorator Demo ===");
    Widget card = new ShadowDecorator(new BorderDecorator(new TextView()));
    System.out.println(card.draw()); System.out.println("=== Done ===");
}}
""",
        "js": """/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
class TextView { draw() { return "TextView"; } }
class BorderDecorator { constructor(inner) { this.inner = inner; } draw() { return `${this.inner.draw()} + Border`; } }
class ShadowDecorator { constructor(inner) { this.inner = inner; } draw() { return `${this.inner.draw()} + Shadow`; } }
function main() { console.log("=== Decorator Demo ==="); const card = new ShadowDecorator(new BorderDecorator(new TextView())); console.log(card.draw()); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
interface Widget { draw(): string; }
class TextView implements Widget { draw(): string { return "TextView"; } }
class BorderDecorator implements Widget { constructor(private inner: Widget) {} draw(): string { return `${this.inner.draw()} + Border`; } }
class ShadowDecorator implements Widget { constructor(private inner: Widget) {} draw(): string { return `${this.inner.draw()} + Shadow`; } }
function main(): void { console.log("=== Decorator Demo ==="); const card: Widget = new ShadowDecorator(new BorderDecorator(new TextView())); console.log(card.draw()); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
#include <iostream>
#include <memory>
#include <string>
struct Widget{ virtual ~Widget()=default; virtual std::string draw() const =0; };
struct TextView: Widget{ std::string draw() const override { return "TextView"; } };
struct BorderDecorator: Widget{ std::shared_ptr<Widget> inner; explicit BorderDecorator(std::shared_ptr<Widget> i):inner(std::move(i)){} std::string draw() const override { return inner->draw()+" + Border"; } };
struct ShadowDecorator: Widget{ std::shared_ptr<Widget> inner; explicit ShadowDecorator(std::shared_ptr<Widget> i):inner(std::move(i)){} std::string draw() const override { return inner->draw()+" + Shadow"; } };
int main(){ std::cout<<"=== Decorator Demo ===\\n"; std::shared_ptr<Widget> card = std::make_shared<ShadowDecorator>(std::make_shared<BorderDecorator>(std::make_shared<TextView>())); std::cout<<card->draw()<<"\\n=== Done ===\\n"; }
""",
        "cs": """/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
interface IWidget { string Draw(); }
sealed class TextView : IWidget { public string Draw() => "TextView"; }
sealed class BorderDecorator(IWidget inner) : IWidget { public string Draw() => $"{inner.Draw()} + Border"; }
sealed class ShadowDecorator(IWidget inner) : IWidget { public string Draw() => $"{inner.Draw()} + Shadow"; }
Console.WriteLine("=== Decorator Demo ===");
IWidget card = new ShadowDecorator(new BorderDecorator(new TextView()));
Console.WriteLine(card.Draw());
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Decorator Pattern (structural)
 * Theme: UI widgets and shapes
 * Decorate widgets with border and shadow behavior.
 */
package main
import "fmt"
type Widget interface{ Draw() string }
type TextView struct{}; func (TextView) Draw() string { return "TextView" }
type BorderDecorator struct{ inner Widget }; func (d BorderDecorator) Draw() string { return d.inner.Draw() + " + Border" }
type ShadowDecorator struct{ inner Widget }; func (d ShadowDecorator) Draw() string { return d.inner.Draw() + " + Shadow" }
func main(){ fmt.Println("=== Decorator Demo ==="); var card Widget = ShadowDecorator{inner: BorderDecorator{inner: TextView{}}}; fmt.Println(card.Draw()); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Decorator Pattern (structural)
Theme: UI widgets and shapes
Decorate widgets with border and shadow behavior.
\"\"\"
from __future__ import annotations
class Widget:
    def draw(self) -> str: raise NotImplementedError
class TextView(Widget):
    def draw(self) -> str: return "TextView"
class BorderDecorator(Widget):
    def __init__(self, inner: Widget) -> None: self.inner = inner
    def draw(self) -> str: return f"{self.inner.draw()} + Border"
class ShadowDecorator(Widget):
    def __init__(self, inner: Widget) -> None: self.inner = inner
    def draw(self) -> str: return f"{self.inner.draw()} + Shadow"
def main() -> None:
    print("=== Decorator Demo ===")
    card: Widget = ShadowDecorator(BorderDecorator(TextView()))
    print(card.draw()); print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Facade": {
        "java": """/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
class LayoutEngine { void arrange(){ System.out.println("Layout arranged"); } }
class PaintEngine { void paint(){ System.out.println("Widgets painted"); } }
class AnimationEngine { void play(){ System.out.println("Intro animation played"); } }
class UiFacade {
    private final LayoutEngine layout = new LayoutEngine(); private final PaintEngine paint = new PaintEngine(); private final AnimationEngine animation = new AnimationEngine();
    void renderHome(){ layout.arrange(); paint.paint(); animation.play(); }
}
public class Facade { public static void main(String[] args){ System.out.println("=== Facade Demo ==="); new UiFacade().renderHome(); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
class LayoutEngine { arrange() { console.log("Layout arranged"); } }
class PaintEngine { paint() { console.log("Widgets painted"); } }
class AnimationEngine { play() { console.log("Intro animation played"); } }
class UiFacade { constructor() { this.layout = new LayoutEngine(); this.paintEngine = new PaintEngine(); this.animation = new AnimationEngine(); } renderHome() { this.layout.arrange(); this.paintEngine.paint(); this.animation.play(); } }
function main() { console.log("=== Facade Demo ==="); new UiFacade().renderHome(); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
class LayoutEngine { arrange(): void { console.log("Layout arranged"); } }
class PaintEngine { paint(): void { console.log("Widgets painted"); } }
class AnimationEngine { play(): void { console.log("Intro animation played"); } }
class UiFacade { private layout = new LayoutEngine(); private paintEngine = new PaintEngine(); private animation = new AnimationEngine(); renderHome(): void { this.layout.arrange(); this.paintEngine.paint(); this.animation.play(); } }
function main(): void { console.log("=== Facade Demo ==="); new UiFacade().renderHome(); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
#include <iostream>
struct LayoutEngine{ void arrange() const { std::cout<<"Layout arranged\\n"; } };
struct PaintEngine{ void paint() const { std::cout<<"Widgets painted\\n"; } };
struct AnimationEngine{ void play() const { std::cout<<"Intro animation played\\n"; } };
struct UiFacade{ LayoutEngine l; PaintEngine p; AnimationEngine a; void renderHome() const { l.arrange(); p.paint(); a.play(); } };
int main(){ std::cout<<"=== Facade Demo ===\\n"; UiFacade{}.renderHome(); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
sealed class LayoutEngine { public void Arrange() => Console.WriteLine("Layout arranged"); }
sealed class PaintEngine { public void Paint() => Console.WriteLine("Widgets painted"); }
sealed class AnimationEngine { public void Play() => Console.WriteLine("Intro animation played"); }
sealed class UiFacade { private readonly LayoutEngine l = new(); private readonly PaintEngine p = new(); private readonly AnimationEngine a = new(); public void RenderHome(){ l.Arrange(); p.Paint(); a.Play(); } }
Console.WriteLine("=== Facade Demo ==="); new UiFacade().RenderHome(); Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
package main
import "fmt"
type LayoutEngine struct{}; func (LayoutEngine) Arrange(){ fmt.Println("Layout arranged") }
type PaintEngine struct{}; func (PaintEngine) Paint(){ fmt.Println("Widgets painted") }
type AnimationEngine struct{}; func (AnimationEngine) Play(){ fmt.Println("Intro animation played") }
type UiFacade struct{ l LayoutEngine; p PaintEngine; a AnimationEngine }
func (u UiFacade) RenderHome(){ u.l.Arrange(); u.p.Paint(); u.a.Play() }
func main(){ fmt.Println("=== Facade Demo ==="); UiFacade{}.RenderHome(); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Facade Pattern (structural)
Theme: UI widgets and shapes
Offer one API to compose and paint a UI scene.
\"\"\"
class LayoutEngine:
    def arrange(self) -> None: print("Layout arranged")
class PaintEngine:
    def paint(self) -> None: print("Widgets painted")
class AnimationEngine:
    def play(self) -> None: print("Intro animation played")
class UiFacade:
    def __init__(self) -> None: self.layout = LayoutEngine(); self.paint_engine = PaintEngine(); self.animation = AnimationEngine()
    def render_home(self) -> None: self.layout.arrange(); self.paint_engine.paint(); self.animation.play()
def main() -> None:
    print("=== Facade Demo ===")
    UiFacade().render_home()
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Flyweight": {
        "java": """/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
class IconStyle { final String glyph; final String color; IconStyle(String glyph, String color){ this.glyph=glyph; this.color=color; } }
class IconFactory {
    private final java.util.Map<String, IconStyle> cache = new java.util.HashMap<>();
    IconStyle get(String glyph, String color){ return cache.computeIfAbsent(glyph + ":" + color, k -> new IconStyle(glyph, color)); }
    int cached(){ return cache.size(); }
}
public class Flyweight {
    public static void main(String[] args){
        System.out.println("=== Flyweight Demo ===");
        IconFactory f = new IconFactory();
        for (int i = 0; i < 5; i++) { IconStyle s = f.get("bell", "blue"); System.out.println("Notification " + i + " uses " + s.glyph + "/" + s.color); }
        System.out.println("Cached styles: " + f.cached());
        System.out.println("=== Done ===");
    }
}
""",
        "js": """/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
class IconFactory { constructor() { this.cache = new Map(); } get(glyph, color) { const key = `${glyph}:${color}`; if (!this.cache.has(key)) this.cache.set(key, { glyph, color }); return this.cache.get(key); } cached() { return this.cache.size; } }
function main() { console.log("=== Flyweight Demo ==="); const f = new IconFactory(); for (let i = 0; i < 5; i += 1) { const s = f.get("bell", "blue"); console.log(`Notification ${i} uses ${s.glyph}/${s.color}`); } console.log("Cached styles:", f.cached()); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
type IconStyle = { glyph: string; color: string };
class IconFactory {
  private cache = new Map<string, IconStyle>();
  get(glyph: string, color: string): IconStyle {
    const key = `${glyph}:${color}`;
    if (!this.cache.has(key)) this.cache.set(key, { glyph, color });
    return this.cache.get(key)!;
  }
  cached(): number { return this.cache.size; }
}
function main(): void { console.log("=== Flyweight Demo ==="); const f = new IconFactory(); for (let i = 0; i < 5; i += 1) { const s = f.get("bell", "blue"); console.log(`Notification ${i} uses ${s.glyph}/${s.color}`); } console.log("Cached styles:", f.cached()); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
#include <iostream>
#include <map>
#include <memory>
#include <string>
struct IconStyle{ std::string glyph, color; };
struct IconFactory{
    std::map<std::string,std::shared_ptr<IconStyle>> cache;
    std::shared_ptr<IconStyle> get(const std::string& glyph, const std::string& color){
        std::string key = glyph + ":" + color; auto it = cache.find(key); if (it != cache.end()) return it->second;
        auto style = std::make_shared<IconStyle>(IconStyle{glyph, color}); cache[key] = style; return style;
    }
};
int main(){ std::cout<<"=== Flyweight Demo ===\\n"; IconFactory f; for(int i=0;i<5;++i){ auto s=f.get("bell","blue"); std::cout<<"Notification "<<i<<" uses "<<s->glyph<<"/"<<s->color<<"\\n"; } std::cout<<"Cached styles: "<<f.cache.size()<<"\\n=== Done ===\\n"; }
""",
        "cs": """/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
sealed record IconStyle(string Glyph, string Color);
sealed class IconFactory {
    private readonly Dictionary<string, IconStyle> cache = [];
    public IconStyle Get(string glyph, string color){ var key = $"{glyph}:{color}"; if (!cache.TryGetValue(key, out var style)){ style = new IconStyle(glyph, color); cache[key] = style; } return style; }
    public int Cached() => cache.Count;
}
Console.WriteLine("=== Flyweight Demo ===");
var f = new IconFactory();
for (var i = 0; i < 5; i++){ var style = f.Get("bell", "blue"); Console.WriteLine($"Notification {i} uses {style.Glyph}/{style.Color}"); }
Console.WriteLine($"Cached styles: {f.Cached()}");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Flyweight Pattern (structural)
 * Theme: UI widgets and shapes
 * Share immutable icon style data across many widget instances.
 */
package main
import "fmt"
type IconStyle struct{ Glyph, Color string }
type IconFactory struct{ cache map[string]*IconStyle }
func NewIconFactory() *IconFactory { return &IconFactory{cache: map[string]*IconStyle{}} }
func (f *IconFactory) Get(glyph, color string) *IconStyle { key := glyph + ":" + color; if s, ok := f.cache[key]; ok { return s }; s := &IconStyle{Glyph: glyph, Color: color}; f.cache[key] = s; return s }
func main(){ fmt.Println("=== Flyweight Demo ==="); f:=NewIconFactory(); for i:=0; i<5; i++ { s:=f.Get("bell","blue"); fmt.Printf("Notification %d uses %s/%s\\n", i, s.Glyph, s.Color) }; fmt.Printf("Cached styles: %d\\n", len(f.cache)); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Flyweight Pattern (structural)
Theme: UI widgets and shapes
Share immutable icon style data across many widget instances.
\"\"\"
from __future__ import annotations
from dataclasses import dataclass
@dataclass(frozen=True)
class IconStyle: glyph: str; color: str
class IconFactory:
    def __init__(self) -> None: self._cache: dict[str, IconStyle] = {}
    def get(self, glyph: str, color: str) -> IconStyle:
        key = f"{glyph}:{color}"
        if key not in self._cache: self._cache[key] = IconStyle(glyph, color)
        return self._cache[key]
def main() -> None:
    print("=== Flyweight Demo ===")
    f = IconFactory()
    for i in range(5):
        s = f.get("bell", "blue")
        print(f"Notification {i} uses {s.glyph}/{s.color}")
    print(f"Cached styles: {len(f._cache)}")
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Proxy": {
        "java": """/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
interface Image { void draw(); }
class RealImage implements Image { private final String path; RealImage(String path){ this.path=path; System.out.println("Loading " + path); } public void draw(){ System.out.println("Drawing " + path); } }
class ImageProxy implements Image {
    private final String path; private RealImage real;
    ImageProxy(String path){ this.path=path; }
    public void draw(){ if (real == null) real = new RealImage(path); real.draw(); }
}
public class Proxy { public static void main(String[] args){ System.out.println("=== Proxy Demo ==="); Image thumb = new ImageProxy("hero-banner.png"); System.out.println("Image proxy created"); thumb.draw(); thumb.draw(); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
class RealImage { constructor(path) { this.path = path; console.log(`Loading ${path}`); } draw() { console.log(`Drawing ${this.path}`); } }
class ImageProxy { constructor(path) { this.path = path; this.real = null; } draw() { if (!this.real) this.real = new RealImage(this.path); this.real.draw(); } }
function main() { console.log("=== Proxy Demo ==="); const thumb = new ImageProxy("hero-banner.png"); console.log("Image proxy created"); thumb.draw(); thumb.draw(); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
interface Image { draw(): void; }
class RealImage implements Image { constructor(private path: string) { console.log(`Loading ${path}`); } draw(): void { console.log(`Drawing ${this.path}`); } }
class ImageProxy implements Image { private real: RealImage | null = null; constructor(private path: string) {} draw(): void { if (!this.real) this.real = new RealImage(this.path); this.real.draw(); } }
function main(): void { console.log("=== Proxy Demo ==="); const thumb: Image = new ImageProxy("hero-banner.png"); console.log("Image proxy created"); thumb.draw(); thumb.draw(); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
#include <iostream>
#include <memory>
#include <string>
struct Image { virtual ~Image() = default; virtual void draw() = 0; };
struct RealImage : Image { std::string path; explicit RealImage(std::string p):path(std::move(p)){ std::cout<<"Loading "<<path<<"\\n"; } void draw() override { std::cout<<"Drawing "<<path<<"\\n"; } };
struct ImageProxy : Image { std::string path; std::unique_ptr<RealImage> real; explicit ImageProxy(std::string p):path(std::move(p)){} void draw() override { if (!real) real = std::make_unique<RealImage>(path); real->draw(); } };
int main(){ std::cout<<"=== Proxy Demo ===\\n"; ImageProxy thumb("hero-banner.png"); std::cout<<"Image proxy created\\n"; thumb.draw(); thumb.draw(); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
interface IImage { void Draw(); }
sealed class RealImage(string path) : IImage { public void Draw() => Console.WriteLine($"Drawing {path}"); public static RealImage Load(string path){ Console.WriteLine($"Loading {path}"); return new RealImage(path); } }
sealed class ImageProxy(string path) : IImage {
    private RealImage? real;
    public void Draw(){ real ??= RealImage.Load(path); real.Draw(); }
}
Console.WriteLine("=== Proxy Demo ===");
IImage thumb = new ImageProxy("hero-banner.png");
Console.WriteLine("Image proxy created");
thumb.Draw(); thumb.Draw();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
package main
import "fmt"
type Image interface{ Draw() }
type RealImage struct{ path string }
func NewRealImage(path string) *RealImage { fmt.Println("Loading", path); return &RealImage{path: path} }
func (r *RealImage) Draw(){ fmt.Println("Drawing", r.path) }
type ImageProxy struct{ path string; real *RealImage }
func (p *ImageProxy) Draw(){ if p.real == nil { p.real = NewRealImage(p.path) }; p.real.Draw() }
func main(){ fmt.Println("=== Proxy Demo ==="); thumb := &ImageProxy{path: "hero-banner.png"}; fmt.Println("Image proxy created"); thumb.Draw(); thumb.Draw(); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Proxy Pattern (structural)
Theme: UI widgets and shapes
Control access to expensive image loading in widgets.
\"\"\"
from __future__ import annotations
class RealImage:
    def __init__(self, path: str) -> None:
        self.path = path
        print(f"Loading {path}")
    def draw(self) -> None: print(f"Drawing {self.path}")
class ImageProxy:
    def __init__(self, path: str) -> None:
        self.path = path
        self.real: RealImage | None = None
    def draw(self) -> None:
        if self.real is None: self.real = RealImage(self.path)
        self.real.draw()
def main() -> None:
    print("=== Proxy Demo ===")
    thumb = ImageProxy("hero-banner.png")
    print("Image proxy created")
    thumb.draw(); thumb.draw()
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "ChainOfResponsibility": {
        "java": """/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
abstract class Handler { private Handler next; Handler setNext(Handler h){ next=h; return h; } void handle(int priority, String msg){ if (!process(priority, msg) && next != null) next.handle(priority, msg); } abstract boolean process(int priority, String msg); }
class EmailHandler extends Handler { boolean process(int p, String m){ if (p <= 1){ System.out.println("Email: " + m); return true; } return false; } }
class SmsHandler extends Handler { boolean process(int p, String m){ if (p == 2){ System.out.println("SMS: " + m); return true; } return false; } }
class PagerHandler extends Handler { boolean process(int p, String m){ System.out.println("Pager: " + m); return true; } }
public class ChainOfResponsibility { public static void main(String[] args){ System.out.println("=== Chain Demo ==="); Handler root = new EmailHandler(); root.setNext(new SmsHandler()).setNext(new PagerHandler()); root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage"); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
class Handler { setNext(next) { this.next = next; return next; } handle(priority, msg) { if (!this.process(priority, msg) && this.next) this.next.handle(priority, msg); } process() { return false; } }
class EmailHandler extends Handler { process(priority, msg) { if (priority <= 1) { console.log(`Email: ${msg}`); return true; } return false; } }
class SmsHandler extends Handler { process(priority, msg) { if (priority === 2) { console.log(`SMS: ${msg}`); return true; } return false; } }
class PagerHandler extends Handler { process(_, msg) { console.log(`Pager: ${msg}`); return true; } }
function main() { console.log("=== Chain Demo ==="); const root = new EmailHandler(); root.setNext(new SmsHandler()).setNext(new PagerHandler()); root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage"); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
abstract class Handler { private next?: Handler; setNext(next: Handler): Handler { this.next = next; return next; } handle(priority: number, msg: string): void { if (!this.process(priority, msg) && this.next) this.next.handle(priority, msg); } protected abstract process(priority: number, msg: string): boolean; }
class EmailHandler extends Handler { protected process(priority: number, msg: string): boolean { if (priority <= 1) { console.log(`Email: ${msg}`); return true; } return false; } }
class SmsHandler extends Handler { protected process(priority: number, msg: string): boolean { if (priority === 2) { console.log(`SMS: ${msg}`); return true; } return false; } }
class PagerHandler extends Handler { protected process(_: number, msg: string): boolean { console.log(`Pager: ${msg}`); return true; } }
function main(): void { console.log("=== Chain Demo ==="); const root = new EmailHandler(); root.setNext(new SmsHandler()).setNext(new PagerHandler()); root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage"); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
#include <iostream>
#include <memory>
#include <string>
struct Handler {
    std::shared_ptr<Handler> next;
    std::shared_ptr<Handler> setNext(std::shared_ptr<Handler> n){ next=n; return n; }
    void handle(int p, const std::string& m){ if (!process(p,m) && next) next->handle(p,m); }
    virtual bool process(int p, const std::string& m)=0; virtual ~Handler()=default;
};
struct EmailHandler: Handler{ bool process(int p,const std::string& m) override { if (p<=1){ std::cout<<"Email: "<<m<<"\\n"; return true; } return false; } };
struct SmsHandler: Handler{ bool process(int p,const std::string& m) override { if (p==2){ std::cout<<"SMS: "<<m<<"\\n"; return true; } return false; } };
struct PagerHandler: Handler{ bool process(int,const std::string& m) override { std::cout<<"Pager: "<<m<<"\\n"; return true; } };
int main(){ std::cout<<"=== Chain Demo ===\\n"; auto root=std::make_shared<EmailHandler>(); root->setNext(std::make_shared<SmsHandler>())->setNext(std::make_shared<PagerHandler>()); root->handle(1,"Order shipped"); root->handle(2,"Payment delayed"); root->handle(3,"Warehouse outage"); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
abstract class Handler {
    private Handler? next;
    public Handler SetNext(Handler n){ next = n; return n; }
    public void Handle(int priority, string msg){ if (!Process(priority, msg)) next?.Handle(priority, msg); }
    protected abstract bool Process(int priority, string msg);
}
sealed class EmailHandler : Handler { protected override bool Process(int p, string m){ if (p <= 1){ Console.WriteLine($"Email: {m}"); return true; } return false; } }
sealed class SmsHandler : Handler { protected override bool Process(int p, string m){ if (p == 2){ Console.WriteLine($"SMS: {m}"); return true; } return false; } }
sealed class PagerHandler : Handler { protected override bool Process(int p, string m){ Console.WriteLine($"Pager: {m}"); return true; } }
Console.WriteLine("=== Chain Demo ===");
var root = new EmailHandler(); root.SetNext(new SmsHandler()).SetNext(new PagerHandler()); root.Handle(1, "Order shipped"); root.Handle(2, "Payment delayed"); root.Handle(3, "Warehouse outage");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * ChainOfResponsibility Pattern (behavioral)
 * Theme: Notifications and orders
 * Route order alerts across escalating notification handlers.
 */
package main
import "fmt"
type Handler interface{ SetNext(h Handler) Handler; Handle(priority int, msg string) }
type BaseHandler struct{ next Handler }
func (b *BaseHandler) SetNext(h Handler) Handler { b.next = h; return h }
type EmailHandler struct{ BaseHandler }; func (h *EmailHandler) Handle(p int, m string){ if p<=1 { fmt.Println("Email:", m); return }; if h.next != nil { h.next.Handle(p, m) } }
type SmsHandler struct{ BaseHandler }; func (h *SmsHandler) Handle(p int, m string){ if p==2 { fmt.Println("SMS:", m); return }; if h.next != nil { h.next.Handle(p, m) } }
type PagerHandler struct{ BaseHandler }; func (h *PagerHandler) Handle(_ int, m string){ fmt.Println("Pager:", m) }
func main(){ fmt.Println("=== Chain Demo ==="); root:=&EmailHandler{}; root.SetNext(&SmsHandler{}).SetNext(&PagerHandler{}); root.Handle(1,"Order shipped"); root.Handle(2,"Payment delayed"); root.Handle(3,"Warehouse outage"); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
ChainOfResponsibility Pattern (behavioral)
Theme: Notifications and orders
Route order alerts across escalating notification handlers.
\"\"\"
from __future__ import annotations
class Handler:
    def __init__(self) -> None: self.next: Handler | None = None
    def set_next(self, h: Handler) -> Handler: self.next = h; return h
    def handle(self, priority: int, msg: str) -> None:
        if not self.process(priority, msg) and self.next: self.next.handle(priority, msg)
    def process(self, priority: int, msg: str) -> bool: return False
class EmailHandler(Handler):
    def process(self, priority: int, msg: str) -> bool:
        if priority <= 1: print(f"Email: {msg}"); return True
        return False
class SmsHandler(Handler):
    def process(self, priority: int, msg: str) -> bool:
        if priority == 2: print(f"SMS: {msg}"); return True
        return False
class PagerHandler(Handler):
    def process(self, priority: int, msg: str) -> bool: print(f"Pager: {msg}"); return True
def main() -> None:
    print("=== Chain Demo ===")
    root = EmailHandler(); root.set_next(SmsHandler()).set_next(PagerHandler())
    root.handle(1, "Order shipped"); root.handle(2, "Payment delayed"); root.handle(3, "Warehouse outage")
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Command": {
        "java": """/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
interface Command { void execute(); }
class OrderService { void place(String id){ System.out.println("Placed order " + id); } void cancel(String id){ System.out.println("Cancelled order " + id); } }
class PlaceOrder implements Command { private final OrderService s; private final String id; PlaceOrder(OrderService s, String id){ this.s=s; this.id=id; } public void execute(){ s.place(id); } }
class CancelOrder implements Command { private final OrderService s; private final String id; CancelOrder(OrderService s, String id){ this.s=s; this.id=id; } public void execute(){ s.cancel(id); } }
public class Command { public static void main(String[] args){ System.out.println("=== Command Demo ==="); OrderService service = new OrderService(); java.util.List<Command> queue = java.util.List.of(new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")); for (Command cmd: queue) cmd.execute(); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
class OrderService { place(id) { console.log(`Placed order ${id}`); } cancel(id) { console.log(`Cancelled order ${id}`); } }
class PlaceOrder { constructor(service, id) { this.service = service; this.id = id; } execute() { this.service.place(this.id); } }
class CancelOrder { constructor(service, id) { this.service = service; this.id = id; } execute() { this.service.cancel(this.id); } }
function main() { console.log("=== Command Demo ==="); const service = new OrderService(); [new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")].forEach((c) => c.execute()); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
interface CommandAction { execute(): void; }
class OrderService { place(id: string): void { console.log(`Placed order ${id}`); } cancel(id: string): void { console.log(`Cancelled order ${id}`); } }
class PlaceOrder implements CommandAction { constructor(private service: OrderService, private id: string) {} execute(): void { this.service.place(this.id); } }
class CancelOrder implements CommandAction { constructor(private service: OrderService, private id: string) {} execute(): void { this.service.cancel(this.id); } }
function main(): void { console.log("=== Command Demo ==="); const service = new OrderService(); const queue: CommandAction[] = [new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")]; queue.forEach((c) => c.execute()); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct OrderService { void place(const std::string& id){ std::cout<<"Placed order "<<id<<"\\n"; } void cancel(const std::string& id){ std::cout<<"Cancelled order "<<id<<"\\n"; } };
struct CommandAction { virtual ~CommandAction()=default; virtual void execute()=0; };
struct PlaceOrder: CommandAction{ OrderService& s; std::string id; PlaceOrder(OrderService& s, std::string id):s(s),id(std::move(id)){} void execute() override { s.place(id); } };
struct CancelOrder: CommandAction{ OrderService& s; std::string id; CancelOrder(OrderService& s, std::string id):s(s),id(std::move(id)){} void execute() override { s.cancel(id); } };
int main(){ std::cout<<"=== Command Demo ===\\n"; OrderService s; std::vector<std::unique_ptr<CommandAction>> q; q.push_back(std::make_unique<PlaceOrder>(s,"A-100")); q.push_back(std::make_unique<CancelOrder>(s,"A-099")); for (auto& c: q) c->execute(); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
interface ICommandAction { void Execute(); }
sealed class OrderService { public void Place(string id) => Console.WriteLine($"Placed order {id}"); public void Cancel(string id) => Console.WriteLine($"Cancelled order {id}"); }
sealed class PlaceOrder(OrderService service, string id) : ICommandAction { public void Execute() => service.Place(id); }
sealed class CancelOrder(OrderService service, string id) : ICommandAction { public void Execute() => service.Cancel(id); }
Console.WriteLine("=== Command Demo ===");
var service = new OrderService();
ICommandAction[] queue = [new PlaceOrder(service, "A-100"), new CancelOrder(service, "A-099")];
foreach (var command in queue) command.Execute();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Command Pattern (behavioral)
 * Theme: Notifications and orders
 * Encapsulate order operations as queueable commands.
 */
package main
import "fmt"
type CommandAction interface{ Execute() }
type OrderService struct{}
func (OrderService) Place(id string){ fmt.Println("Placed order", id) }
func (OrderService) Cancel(id string){ fmt.Println("Cancelled order", id) }
type PlaceOrder struct{ s OrderService; id string }; func (c PlaceOrder) Execute(){ c.s.Place(c.id) }
type CancelOrder struct{ s OrderService; id string }; func (c CancelOrder) Execute(){ c.s.Cancel(c.id) }
func main(){ fmt.Println("=== Command Demo ==="); s := OrderService{}; queue := []CommandAction{PlaceOrder{s: s, id: "A-100"}, CancelOrder{s: s, id: "A-099"}}; for _, c := range queue { c.Execute() }; fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Command Pattern (behavioral)
Theme: Notifications and orders
Encapsulate order operations as queueable commands.
\"\"\"
from __future__ import annotations
class OrderService:
    def place(self, order_id: str) -> None: print(f"Placed order {order_id}")
    def cancel(self, order_id: str) -> None: print(f"Cancelled order {order_id}")
class PlaceOrder:
    def __init__(self, service: OrderService, order_id: str) -> None: self.service = service; self.order_id = order_id
    def execute(self) -> None: self.service.place(self.order_id)
class CancelOrder:
    def __init__(self, service: OrderService, order_id: str) -> None: self.service = service; self.order_id = order_id
    def execute(self) -> None: self.service.cancel(self.order_id)
def main() -> None:
    print("=== Command Demo ===")
    service = OrderService()
    for command in [PlaceOrder(service, "A-100"), CancelOrder(service, "A-099")]: command.execute()
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Interpreter": {
        "java": """/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
interface Expr { boolean eval(java.util.Set<String> tags); }
class Token implements Expr { private final String token; Token(String t){token=t;} public boolean eval(java.util.Set<String> tags){ return tags.contains(token); } }
class AndExpr implements Expr { private final Expr l,r; AndExpr(Expr l, Expr r){this.l=l; this.r=r;} public boolean eval(java.util.Set<String> tags){ return l.eval(tags) && r.eval(tags); } }
public class Interpreter { public static void main(String[] args){ System.out.println("=== Interpreter Demo ==="); Expr rule = new AndExpr(new Token("paid"), new Token("vip")); java.util.Set<String> orderTags = java.util.Set.of("paid", "vip", "priority"); System.out.println("Rule matched: " + rule.eval(orderTags)); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
class Token { constructor(token) { this.token = token; } eval(tags) { return tags.has(this.token); } }
class AndExpr { constructor(left, right) { this.left = left; this.right = right; } eval(tags) { return this.left.eval(tags) && this.right.eval(tags); } }
function main() { console.log("=== Interpreter Demo ==="); const rule = new AndExpr(new Token("paid"), new Token("vip")); const tags = new Set(["paid", "vip", "priority"]); console.log("Rule matched:", rule.eval(tags)); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
interface Expr { eval(tags: Set<string>): boolean; }
class Token implements Expr { constructor(private token: string) {} eval(tags: Set<string>): boolean { return tags.has(this.token); } }
class AndExpr implements Expr { constructor(private left: Expr, private right: Expr) {} eval(tags: Set<string>): boolean { return this.left.eval(tags) && this.right.eval(tags); } }
function main(): void { console.log("=== Interpreter Demo ==="); const rule: Expr = new AndExpr(new Token("paid"), new Token("vip")); const tags = new Set<string>(["paid", "vip", "priority"]); console.log("Rule matched:", rule.eval(tags)); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
#include <iostream>
#include <memory>
#include <set>
#include <string>
struct Expr{ virtual ~Expr()=default; virtual bool eval(const std::set<std::string>& tags) const =0; };
struct Token: Expr{ std::string token; explicit Token(std::string t):token(std::move(t)){} bool eval(const std::set<std::string>& tags) const override { return tags.count(token) > 0; } };
struct AndExpr: Expr{ std::shared_ptr<Expr> l, r; AndExpr(std::shared_ptr<Expr> l, std::shared_ptr<Expr> r):l(std::move(l)),r(std::move(r)){} bool eval(const std::set<std::string>& tags) const override { return l->eval(tags) && r->eval(tags); } };
int main(){ std::cout<<"=== Interpreter Demo ===\\n"; auto rule = std::make_shared<AndExpr>(std::make_shared<Token>("paid"), std::make_shared<Token>("vip")); std::set<std::string> tags{"paid","vip","priority"}; std::cout<<"Rule matched: "<<std::boolalpha<<rule->eval(tags)<<"\\n=== Done ===\\n"; }
""",
        "cs": """/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
interface IExpr { bool Eval(HashSet<string> tags); }
sealed class TokenExpr(string token) : IExpr { public bool Eval(HashSet<string> tags) => tags.Contains(token); }
sealed class AndExpr(IExpr left, IExpr right) : IExpr { public bool Eval(HashSet<string> tags) => left.Eval(tags) && right.Eval(tags); }
Console.WriteLine("=== Interpreter Demo ===");
IExpr rule = new AndExpr(new TokenExpr("paid"), new TokenExpr("vip"));
var tags = new HashSet<string> { "paid", "vip", "priority" };
Console.WriteLine($"Rule matched: {rule.Eval(tags)}");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Interpreter Pattern (behavioral)
 * Theme: Notifications and orders
 * Interpret simple order-notification rule expressions.
 */
package main
import "fmt"
type Expr interface{ Eval(tags map[string]bool) bool }
type Token struct{ token string }; func (t Token) Eval(tags map[string]bool) bool { return tags[t.token] }
type AndExpr struct{ left, right Expr }; func (a AndExpr) Eval(tags map[string]bool) bool { return a.left.Eval(tags) && a.right.Eval(tags) }
func main(){ fmt.Println("=== Interpreter Demo ==="); rule := AndExpr{left: Token{token: "paid"}, right: Token{token: "vip"}}; tags := map[string]bool{"paid": true, "vip": true, "priority": true}; fmt.Printf("Rule matched: %v\\n", rule.Eval(tags)); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Interpreter Pattern (behavioral)
Theme: Notifications and orders
Interpret simple order-notification rule expressions.
\"\"\"
from __future__ import annotations
class Expr:
    def eval(self, tags: set[str]) -> bool: raise NotImplementedError
class Token(Expr):
    def __init__(self, token: str) -> None: self.token = token
    def eval(self, tags: set[str]) -> bool: return self.token in tags
class AndExpr(Expr):
    def __init__(self, left: Expr, right: Expr) -> None: self.left = left; self.right = right
    def eval(self, tags: set[str]) -> bool: return self.left.eval(tags) and self.right.eval(tags)
def main() -> None:
    print("=== Interpreter Demo ===")
    rule: Expr = AndExpr(Token("paid"), Token("vip"))
    tags = {"paid", "vip", "priority"}
    print(f"Rule matched: {rule.eval(tags)}")
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Iterator": {
        "java": """/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
class OrderBacklog implements Iterable<String> {
    private final java.util.List<String> ids = new java.util.ArrayList<>();
    void add(String id){ ids.add(id); }
    public java.util.Iterator<String> iterator(){ return ids.iterator(); }
}
public class Iterator { public static void main(String[] args){ System.out.println("=== Iterator Demo ==="); OrderBacklog backlog = new OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103"); for (String id: backlog) System.out.println("Dispatch " + id); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
class OrderBacklog {
  constructor() { this.ids = []; }
  add(id) { this.ids.push(id); }
  [Symbol.iterator]() { let i = 0; const data = this.ids; return { next: () => (i < data.length ? { value: data[i++], done: false } : { value: undefined, done: true }) }; }
}
function main() { console.log("=== Iterator Demo ==="); const backlog = new OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103"); for (const id of backlog) console.log(`Dispatch ${id}`); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
class OrderBacklog implements Iterable<string> {
  private ids: string[] = [];
  add(id: string): void { this.ids.push(id); }
  [Symbol.iterator](): Iterator<string> {
    let i = 0;
    const data = this.ids;
    return { next: (): IteratorResult<string> => (i < data.length ? { value: data[i++], done: false } : { value: undefined as never, done: true }) };
  }
}
function main(): void { console.log("=== Iterator Demo ==="); const backlog = new OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103"); for (const id of backlog) console.log(`Dispatch ${id}`); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
#include <iostream>
#include <string>
#include <vector>
struct OrderBacklog{
    std::vector<std::string> ids;
    void add(std::string id){ ids.push_back(std::move(id)); }
    auto begin() const { return ids.begin(); }
    auto end() const { return ids.end(); }
};
int main(){ std::cout<<"=== Iterator Demo ===\\n"; OrderBacklog b; b.add("A-101"); b.add("A-102"); b.add("A-103"); for (const auto& id: b) std::cout<<"Dispatch "<<id<<"\\n"; std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
sealed class OrderBacklog : IEnumerable<string> {
    private readonly List<string> ids = [];
    public void Add(string id) => ids.Add(id);
    public IEnumerator<string> GetEnumerator() => ids.GetEnumerator();
    System.Collections.IEnumerator System.Collections.IEnumerable.GetEnumerator() => GetEnumerator();
}
Console.WriteLine("=== Iterator Demo ===");
var backlog = new OrderBacklog(); backlog.Add("A-101"); backlog.Add("A-102"); backlog.Add("A-103");
foreach (var id in backlog) Console.WriteLine($"Dispatch {id}");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Iterator Pattern (behavioral)
 * Theme: Notifications and orders
 * Provide custom iteration over an order backlog.
 */
package main
import "fmt"
type OrderBacklog struct{ ids []string }
func (b *OrderBacklog) Add(id string){ b.ids = append(b.ids, id) }
func (b OrderBacklog) Each(fn func(string)){ for _, id := range b.ids { fn(id) } }
func main(){ fmt.Println("=== Iterator Demo ==="); b := &OrderBacklog{}; b.Add("A-101"); b.Add("A-102"); b.Add("A-103"); b.Each(func(id string){ fmt.Println("Dispatch", id) }); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Iterator Pattern (behavioral)
Theme: Notifications and orders
Provide custom iteration over an order backlog.
\"\"\"
from __future__ import annotations
class OrderBacklog:
    def __init__(self) -> None: self._ids: list[str] = []
    def add(self, order_id: str) -> None: self._ids.append(order_id)
    def __iter__(self):
        for order_id in self._ids: yield order_id
def main() -> None:
    print("=== Iterator Demo ===")
    backlog = OrderBacklog(); backlog.add("A-101"); backlog.add("A-102"); backlog.add("A-103")
    for order_id in backlog: print(f"Dispatch {order_id}")
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Mediator": {
        "java": """/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
interface Mediator { void notify(String sender, String event); }
class OrderMediator implements Mediator {
    public void notify(String sender, String event){
        if (sender.equals("Payment") && event.equals("confirmed")) System.out.println("Notify Warehouse to pack");
        if (sender.equals("Warehouse") && event.equals("packed")) System.out.println("Notify Customer via Email");
    }
}
class PaymentService { private final Mediator m; PaymentService(Mediator m){this.m=m;} void confirm(){ System.out.println("Payment confirmed"); m.notify("Payment","confirmed"); } }
class WarehouseService { private final Mediator m; WarehouseService(Mediator m){this.m=m;} void packed(){ System.out.println("Warehouse packed order"); m.notify("Warehouse","packed"); } }
public class Mediator { public static void main(String[] args){ System.out.println("=== Mediator Demo ==="); OrderMediator m = new OrderMediator(); new PaymentService(m).confirm(); new WarehouseService(m).packed(); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
class OrderMediator {
  notify(sender, event) { if (sender === "Payment" && event === "confirmed") console.log("Notify Warehouse to pack"); if (sender === "Warehouse" && event === "packed") console.log("Notify Customer via Email"); }
}
class PaymentService { constructor(mediator) { this.mediator = mediator; } confirm() { console.log("Payment confirmed"); this.mediator.notify("Payment", "confirmed"); } }
class WarehouseService { constructor(mediator) { this.mediator = mediator; } packed() { console.log("Warehouse packed order"); this.mediator.notify("Warehouse", "packed"); } }
function main() { console.log("=== Mediator Demo ==="); const m = new OrderMediator(); new PaymentService(m).confirm(); new WarehouseService(m).packed(); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
class OrderMediator {
  notify(sender: string, event: string): void {
    if (sender === "Payment" && event === "confirmed") console.log("Notify Warehouse to pack");
    if (sender === "Warehouse" && event === "packed") console.log("Notify Customer via Email");
  }
}
class PaymentService { constructor(private mediator: OrderMediator) {} confirm(): void { console.log("Payment confirmed"); this.mediator.notify("Payment", "confirmed"); } }
class WarehouseService { constructor(private mediator: OrderMediator) {} packed(): void { console.log("Warehouse packed order"); this.mediator.notify("Warehouse", "packed"); } }
function main(): void { console.log("=== Mediator Demo ==="); const m = new OrderMediator(); new PaymentService(m).confirm(); new WarehouseService(m).packed(); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
#include <iostream>
#include <string>
struct OrderMediator{ void notify(const std::string& sender, const std::string& event) const { if (sender=="Payment" && event=="confirmed") std::cout<<"Notify Warehouse to pack\\n"; if (sender=="Warehouse" && event=="packed") std::cout<<"Notify Customer via Email\\n"; } };
struct PaymentService{ const OrderMediator& m; void confirm() const { std::cout<<"Payment confirmed\\n"; m.notify("Payment","confirmed"); } };
struct WarehouseService{ const OrderMediator& m; void packed() const { std::cout<<"Warehouse packed order\\n"; m.notify("Warehouse","packed"); } };
int main(){ std::cout<<"=== Mediator Demo ===\\n"; OrderMediator m; PaymentService{m}.confirm(); WarehouseService{m}.packed(); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
sealed class OrderMediator {
    public void Notify(string sender, string @event){
        if (sender == "Payment" && @event == "confirmed") Console.WriteLine("Notify Warehouse to pack");
        if (sender == "Warehouse" && @event == "packed") Console.WriteLine("Notify Customer via Email");
    }
}
sealed class PaymentService(OrderMediator m) { public void Confirm(){ Console.WriteLine("Payment confirmed"); m.Notify("Payment", "confirmed"); } }
sealed class WarehouseService(OrderMediator m) { public void Packed(){ Console.WriteLine("Warehouse packed order"); m.Notify("Warehouse", "packed"); } }
Console.WriteLine("=== Mediator Demo ===");
var mediator = new OrderMediator(); new PaymentService(mediator).Confirm(); new WarehouseService(mediator).Packed();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Mediator Pattern (behavioral)
 * Theme: Notifications and orders
 * Coordinate order status updates between services.
 */
package main
import "fmt"
type OrderMediator struct{}
func (OrderMediator) Notify(sender, event string){ if sender=="Payment" && event=="confirmed" { fmt.Println("Notify Warehouse to pack") }; if sender=="Warehouse" && event=="packed" { fmt.Println("Notify Customer via Email") } }
type PaymentService struct{ m OrderMediator }; func (p PaymentService) Confirm(){ fmt.Println("Payment confirmed"); p.m.Notify("Payment","confirmed") }
type WarehouseService struct{ m OrderMediator }; func (w WarehouseService) Packed(){ fmt.Println("Warehouse packed order"); w.m.Notify("Warehouse","packed") }
func main(){ fmt.Println("=== Mediator Demo ==="); m:=OrderMediator{}; PaymentService{m:m}.Confirm(); WarehouseService{m:m}.Packed(); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Mediator Pattern (behavioral)
Theme: Notifications and orders
Coordinate order status updates between services.
\"\"\"
class OrderMediator:
    def notify(self, sender: str, event: str) -> None:
        if sender == "Payment" and event == "confirmed": print("Notify Warehouse to pack")
        if sender == "Warehouse" and event == "packed": print("Notify Customer via Email")
class PaymentService:
    def __init__(self, mediator: OrderMediator) -> None: self.mediator = mediator
    def confirm(self) -> None: print("Payment confirmed"); self.mediator.notify("Payment", "confirmed")
class WarehouseService:
    def __init__(self, mediator: OrderMediator) -> None: self.mediator = mediator
    def packed(self) -> None: print("Warehouse packed order"); self.mediator.notify("Warehouse", "packed")
def main() -> None:
    print("=== Mediator Demo ===")
    mediator = OrderMediator(); PaymentService(mediator).confirm(); WarehouseService(mediator).packed()
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Memento": {
        "java": """/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
class OrderDraft {
    private String note = "";
    static class Snapshot { final String note; Snapshot(String n){ note=n; } }
    Snapshot save(){ return new Snapshot(note); }
    void restore(Snapshot s){ note = s.note; }
    void setNote(String n){ note = n; }
    String note(){ return note; }
}
public class Memento { public static void main(String[] args){ System.out.println("=== Memento Demo ==="); OrderDraft draft = new OrderDraft(); draft.setNote("Packed"); OrderDraft.Snapshot v1 = draft.save(); draft.setNote("Packed + gift wrap"); System.out.println("Current: " + draft.note()); draft.restore(v1); System.out.println("Restored: " + draft.note()); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
class OrderDraft {
  constructor() { this.note = ""; }
  save() { return { note: this.note }; }
  restore(snap) { this.note = snap.note; }
  setNote(note) { this.note = note; }
}
function main() { console.log("=== Memento Demo ==="); const draft = new OrderDraft(); draft.setNote("Packed"); const v1 = draft.save(); draft.setNote("Packed + gift wrap"); console.log("Current:", draft.note); draft.restore(v1); console.log("Restored:", draft.note); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
type Snapshot = { note: string };
class OrderDraft {
  private note = "";
  save(): Snapshot { return { note: this.note }; }
  restore(s: Snapshot): void { this.note = s.note; }
  setNote(note: string): void { this.note = note; }
  getNote(): string { return this.note; }
}
function main(): void { console.log("=== Memento Demo ==="); const draft = new OrderDraft(); draft.setNote("Packed"); const v1 = draft.save(); draft.setNote("Packed + gift wrap"); console.log("Current:", draft.getNote()); draft.restore(v1); console.log("Restored:", draft.getNote()); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
#include <iostream>
#include <string>
struct Snapshot{ std::string note; };
struct OrderDraft{
    std::string note;
    Snapshot save() const { return Snapshot{note}; }
    void restore(const Snapshot& s){ note = s.note; }
};
int main(){ std::cout<<"=== Memento Demo ===\\n"; OrderDraft d; d.note="Packed"; Snapshot v1=d.save(); d.note="Packed + gift wrap"; std::cout<<"Current: "<<d.note<<"\\n"; d.restore(v1); std::cout<<"Restored: "<<d.note<<"\\n=== Done ===\\n"; }
""",
        "cs": """/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
sealed record Snapshot(string Note);
sealed class OrderDraft {
    public string Note { get; private set; } = "";
    public Snapshot Save() => new(Note);
    public void Restore(Snapshot snap) => Note = snap.Note;
    public void SetNote(string note) => Note = note;
}
Console.WriteLine("=== Memento Demo ===");
var draft = new OrderDraft(); draft.SetNote("Packed"); var v1 = draft.Save(); draft.SetNote("Packed + gift wrap");
Console.WriteLine($"Current: {draft.Note}");
draft.Restore(v1);
Console.WriteLine($"Restored: {draft.Note}");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Memento Pattern (behavioral)
 * Theme: Notifications and orders
 * Store and restore order-note history safely.
 */
package main
import "fmt"
type Snapshot struct{ Note string }
type OrderDraft struct{ Note string }
func (d OrderDraft) Save() Snapshot { return Snapshot{Note: d.Note} }
func (d *OrderDraft) Restore(s Snapshot){ d.Note = s.Note }
func main(){ fmt.Println("=== Memento Demo ==="); d:=OrderDraft{Note:"Packed"}; v1:=d.Save(); d.Note="Packed + gift wrap"; fmt.Println("Current:", d.Note); d.Restore(v1); fmt.Println("Restored:", d.Note); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Memento Pattern (behavioral)
Theme: Notifications and orders
Store and restore order-note history safely.
\"\"\"
from dataclasses import dataclass
@dataclass(frozen=True)
class Snapshot:
    note: str
class OrderDraft:
    def __init__(self) -> None: self.note = ""
    def save(self) -> Snapshot: return Snapshot(self.note)
    def restore(self, snap: Snapshot) -> None: self.note = snap.note
def main() -> None:
    print("=== Memento Demo ===")
    draft = OrderDraft(); draft.note = "Packed"; v1 = draft.save(); draft.note = "Packed + gift wrap"
    print("Current:", draft.note); draft.restore(v1); print("Restored:", draft.note)
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Observer": {
        "java": """/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
interface Subscriber { void update(String event); }
class EmailSubscriber implements Subscriber { public void update(String event){ System.out.println("Email => " + event); } }
class SmsSubscriber implements Subscriber { public void update(String event){ System.out.println("SMS => " + event); } }
class OrderEvents {
    private final java.util.List<Subscriber> subs = new java.util.ArrayList<>();
    void subscribe(Subscriber s){ subs.add(s); }
    void publish(String event){ for (Subscriber s: subs) s.update(event); }
}
public class Observer { public static void main(String[] args){ System.out.println("=== Observer Demo ==="); OrderEvents events = new OrderEvents(); events.subscribe(new EmailSubscriber()); events.subscribe(new SmsSubscriber()); events.publish("Order A-200 shipped"); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
class OrderEvents { constructor() { this.subs = []; } subscribe(sub) { this.subs.push(sub); } publish(event) { this.subs.forEach((s) => s.update(event)); } }
class EmailSubscriber { update(event) { console.log(`Email => ${event}`); } }
class SmsSubscriber { update(event) { console.log(`SMS => ${event}`); } }
function main() { console.log("=== Observer Demo ==="); const events = new OrderEvents(); events.subscribe(new EmailSubscriber()); events.subscribe(new SmsSubscriber()); events.publish("Order A-200 shipped"); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
interface Subscriber { update(event: string): void; }
class EmailSubscriber implements Subscriber { update(event: string): void { console.log(`Email => ${event}`); } }
class SmsSubscriber implements Subscriber { update(event: string): void { console.log(`SMS => ${event}`); } }
class OrderEvents {
  private subs: Subscriber[] = [];
  subscribe(sub: Subscriber): void { this.subs.push(sub); }
  publish(event: string): void { this.subs.forEach((s) => s.update(event)); }
}
function main(): void { console.log("=== Observer Demo ==="); const events = new OrderEvents(); events.subscribe(new EmailSubscriber()); events.subscribe(new SmsSubscriber()); events.publish("Order A-200 shipped"); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct Subscriber{ virtual ~Subscriber()=default; virtual void update(const std::string& event)=0; };
struct EmailSubscriber: Subscriber{ void update(const std::string& event) override { std::cout<<"Email => "<<event<<"\\n"; } };
struct SmsSubscriber: Subscriber{ void update(const std::string& event) override { std::cout<<"SMS => "<<event<<"\\n"; } };
struct OrderEvents{ std::vector<std::shared_ptr<Subscriber>> subs; void subscribe(std::shared_ptr<Subscriber> s){ subs.push_back(std::move(s)); } void publish(const std::string& event){ for (auto& s: subs) s->update(event); } };
int main(){ std::cout<<"=== Observer Demo ===\\n"; OrderEvents e; e.subscribe(std::make_shared<EmailSubscriber>()); e.subscribe(std::make_shared<SmsSubscriber>()); e.publish("Order A-200 shipped"); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
interface ISubscriber { void Update(string @event); }
sealed class EmailSubscriber : ISubscriber { public void Update(string @event) => Console.WriteLine($"Email => {@event}"); }
sealed class SmsSubscriber : ISubscriber { public void Update(string @event) => Console.WriteLine($"SMS => {@event}"); }
sealed class OrderEvents {
    private readonly List<ISubscriber> subs = [];
    public void Subscribe(ISubscriber s) => subs.Add(s);
    public void Publish(string @event){ foreach (var s in subs) s.Update(@event); }
}
Console.WriteLine("=== Observer Demo ===");
var events = new OrderEvents(); events.Subscribe(new EmailSubscriber()); events.Subscribe(new SmsSubscriber()); events.Publish("Order A-200 shipped");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Observer Pattern (behavioral)
 * Theme: Notifications and orders
 * Publish order events to multiple notification subscribers.
 */
package main
import "fmt"
type Subscriber interface{ Update(event string) }
type EmailSubscriber struct{}; func (EmailSubscriber) Update(event string){ fmt.Println("Email =>", event) }
type SmsSubscriber struct{}; func (SmsSubscriber) Update(event string){ fmt.Println("SMS =>", event) }
type OrderEvents struct{ subs []Subscriber }
func (e *OrderEvents) Subscribe(s Subscriber){ e.subs = append(e.subs, s) }
func (e OrderEvents) Publish(event string){ for _, s := range e.subs { s.Update(event) } }
func main(){ fmt.Println("=== Observer Demo ==="); events:=&OrderEvents{}; events.Subscribe(EmailSubscriber{}); events.Subscribe(SmsSubscriber{}); events.Publish("Order A-200 shipped"); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Observer Pattern (behavioral)
Theme: Notifications and orders
Publish order events to multiple notification subscribers.
\"\"\"
from __future__ import annotations
class Subscriber:
    def update(self, event: str) -> None: raise NotImplementedError
class EmailSubscriber(Subscriber):
    def update(self, event: str) -> None: print(f"Email => {event}")
class SmsSubscriber(Subscriber):
    def update(self, event: str) -> None: print(f"SMS => {event}")
class OrderEvents:
    def __init__(self) -> None: self._subs: list[Subscriber] = []
    def subscribe(self, sub: Subscriber) -> None: self._subs.append(sub)
    def publish(self, event: str) -> None:
        for sub in self._subs: sub.update(event)
def main() -> None:
    print("=== Observer Demo ===")
    events = OrderEvents(); events.subscribe(EmailSubscriber()); events.subscribe(SmsSubscriber()); events.publish("Order A-200 shipped")
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "State": {
        "java": """/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
interface OrderState { void next(OrderContext c); String name(); }
class Created implements OrderState { public void next(OrderContext c){ c.setState(new Paid()); } public String name(){ return "Created"; } }
class Paid implements OrderState { public void next(OrderContext c){ c.setState(new Shipped()); } public String name(){ return "Paid"; } }
class Shipped implements OrderState { public void next(OrderContext c){ System.out.println("Already final state"); } public String name(){ return "Shipped"; } }
class OrderContext { private OrderState state = new Created(); void advance(){ System.out.println("State: " + state.name()); state.next(this); } void setState(OrderState s){ state = s; } }
public class State { public static void main(String[] args){ System.out.println("=== State Demo ==="); OrderContext o = new OrderContext(); o.advance(); o.advance(); o.advance(); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
class Created { next(c) { c.state = new Paid(); } name() { return "Created"; } }
class Paid { next(c) { c.state = new Shipped(); } name() { return "Paid"; } }
class Shipped { next() { console.log("Already final state"); } name() { return "Shipped"; } }
class OrderContext { constructor() { this.state = new Created(); } advance() { console.log(`State: ${this.state.name()}`); this.state.next(this); } }
function main() { console.log("=== State Demo ==="); const o = new OrderContext(); o.advance(); o.advance(); o.advance(); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
interface OrderState { next(c: OrderContext): void; name(): string; }
class Created implements OrderState { next(c: OrderContext): void { c.state = new Paid(); } name(): string { return "Created"; } }
class Paid implements OrderState { next(c: OrderContext): void { c.state = new Shipped(); } name(): string { return "Paid"; } }
class Shipped implements OrderState { next(_: OrderContext): void { console.log("Already final state"); } name(): string { return "Shipped"; } }
class OrderContext { state: OrderState = new Created(); advance(): void { console.log(`State: ${this.state.name()}`); this.state.next(this); } }
function main(): void { console.log("=== State Demo ==="); const o = new OrderContext(); o.advance(); o.advance(); o.advance(); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
#include <iostream>
#include <memory>
struct OrderContext;
struct OrderState{ virtual ~OrderState()=default; virtual void next(OrderContext& c)=0; virtual const char* name() const=0; };
struct OrderContext{ std::shared_ptr<OrderState> state; OrderContext(); void advance(); };
struct Created: OrderState{ void next(OrderContext& c) override; const char* name() const override { return "Created"; } };
struct Paid: OrderState{ void next(OrderContext& c) override; const char* name() const override { return "Paid"; } };
struct Shipped: OrderState{ void next(OrderContext&) override { std::cout<<"Already final state\\n"; } const char* name() const override { return "Shipped"; } };
OrderContext::OrderContext() : state(std::make_shared<Created>()) {}
void OrderContext::advance(){ std::cout<<"State: "<<state->name()<<"\\n"; state->next(*this); }
void Created::next(OrderContext& c){ c.state = std::make_shared<Paid>(); }
void Paid::next(OrderContext& c){ c.state = std::make_shared<Shipped>(); }
int main(){ std::cout<<"=== State Demo ===\\n"; OrderContext o; o.advance(); o.advance(); o.advance(); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
interface IOrderState { void Next(OrderContext c); string Name(); }
sealed class Created : IOrderState { public void Next(OrderContext c) => c.State = new Paid(); public string Name() => "Created"; }
sealed class Paid : IOrderState { public void Next(OrderContext c) => c.State = new Shipped(); public string Name() => "Paid"; }
sealed class Shipped : IOrderState { public void Next(OrderContext c) => Console.WriteLine("Already final state"); public string Name() => "Shipped"; }
sealed class OrderContext { public IOrderState State { get; set; } = new Created(); public void Advance(){ Console.WriteLine($"State: {State.Name()}"); State.Next(this); } }
Console.WriteLine("=== State Demo ===");
var order = new OrderContext(); order.Advance(); order.Advance(); order.Advance();
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * State Pattern (behavioral)
 * Theme: Notifications and orders
 * Change order behavior based on order lifecycle state.
 */
package main
import "fmt"
type OrderState interface{ Next(c *OrderContext); Name() string }
type Created struct{}; func (Created) Next(c *OrderContext){ c.state = Paid{} }; func (Created) Name() string { return "Created" }
type Paid struct{}; func (Paid) Next(c *OrderContext){ c.state = Shipped{} }; func (Paid) Name() string { return "Paid" }
type Shipped struct{}; func (Shipped) Next(_ *OrderContext){ fmt.Println("Already final state") }; func (Shipped) Name() string { return "Shipped" }
type OrderContext struct{ state OrderState }
func (c *OrderContext) Advance(){ fmt.Println("State:", c.state.Name()); c.state.Next(c) }
func main(){ fmt.Println("=== State Demo ==="); o:=OrderContext{state: Created{}}; o.Advance(); o.Advance(); o.Advance(); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
State Pattern (behavioral)
Theme: Notifications and orders
Change order behavior based on order lifecycle state.
\"\"\"
from __future__ import annotations
class OrderState:
    def next(self, c: "OrderContext") -> None: raise NotImplementedError
    def name(self) -> str: raise NotImplementedError
class Created(OrderState):
    def next(self, c: "OrderContext") -> None: c.state = Paid()
    def name(self) -> str: return "Created"
class Paid(OrderState):
    def next(self, c: "OrderContext") -> None: c.state = Shipped()
    def name(self) -> str: return "Paid"
class Shipped(OrderState):
    def next(self, c: "OrderContext") -> None: print("Already final state")
    def name(self) -> str: return "Shipped"
class OrderContext:
    def __init__(self) -> None: self.state: OrderState = Created()
    def advance(self) -> None: print(f"State: {self.state.name()}"); self.state.next(self)
def main() -> None:
    print("=== State Demo ===")
    order = OrderContext(); order.advance(); order.advance(); order.advance()
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Strategy": {
        "java": """/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
interface DiscountStrategy { double apply(double total); }
class NoDiscount implements DiscountStrategy { public double apply(double total){ return total; } }
class VipDiscount implements DiscountStrategy { public double apply(double total){ return total * 0.9; } }
class OrderCalculator { private DiscountStrategy strategy; OrderCalculator(DiscountStrategy s){ strategy=s; } void set(DiscountStrategy s){ strategy=s; } double checkout(double total){ return strategy.apply(total); } }
public class Strategy { public static void main(String[] args){ System.out.println("=== Strategy Demo ==="); OrderCalculator c = new OrderCalculator(new NoDiscount()); System.out.println("Regular: " + c.checkout(200)); c.set(new VipDiscount()); System.out.println("VIP: " + c.checkout(200)); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
class OrderCalculator { constructor(strategy) { this.strategy = strategy; } set(strategy) { this.strategy = strategy; } checkout(total) { return this.strategy.apply(total); } }
const noDiscount = { apply: (total) => total };
const vipDiscount = { apply: (total) => total * 0.9 };
function main() { console.log("=== Strategy Demo ==="); const c = new OrderCalculator(noDiscount); console.log("Regular:", c.checkout(200)); c.set(vipDiscount); console.log("VIP:", c.checkout(200)); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
interface DiscountStrategy { apply(total: number): number; }
class NoDiscount implements DiscountStrategy { apply(total: number): number { return total; } }
class VipDiscount implements DiscountStrategy { apply(total: number): number { return total * 0.9; } }
class OrderCalculator { constructor(private strategy: DiscountStrategy) {} set(strategy: DiscountStrategy): void { this.strategy = strategy; } checkout(total: number): number { return this.strategy.apply(total); } }
function main(): void { console.log("=== Strategy Demo ==="); const c = new OrderCalculator(new NoDiscount()); console.log("Regular:", c.checkout(200)); c.set(new VipDiscount()); console.log("VIP:", c.checkout(200)); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
#include <iostream>
#include <memory>
struct DiscountStrategy{ virtual ~DiscountStrategy()=default; virtual double apply(double total) const=0; };
struct NoDiscount: DiscountStrategy{ double apply(double total) const override { return total; } };
struct VipDiscount: DiscountStrategy{ double apply(double total) const override { return total*0.9; } };
struct OrderCalculator{ std::shared_ptr<DiscountStrategy> strategy; explicit OrderCalculator(std::shared_ptr<DiscountStrategy> s):strategy(std::move(s)){} void set(std::shared_ptr<DiscountStrategy> s){ strategy=std::move(s); } double checkout(double total) const { return strategy->apply(total); } };
int main(){ std::cout<<"=== Strategy Demo ===\\n"; OrderCalculator c(std::make_shared<NoDiscount>()); std::cout<<"Regular: "<<c.checkout(200)<<"\\n"; c.set(std::make_shared<VipDiscount>()); std::cout<<"VIP: "<<c.checkout(200)<<"\\n=== Done ===\\n"; }
""",
        "cs": """/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
interface IDiscountStrategy { double Apply(double total); }
sealed class NoDiscount : IDiscountStrategy { public double Apply(double total) => total; }
sealed class VipDiscount : IDiscountStrategy { public double Apply(double total) => total * 0.9; }
sealed class OrderCalculator(IDiscountStrategy strategy) {
    private IDiscountStrategy strategy = strategy;
    public void Set(IDiscountStrategy s) => strategy = s;
    public double Checkout(double total) => strategy.Apply(total);
}
Console.WriteLine("=== Strategy Demo ===");
var c = new OrderCalculator(new NoDiscount()); Console.WriteLine($"Regular: {c.Checkout(200)}");
c.Set(new VipDiscount()); Console.WriteLine($"VIP: {c.Checkout(200)}");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Strategy Pattern (behavioral)
 * Theme: Notifications and orders
 * Switch order-discount calculation algorithms at runtime.
 */
package main
import "fmt"
type DiscountStrategy interface{ Apply(total float64) float64 }
type NoDiscount struct{}; func (NoDiscount) Apply(total float64) float64 { return total }
type VipDiscount struct{}; func (VipDiscount) Apply(total float64) float64 { return total * 0.9 }
type OrderCalculator struct{ strategy DiscountStrategy }
func (c *OrderCalculator) Set(s DiscountStrategy){ c.strategy = s }
func (c OrderCalculator) Checkout(total float64) float64 { return c.strategy.Apply(total) }
func main(){ fmt.Println("=== Strategy Demo ==="); c:=OrderCalculator{strategy: NoDiscount{}}; fmt.Printf("Regular: %.2f\\n", c.Checkout(200)); c.Set(VipDiscount{}); fmt.Printf("VIP: %.2f\\n", c.Checkout(200)); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Strategy Pattern (behavioral)
Theme: Notifications and orders
Switch order-discount calculation algorithms at runtime.
\"\"\"
from __future__ import annotations
class DiscountStrategy:
    def apply(self, total: float) -> float: raise NotImplementedError
class NoDiscount(DiscountStrategy):
    def apply(self, total: float) -> float: return total
class VipDiscount(DiscountStrategy):
    def apply(self, total: float) -> float: return total * 0.9
class OrderCalculator:
    def __init__(self, strategy: DiscountStrategy) -> None: self.strategy = strategy
    def set(self, strategy: DiscountStrategy) -> None: self.strategy = strategy
    def checkout(self, total: float) -> float: return self.strategy.apply(total)
def main() -> None:
    print("=== Strategy Demo ===")
    c = OrderCalculator(NoDiscount()); print("Regular:", c.checkout(200))
    c.set(VipDiscount()); print("VIP:", c.checkout(200))
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "TemplateMethod": {
        "java": """/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
abstract class NotificationPipeline {
    public final void send(String user, String text){ prepare(user); deliver(text); audit(user); }
    protected void prepare(String user){ System.out.println("Prepare payload for " + user); }
    protected abstract void deliver(String text);
    protected void audit(String user){ System.out.println("Audit log for " + user); }
}
class EmailPipeline extends NotificationPipeline { protected void deliver(String text){ System.out.println("Email => " + text); } }
class SmsPipeline extends NotificationPipeline { protected void deliver(String text){ System.out.println("SMS => " + text); } }
public class TemplateMethod { public static void main(String[] args){ System.out.println("=== Template Method Demo ==="); new EmailPipeline().send("alice", "Order delivered"); new SmsPipeline().send("bob", "Order delayed"); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
class NotificationPipeline {
  send(user, text) { this.prepare(user); this.deliver(text); this.audit(user); }
  prepare(user) { console.log(`Prepare payload for ${user}`); }
  deliver() { throw new Error("override deliver"); }
  audit(user) { console.log(`Audit log for ${user}`); }
}
class EmailPipeline extends NotificationPipeline { deliver(text) { console.log(`Email => ${text}`); } }
class SmsPipeline extends NotificationPipeline { deliver(text) { console.log(`SMS => ${text}`); } }
function main() { console.log("=== Template Method Demo ==="); new EmailPipeline().send("alice", "Order delivered"); new SmsPipeline().send("bob", "Order delayed"); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
abstract class NotificationPipeline {
  send(user: string, text: string): void { this.prepare(user); this.deliver(text); this.audit(user); }
  protected prepare(user: string): void { console.log(`Prepare payload for ${user}`); }
  protected abstract deliver(text: string): void;
  protected audit(user: string): void { console.log(`Audit log for ${user}`); }
}
class EmailPipeline extends NotificationPipeline { protected deliver(text: string): void { console.log(`Email => ${text}`); } }
class SmsPipeline extends NotificationPipeline { protected deliver(text: string): void { console.log(`SMS => ${text}`); } }
function main(): void { console.log("=== Template Method Demo ==="); new EmailPipeline().send("alice", "Order delivered"); new SmsPipeline().send("bob", "Order delayed"); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
#include <iostream>
#include <string>
struct NotificationPipeline{
    virtual ~NotificationPipeline()=default;
    void send(const std::string& user, const std::string& text){ prepare(user); deliver(text); audit(user); }
    virtual void deliver(const std::string& text)=0;
    void prepare(const std::string& user){ std::cout<<"Prepare payload for "<<user<<"\\n"; }
    void audit(const std::string& user){ std::cout<<"Audit log for "<<user<<"\\n"; }
};
struct EmailPipeline: NotificationPipeline{ void deliver(const std::string& text) override { std::cout<<"Email => "<<text<<"\\n"; } };
struct SmsPipeline: NotificationPipeline{ void deliver(const std::string& text) override { std::cout<<"SMS => "<<text<<"\\n"; } };
int main(){ std::cout<<"=== Template Method Demo ===\\n"; EmailPipeline{}.send("alice","Order delivered"); SmsPipeline{}.send("bob","Order delayed"); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
abstract class NotificationPipeline {
    public void Send(string user, string text){ Prepare(user); Deliver(text); Audit(user); }
    protected virtual void Prepare(string user) => Console.WriteLine($"Prepare payload for {user}");
    protected abstract void Deliver(string text);
    protected virtual void Audit(string user) => Console.WriteLine($"Audit log for {user}");
}
sealed class EmailPipeline : NotificationPipeline { protected override void Deliver(string text) => Console.WriteLine($"Email => {text}"); }
sealed class SmsPipeline : NotificationPipeline { protected override void Deliver(string text) => Console.WriteLine($"SMS => {text}"); }
Console.WriteLine("=== Template Method Demo ===");
new EmailPipeline().Send("alice", "Order delivered");
new SmsPipeline().Send("bob", "Order delayed");
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * TemplateMethod Pattern (behavioral)
 * Theme: Notifications and orders
 * Define fixed notification flow with customizable steps.
 */
package main
import "fmt"
type NotificationPipeline struct{ Deliver func(text string) }
func (p NotificationPipeline) Send(user, text string){ fmt.Println("Prepare payload for", user); p.Deliver(text); fmt.Println("Audit log for", user) }
func main(){ fmt.Println("=== Template Method Demo ==="); NotificationPipeline{Deliver: func(text string){ fmt.Println("Email =>", text) }}.Send("alice","Order delivered"); NotificationPipeline{Deliver: func(text string){ fmt.Println("SMS =>", text) }}.Send("bob","Order delayed"); fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
TemplateMethod Pattern (behavioral)
Theme: Notifications and orders
Define fixed notification flow with customizable steps.
\"\"\"
from __future__ import annotations
class NotificationPipeline:
    def send(self, user: str, text: str) -> None:
        self.prepare(user); self.deliver(text); self.audit(user)
    def prepare(self, user: str) -> None: print(f"Prepare payload for {user}")
    def deliver(self, text: str) -> None: raise NotImplementedError
    def audit(self, user: str) -> None: print(f"Audit log for {user}")
class EmailPipeline(NotificationPipeline):
    def deliver(self, text: str) -> None: print(f"Email => {text}")
class SmsPipeline(NotificationPipeline):
    def deliver(self, text: str) -> None: print(f"SMS => {text}")
def main() -> None:
    print("=== Template Method Demo ===")
    EmailPipeline().send("alice", "Order delivered")
    SmsPipeline().send("bob", "Order delayed")
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
    "Visitor": {
        "java": """/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
interface EventNode { void accept(EventVisitor v); }
class CreatedEvent implements EventNode { public final String id; CreatedEvent(String id){ this.id=id; } public void accept(EventVisitor v){ v.visit(this); } }
class ShippedEvent implements EventNode { public final String id; ShippedEvent(String id){ this.id=id; } public void accept(EventVisitor v){ v.visit(this); } }
interface EventVisitor { void visit(CreatedEvent e); void visit(ShippedEvent e); }
class LogVisitor implements EventVisitor { public void visit(CreatedEvent e){ System.out.println("[log] created " + e.id); } public void visit(ShippedEvent e){ System.out.println("[log] shipped " + e.id); } }
public class Visitor { public static void main(String[] args){ System.out.println("=== Visitor Demo ==="); java.util.List<EventNode> nodes = java.util.List.of(new CreatedEvent("A-300"), new ShippedEvent("A-300")); EventVisitor log = new LogVisitor(); for (EventNode n: nodes) n.accept(log); System.out.println("=== Done ==="); } }
""",
        "js": """/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
class CreatedEvent { constructor(id) { this.id = id; } accept(v) { v.visitCreated(this); } }
class ShippedEvent { constructor(id) { this.id = id; } accept(v) { v.visitShipped(this); } }
class LogVisitor { visitCreated(e) { console.log(`[log] created ${e.id}`); } visitShipped(e) { console.log(`[log] shipped ${e.id}`); } }
function main() { console.log("=== Visitor Demo ==="); const nodes = [new CreatedEvent("A-300"), new ShippedEvent("A-300")]; const log = new LogVisitor(); nodes.forEach((n) => n.accept(log)); console.log("=== Done ==="); }
main();
""",
        "ts": """/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
interface EventNode { accept(v: EventVisitor): void; }
class CreatedEvent implements EventNode { constructor(public id: string) {} accept(v: EventVisitor): void { v.visitCreated(this); } }
class ShippedEvent implements EventNode { constructor(public id: string) {} accept(v: EventVisitor): void { v.visitShipped(this); } }
interface EventVisitor { visitCreated(e: CreatedEvent): void; visitShipped(e: ShippedEvent): void; }
class LogVisitor implements EventVisitor { visitCreated(e: CreatedEvent): void { console.log(`[log] created ${e.id}`); } visitShipped(e: ShippedEvent): void { console.log(`[log] shipped ${e.id}`); } }
function main(): void { console.log("=== Visitor Demo ==="); const nodes: EventNode[] = [new CreatedEvent("A-300"), new ShippedEvent("A-300")]; const log = new LogVisitor(); nodes.forEach((n) => n.accept(log)); console.log("=== Done ==="); }
main();
""",
        "cpp": """/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
#include <iostream>
#include <memory>
#include <string>
#include <vector>
struct CreatedEvent; struct ShippedEvent;
struct EventVisitor{ virtual ~EventVisitor()=default; virtual void visit(const CreatedEvent& e)=0; virtual void visit(const ShippedEvent& e)=0; };
struct EventNode{ virtual ~EventNode()=default; virtual void accept(EventVisitor& v) const=0; };
struct CreatedEvent: EventNode{ std::string id; explicit CreatedEvent(std::string id):id(std::move(id)){} void accept(EventVisitor& v) const override { v.visit(*this); } };
struct ShippedEvent: EventNode{ std::string id; explicit ShippedEvent(std::string id):id(std::move(id)){} void accept(EventVisitor& v) const override { v.visit(*this); } };
struct LogVisitor: EventVisitor{ void visit(const CreatedEvent& e) override { std::cout<<"[log] created "<<e.id<<"\\n"; } void visit(const ShippedEvent& e) override { std::cout<<"[log] shipped "<<e.id<<"\\n"; } };
int main(){ std::cout<<"=== Visitor Demo ===\\n"; std::vector<std::shared_ptr<EventNode>> nodes{std::make_shared<CreatedEvent>("A-300"), std::make_shared<ShippedEvent>("A-300")}; LogVisitor log; for (auto& n: nodes) n->accept(log); std::cout<<"=== Done ===\\n"; }
""",
        "cs": """/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
interface IEventNode { void Accept(IEventVisitor visitor); }
sealed class CreatedEvent(string id) : IEventNode { public string Id { get; } = id; public void Accept(IEventVisitor visitor) => visitor.Visit(this); }
sealed class ShippedEvent(string id) : IEventNode { public string Id { get; } = id; public void Accept(IEventVisitor visitor) => visitor.Visit(this); }
interface IEventVisitor { void Visit(CreatedEvent e); void Visit(ShippedEvent e); }
sealed class LogVisitor : IEventVisitor { public void Visit(CreatedEvent e) => Console.WriteLine($"[log] created {e.Id}"); public void Visit(ShippedEvent e) => Console.WriteLine($"[log] shipped {e.Id}"); }
Console.WriteLine("=== Visitor Demo ===");
IEventNode[] nodes = [new CreatedEvent("A-300"), new ShippedEvent("A-300")];
var log = new LogVisitor();
foreach (var n in nodes) n.Accept(log);
Console.WriteLine("=== Done ===");
""",
        "go": """/*
 * Visitor Pattern (behavioral)
 * Theme: Notifications and orders
 * Apply multiple operations to order event nodes.
 */
package main
import "fmt"
type EventVisitor interface{ VisitCreated(CreatedEvent); VisitShipped(ShippedEvent) }
type EventNode interface{ Accept(v EventVisitor) }
type CreatedEvent struct{ ID string }; func (e CreatedEvent) Accept(v EventVisitor){ v.VisitCreated(e) }
type ShippedEvent struct{ ID string }; func (e ShippedEvent) Accept(v EventVisitor){ v.VisitShipped(e) }
type LogVisitor struct{}; func (LogVisitor) VisitCreated(e CreatedEvent){ fmt.Println("[log] created", e.ID) }; func (LogVisitor) VisitShipped(e ShippedEvent){ fmt.Println("[log] shipped", e.ID) }
func main(){ fmt.Println("=== Visitor Demo ==="); nodes:=[]EventNode{CreatedEvent{ID:"A-300"}, ShippedEvent{ID:"A-300"}}; log:=LogVisitor{}; for _, n := range nodes { n.Accept(log) }; fmt.Println("=== Done ===") }
""",
        "py": """\"\"\"
Visitor Pattern (behavioral)
Theme: Notifications and orders
Apply multiple operations to order event nodes.
\"\"\"
from __future__ import annotations
class EventVisitor:
    def visit_created(self, e: "CreatedEvent") -> None: raise NotImplementedError
    def visit_shipped(self, e: "ShippedEvent") -> None: raise NotImplementedError
class EventNode:
    def accept(self, v: EventVisitor) -> None: raise NotImplementedError
class CreatedEvent(EventNode):
    def __init__(self, event_id: str) -> None: self.event_id = event_id
    def accept(self, v: EventVisitor) -> None: v.visit_created(self)
class ShippedEvent(EventNode):
    def __init__(self, event_id: str) -> None: self.event_id = event_id
    def accept(self, v: EventVisitor) -> None: v.visit_shipped(self)
class LogVisitor(EventVisitor):
    def visit_created(self, e: CreatedEvent) -> None: print(f"[log] created {e.event_id}")
    def visit_shipped(self, e: ShippedEvent) -> None: print(f"[log] shipped {e.event_id}")
def main() -> None:
    print("=== Visitor Demo ===")
    nodes: list[EventNode] = [CreatedEvent("A-300"), ShippedEvent("A-300")]
    log = LogVisitor()
    for node in nodes: node.accept(log)
    print("=== Done ===")
if __name__ == "__main__": main()
""",
    },
}
