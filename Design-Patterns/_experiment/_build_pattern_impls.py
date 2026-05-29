#!/usr/bin/env python3
"""Build pattern_impls.py with IMPLEMENTATIONS dict for all 23 GoF patterns."""

from __future__ import annotations

import json
import re
from pathlib import Path

OUT = Path(__file__).resolve().parent / "pattern_impls.py"


def hdr(pattern: str, category: str, intent: str, lang: str) -> str:
    theme = {
        "creational": "AppConfig / Document creation",
        "structural": "UI widgets and shapes",
        "behavioral": "Notifications and orders",
    }[category]
    if lang == "java":
        return f"""/*
 * {pattern} Pattern ({category})
 * Theme: {theme}
 * {intent}
 */"""
    if lang in ("cpp", "cs"):
        return f"""/*
 * {pattern} Pattern ({category})
 * Theme: {theme}
 * {intent}
 */"""
    if lang == "go":
        return f"""/*
 * {pattern} Pattern ({category})
 * Theme: {theme}
 * {intent}
 */"""
    if lang == "js":
        return f"""/*
 * {pattern} Pattern ({category})
 * Theme: {theme}
 * {intent}
 */"""
    if lang == "ts":
        return f"""/*
 * {pattern} Pattern ({category})
 * Theme: {theme}
 * {intent}
 */"""
    return f'''"""
{pattern} Pattern ({category})
Theme: {theme}
{intent}
"""'''


def singleton() -> dict[str, str]:
    intent = "Ensure a single AppConfig instance with global access."
    p, c = "Singleton", "creational"
    return {
        "java": hdr(p, c, intent, "java") + """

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
        "js": hdr(p, c, intent, "js") + """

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
        "ts": hdr(p, c, intent, "ts") + """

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
        "cpp": hdr(p, c, intent, "cpp") + """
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
        "cs": hdr(p, c, intent, "cs") + """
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
        "go": hdr(p, c, intent, "go") + """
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
        "py": hdr(p, c, intent, "py") + """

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
    }


def factory_method() -> dict[str, str]:
    intent = "Subclasses decide which Document product to create."
    p, c = "FactoryMethod", "creational"
    return {
        "java": hdr(p, c, intent, "java") + """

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
        "js": hdr(p, c, intent, "js") + """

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
        "ts": hdr(p, c, intent, "ts") + """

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
        "cpp": hdr(p, c, intent, "cpp") + """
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
        "cs": hdr(p, c, intent, "cs") + """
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
        "go": hdr(p, c, intent, "go") + """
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
        "py": hdr(p, c, intent, "py") + """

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
    }


def abstract_factory() -> dict[str, str]:
    intent = "Create families of related UI widgets for a Document editor theme."
    p, c = "AbstractFactory", "creational"
    return {
        "java": hdr(p, c, intent, "java") + """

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
        "js": hdr(p, c, intent, "js") + """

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
        "ts": hdr(p, c, intent, "ts") + """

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
        "cpp": hdr(p, c, intent, "cpp") + """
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
        "cs": hdr(p, c, intent, "cs") + """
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
        "go": hdr(p, c, intent, "go") + """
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
        "py": hdr(p, c, intent, "py") + """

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
    }


def builder() -> dict[str, str]:
    intent = "Step-by-step construction of a complex Document."
    p, c = "Builder", "creational"
    return {
        "java": hdr(p, c, intent, "java") + """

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
        "js": hdr(p, c, intent, "js") + """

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
        "ts": hdr(p, c, intent, "ts") + """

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
        "cpp": hdr(p, c, intent, "cpp") + """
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
        "cs": hdr(p, c, intent, "cs") + """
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
        "go": hdr(p, c, intent, "go") + """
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
        "py": hdr(p, c, intent, "py") + """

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
    }


