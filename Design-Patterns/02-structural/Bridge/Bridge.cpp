/*
 * Bridge Pattern (structural)
 * Theme: UI widgets and shapes
 * Separate shape abstraction from renderer implementation.
 */
#include <iostream>
#include <memory>
struct Renderer { virtual ~Renderer() = default; virtual void renderCircle(float radius) const = 0; };
struct SvgRenderer : Renderer { void renderCircle(float radius) const override { std::cout << "SVG circle r=" << radius << "\n"; } };
struct CanvasRenderer : Renderer { void renderCircle(float radius) const override { std::cout << "Canvas circle r=" << radius << "\n"; } };
struct Circle { std::shared_ptr<Renderer> renderer; float radius; void draw() const { renderer->renderCircle(radius); } };
int main(){ std::cout<<"=== Bridge Demo ===\n"; Circle{std::make_shared<SvgRenderer>(),10}.draw(); Circle{std::make_shared<CanvasRenderer>(),10}.draw(); std::cout<<"=== Done ===\n"; }
