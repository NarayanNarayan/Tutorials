/*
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
int main(){ std::cout<<"=== Decorator Demo ===\n"; std::shared_ptr<Widget> card = std::make_shared<ShadowDecorator>(std::make_shared<BorderDecorator>(std::make_shared<TextView>())); std::cout<<card->draw()<<"\n=== Done ===\n"; }
