/*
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
