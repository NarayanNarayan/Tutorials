/*
 * AntiCorruptionLayer Pattern (07-integration)
 * Theme: Legacy and distributed integration
 * Translate between legacy/external models and your domain model.
 */
public class AntiCorruptionLayer {
static class LegacyOrderDTO { String cust_nm="ADA"; int amt_cents=5000; }
    static class Order { String customer; double total; Order(String c,double t){customer=c;total=t;} }
    static class OrderAcl { static Order toDomain(LegacyOrderDTO dto){
        Order o=new Order(dto.cust_nm, dto.amt_cents/100.0);
        System.out.println("[ACL] translated -> "+o.customer); return o; } }
    static void run(){ OrderAcl.toDomain(new LegacyOrderDTO()); }
    public static void main(String[] args) {
        System.out.println("=== AntiCorruptionLayer Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
