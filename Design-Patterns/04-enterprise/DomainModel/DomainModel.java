/*
 * DomainModel Pattern (04-enterprise)
 * Theme: Orders, users, and persistence
 * Use rich domain objects combining data and behavior reflecting business rules.
 */
public class DomainModel {
static class Line { double price; int qty; Line(double p,int q){price=p;qty=q;} }
    static class Order { int id; java.util.List<Line> lines;
        Order(int id,java.util.List<Line> ls){this.id=id;lines=ls;}
        double calculateTotal(){ double sub=0; for(Line l:lines) sub+=l.price*l.qty; double tax=sub*0.08; double total=sub+tax;
            System.out.printf("[DomainModel] order %d total=%.2f%n",id,total); return total; } }
    static void run(){ new Order(7,java.util.Arrays.asList(new Line(10,2),new Line(5,1))).calculateTotal(); }
    public static void main(String[] args) {
        System.out.println("=== DomainModel Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
