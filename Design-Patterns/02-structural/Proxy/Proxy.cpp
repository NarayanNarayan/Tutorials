/*
 * Proxy Pattern (structural)
 * Theme: UI widgets and shapes
 * Control access to expensive image loading in widgets.
 */
#include <iostream>
#include <memory>
#include <string>
struct Image { virtual ~Image() = default; virtual void draw() = 0; };
struct RealImage : Image { std::string path; explicit RealImage(std::string p):path(std::move(p)){ std::cout<<"Loading "<<path<<"\n"; } void draw() override { std::cout<<"Drawing "<<path<<"\n"; } };
struct ImageProxy : Image { std::string path; std::unique_ptr<RealImage> real; explicit ImageProxy(std::string p):path(std::move(p)){} void draw() override { if (!real) real = std::make_unique<RealImage>(path); real->draw(); } };
int main(){ std::cout<<"=== Proxy Demo ===\n"; ImageProxy thumb("hero-banner.png"); std::cout<<"Image proxy created\n"; thumb.draw(); thumb.draw(); std::cout<<"=== Done ===\n"; }
