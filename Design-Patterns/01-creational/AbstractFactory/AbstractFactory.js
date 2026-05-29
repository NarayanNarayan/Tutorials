/*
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
