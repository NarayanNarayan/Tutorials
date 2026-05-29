/**
 * C++ Idiom: PIMPL (Pointer to Implementation)
 * Hide implementation details behind a pointer for ABI stability and faster compiles.
 */

#include <iostream>
#include <memory>
#include <string>

class Widget {
public:
    Widget();
    ~Widget();
    Widget(Widget&&) noexcept;
    Widget& operator=(Widget&&) noexcept;

    void draw() const;
    void setLabel(std::string label);

private:
    struct Impl;
    std::unique_ptr<Impl> impl_;
};

struct Widget::Impl {
    std::string label = "default";
    void draw() const { std::cout << "Drawing widget: " << label << '\n'; }
};

Widget::Widget() : impl_(std::make_unique<Impl>()) {}
Widget::~Widget() = default;
Widget::Widget(Widget&&) noexcept = default;
Widget& Widget::operator=(Widget&&) noexcept = default;

void Widget::draw() const { impl_->draw(); }
void Widget::setLabel(std::string label) { impl_->label = std::move(label); }

int main() {
    std::cout << "=== PIMPL Demo ===\n";
    Widget w;
    w.setLabel("Dashboard");
    w.draw();
    std::cout << "=== Done ===\n";
    return 0;
}