def prototype() -> dict[str, str]:
    intent = "Clone Document templates instead of rebuilding from scratch."
    p, c = "Prototype", "creational"
    return {
        "java": hdr(p, c, intent, "java") + """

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
        "js": hdr(p, c, intent, "js") + """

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
        "ts": hdr(p, c, intent, "ts") + """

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
        "cpp": hdr(p, c, intent, "cpp") + """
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
        "cs": hdr(p, c, intent, "cs") + """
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
        "go": hdr(p, c, intent, "go") + """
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
        "py": hdr(p, c, intent, "py") + """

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
    }


ALL_BUILDERS = [singleton, factory_method, abstract_factory, builder, prototype]

CREATIONAL_PATTERNS = {
    "Singleton",
    "FactoryMethod",
    "AbstractFactory",
    "Builder",
    "Prototype",
}


def _replace_once(text: str, old: str, new: str) -> str:
    return text.replace(old, new, 1) if old in text else text


def _inject_sections(lang: str, code: str) -> str:
    code = re.sub(r'=== [^"\n]* Demo ===', "=== Section 1: Baseline Flow ===", code, count=1)
    if lang == "java":
        return _replace_once(
            code,
            "=== Done ===",
            """=== Section 2: Registry Snapshot ===");
        for (String line : DomainCatalog.entries()) { System.out.println(line); }
        System.out.println("=== Section 3: Scenario Matrix ===");
        for (String line : FlowScenarios.steps()) { System.out.println(line); }
        System.out.println("=== Done ===""",
        )
    if lang == "js":
        return _replace_once(
            code,
            "=== Done ===",
            """=== Section 2: Registry Snapshot ===");
  DomainCatalog.entries().forEach((line) => console.log(line));
  console.log("=== Section 3: Scenario Matrix ===");
  FlowScenarios.steps().forEach((line) => console.log(line));
  console.log("=== Done ===""",
        )
    if lang == "ts":
        return _replace_once(
            code,
            "=== Done ===",
            """=== Section 2: Registry Snapshot ===");
  DomainCatalog.entries().forEach((line: string) => console.log(line));
  console.log("=== Section 3: Scenario Matrix ===");
  FlowScenarios.steps().forEach((line: string) => console.log(line));
  console.log("=== Done ===""",
        )
    if lang == "cpp":
        return _replace_once(
            code,
            "=== Done ===",
            """=== Section 2: Registry Snapshot ===\\n";
    demo::printCatalog();
    std::cout << "=== Section 3: Scenario Matrix ===\\n";
    demo::printFlowSteps();
    std::cout << "=== Done ===""",
        )
    if lang == "cs":
        return _replace_once(
            code,
            "=== Done ===",
            """=== Section 2: Registry Snapshot ===");
foreach (var line in DomainCatalog.Entries()) Console.WriteLine(line);
Console.WriteLine("=== Section 3: Scenario Matrix ===");
foreach (var line in FlowScenarios.Steps()) Console.WriteLine(line);
Console.WriteLine("=== Done ===""",
        )
    if lang == "go":
        return _replace_once(
            code,
            "=== Done ===",
            """=== Section 2: Registry Snapshot ===")
    for _, line := range DomainCatalogEntries() { fmt.Println(line) }
    fmt.Println("=== Section 3: Scenario Matrix ===")
    for _, line := range FlowScenarioSteps() { fmt.Println(line) }
    fmt.Println("=== Done ===""",
        )
    return _replace_once(
        code,
        "=== Done ===",
        """=== Section 2: Registry Snapshot ===")
    for line in DomainCatalog.entries():
        print(line)
    print("=== Section 3: Scenario Matrix ===")
    for line in FlowScenarios.steps():
        print(line)
    print("=== Done ===""",
    )


def _registry_rows(pattern: str, category: str, count: int) -> list[str]:
    rows: list[str] = []
    if category == "creational":
        formats = ("HTML", "PDF", "Markdown", "JSON")
        authors = ("Ops Team", "Finance", "Design", "Platform")
        for i in range(count):
            fmt = formats[i % len(formats)]
            author = authors[i % len(authors)]
            rows.append(
                f"[Document] {pattern} template-{i:02d} format={fmt} "
                f"author={author} sections={i % 8 + 3}"
            )
    elif category == "structural":
        widgets = ("Button", "Panel", "Label", "Canvas", "TextField")
        for i in range(count):
            widget = widgets[i % len(widgets)]
            rows.append(
                f"[Widget] {pattern} {widget}-{i:02d} "
                f"width={120 + i} height={32 + i % 12} visible={i % 2 == 0}"
            )
    else:
        statuses = ("pending", "paid", "shipped", "delivered", "cancelled")
        channels = ("email", "sms", "push", "webhook")
        for i in range(count):
            status = statuses[i % len(statuses)]
            channel = channels[i % len(channels)]
            total = (i + 1) * 12.5
            rows.append(
                f"[Order] {pattern} ORD-{1000 + i} total=${total:.2f} "
                f"status={status} notify={channel}"
            )
    return rows


def _scenario_rows(pattern: str, category: str) -> list[str]:
    if category == "creational":
        return [
            f"[DocumentFlow] {pattern} export HTML draft",
            f"[DocumentFlow] {pattern} export PDF final",
            f"[DocumentFlow] {pattern} clone template registry",
            f"[DocumentFlow] {pattern} validate metadata",
            f"[DocumentFlow] {pattern} publish shared config",
            f"[DocumentFlow] {pattern} archive stale templates",
        ]
    if category == "structural":
        return [
            f"[WidgetTree] {pattern} render dashboard root",
            f"[WidgetTree] {pattern} measure layout bounds",
            f"[WidgetTree] {pattern} attach border decorator",
            f"[WidgetTree] {pattern} lazy-load preview proxy",
            f"[WidgetTree] {pattern} flatten composite panel",
            f"[WidgetTree] {pattern} repaint shape bridge",
        ]
    return [
        f"[OrderFlow] {pattern} intake pending order",
        f"[OrderFlow] {pattern} apply payment strategy",
        f"[OrderFlow] {pattern} notify observers",
        f"[OrderFlow] {pattern} transition state machine",
        f"[OrderFlow] {pattern} enqueue command batch",
        f"[OrderFlow] {pattern} snapshot memento undo",
    ]


def _helper_block(lang: str, pattern: str, category: str, row_count: int) -> str:
    registry_rows = _registry_rows(pattern, category, row_count)
    scenario_rows = _scenario_rows(pattern, category)
    if lang == "java":
        regs = ",\n            ".join(f'"{r}"' for r in registry_rows)
        scns = ",\n            ".join(f'"{r}"' for r in scenario_rows)
        return f"""
final class DomainCatalog {{
    static java.util.List<String> entries() {{
        return java.util.List.of(
            {regs}
        );
    }}
}}

final class FlowScenarios {{
    static java.util.List<String> steps() {{
        return java.util.List.of(
            {scns}
        );
    }}
}}
"""
    if lang == "js":
        regs = ",\n      ".join(f'"{r}"' for r in registry_rows)
        scns = ",\n      ".join(f'"{r}"' for r in scenario_rows)
        return f"""
class DomainCatalog {{
  static entries() {{
    return [
      {regs}
    ];
  }}
}}

class FlowScenarios {{
  static steps() {{
    return [
      {scns}
    ];
  }}
}}
"""
    if lang == "ts":
        regs = ",\n      ".join(f'"{r}"' for r in registry_rows)
        scns = ",\n      ".join(f'"{r}"' for r in scenario_rows)
        return f"""
class DomainCatalog {{
  static entries(): string[] {{
    return [
      {regs}
    ];
  }}
}}

class FlowScenarios {{
  static steps(): string[] {{
    return [
      {scns}
    ];
  }}
}}
"""
    if lang == "cpp":
        regs = ",\n        ".join(f'"{r}"' for r in registry_rows)
        scns = ",\n        ".join(f'"{r}"' for r in scenario_rows)
        return f"""
namespace demo {{
void printCatalog() {{
    const char* rows[] = {{
        {regs}
    }};
    for (const char* row : rows) {{ std::cout << row << "\\n"; }}
}}

void printFlowSteps() {{
    const char* rows[] = {{
        {scns}
    }};
    for (const char* row : rows) {{ std::cout << row << "\\n"; }}
}}
}}  // namespace demo
"""
    if lang == "cs":
        regs = ",\n            ".join(f'"{r}"' for r in registry_rows)
        scns = ",\n            ".join(f'"{r}"' for r in scenario_rows)
        return f"""
static class DomainCatalog
{{
    public static string[] Entries() =>
    [
            {regs}
    ];
}}

static class FlowScenarios
{{
    public static string[] Steps() =>
    [
            {scns}
    ];
}}
"""
    if lang == "go":
        regs = ",\n        ".join(f'"{r}"' for r in registry_rows)
        scns = ",\n        ".join(f'"{r}"' for r in scenario_rows)
        return f"""
func DomainCatalogEntries() []string {{
    return []string{{
        {regs}
    }}
}}

func FlowScenarioSteps() []string {{
    return []string{{
        {scns}
    }}
}}
"""
    regs = ",\n            ".join(f'"{r}"' for r in registry_rows)
    scns = ",\n            ".join(f'"{r}"' for r in scenario_rows)
    return f"""
class DomainCatalog:
    @staticmethod
    def entries() -> list[str]:
        return [
            {regs}
        ]


class FlowScenarios:
    @staticmethod
    def steps() -> list[str]:
        return [
            {scns}
        ]
"""


def _insert_helper_block(lang: str, pattern: str, code: str, helper: str) -> str:
    if lang == "java":
        marker = f"public class {pattern}"
    elif lang in {"js", "ts"}:
        marker = "function main("
    elif lang == "cpp":
        marker = "int main("
    elif lang == "cs":
        marker = 'Console.WriteLine("=== Section 1: Baseline Flow ===")'
    elif lang == "go":
        marker = "func main("
    else:
        marker = "def main("
    if marker in code:
        return code.replace(marker, f"{helper}\n{marker}", 1)
    return f"{code}\n{helper}"


def _augment_implementation(pattern: str, category: str, lang: str, code: str) -> str:
    if "Section 2: Registry Snapshot" in code:
        return code
    with_sections = _inject_sections(lang, code)
    row_count = 38
    while True:
        helper = _helper_block(lang, pattern, category, row_count)
        candidate = _insert_helper_block(lang, pattern, with_sections, helper)
        lines = len(candidate.splitlines())
        if lines < 80 and row_count < 70:
            row_count += 2
            continue
        if lines > 150 and row_count > 8:
            row_count -= 2
            continue
        return candidate


def _ensure_line_targets(
    implementations: dict[str, dict[str, str]],
    rest_categories: dict[str, str],
) -> dict[str, dict[str, str]]:
    # Return focused pattern demos without catalog padding.
    return implementations


def build_all_implementations() -> dict[str, dict[str, str]]:
    from _patterns_rest import REST_BUILDERS, REST_PATTERN_CATEGORIES

    creational = {
        "Singleton": singleton,
        "FactoryMethod": factory_method,
        "AbstractFactory": abstract_factory,
        "Builder": builder,
        "Prototype": prototype,
    }
    all_builders = {**creational, **REST_BUILDERS}
    expected = [
        "Singleton", "FactoryMethod", "AbstractFactory", "Builder", "Prototype",
        "Adapter", "Bridge", "Composite", "Decorator", "Facade", "Flyweight", "Proxy",
        "ChainOfResponsibility", "Command", "Interpreter", "Iterator", "Mediator",
        "Memento", "Observer", "State", "Strategy", "TemplateMethod", "Visitor",
    ]
    missing = [name for name in expected if name not in all_builders]
    if missing:
        raise RuntimeError(f"Missing pattern builders: {missing}")
    implementations = {name: all_builders[name]() for name in expected}
    return _ensure_line_targets(implementations, REST_PATTERN_CATEGORIES)


def write_pattern_impls(path: Path | None = None) -> Path:
    path = path or Path(__file__).resolve().parent / "pattern_impls.py"
    implementations = build_all_implementations()
    lines = [
        '"""GoF design pattern implementations for all tutorial languages."""',
        "",
        "from __future__ import annotations",
        "",
        "IMPLEMENTATIONS: dict[str, dict[str, str]] = {",
    ]
    for name, langs in implementations.items():
        lines.append(f'    "{name}": {{')
        for lang in ("java", "js", "ts", "cpp", "cs", "go", "py"):
            code = langs[lang]
            escaped = code.replace("\\", "\\\\").replace('"""', '\\"\\"\\"')
            lines.append(f'        "{lang}": """{escaped}""",')
        lines.append("    },")
    lines.append("}")
    lines.append("")
    path.write_text("\n".join(lines), encoding="utf-8")
    return path


if __name__ == "__main__":
    out = write_pattern_impls()
    count = len(build_all_implementations())
    print(f"Wrote {out} with {count} patterns x 7 languages")
