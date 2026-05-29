/*
 * ClaimsBasedIdentity Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Represent identity and permissions as a set of claims rather than roles only.
 */
public class ClaimsBasedIdentity {
static class ClaimsIdentity {
        java.util.Map<String,String> claims;
        ClaimsIdentity(java.util.Map<String,String> c){claims=c;}
        boolean hasRole(String r){ return r.equals(claims.get("role")); }
    }
    static void run(){
        java.util.Map<String,String> c=new java.util.HashMap<>();
        c.put("sub","user-1"); c.put("role","admin");
        ClaimsIdentity id=new ClaimsIdentity(c);
        System.out.println("[Claims] sub="+c.get("sub")+" admin="+id.hasRole("admin"));
    }
    public static void main(String[] args) {
        System.out.println("=== ClaimsBasedIdentity Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
