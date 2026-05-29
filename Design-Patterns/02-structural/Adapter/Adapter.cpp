/*
 * Adapter Pattern (structural)
 * Theme: UI widgets and shapes
 * Convert a legacy shape API into a widget renderer interface.
 */
#include <iostream>
struct Widget { virtual ~Widget() = default; virtual void draw() const = 0; };
struct LegacyCircle { void drawCircle(int x, int y, int r) const { std::cout << "LegacyCircle("<<x<<","<<y<<","<<r<<")\n"; } };
struct CircleAdapter : Widget {
    LegacyCircle legacy; int x, y, r;
    CircleAdapter(LegacyCircle l, int x0, int y0, int r0) : legacy(l), x(x0), y(y0), r(r0) {}
    void draw() const override { legacy.drawCircle(x, y, r); }
};
int main() {
    std::cout << "=== Adapter Demo ===\n";
    CircleAdapter cardAvatar(LegacyCircle{}, 20, 12, 8);
    cardAvatar.draw();
    std::cout << "=== Done ===\n";
}
