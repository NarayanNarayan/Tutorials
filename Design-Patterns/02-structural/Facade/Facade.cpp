/*
 * Facade Pattern (structural)
 * Theme: UI widgets and shapes
 * Offer one API to compose and paint a UI scene.
 */
#include <iostream>
struct LayoutEngine{ void arrange() const { std::cout<<"Layout arranged\n"; } };
struct PaintEngine{ void paint() const { std::cout<<"Widgets painted\n"; } };
struct AnimationEngine{ void play() const { std::cout<<"Intro animation played\n"; } };
struct UiFacade{ LayoutEngine l; PaintEngine p; AnimationEngine a; void renderHome() const { l.arrange(); p.paint(); a.play(); } };
int main(){ std::cout<<"=== Facade Demo ===\n"; UiFacade{}.renderHome(); std::cout<<"=== Done ===\n"; }
