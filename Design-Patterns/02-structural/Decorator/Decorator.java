/*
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
