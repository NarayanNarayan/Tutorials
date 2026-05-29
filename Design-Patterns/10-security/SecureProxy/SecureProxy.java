/*
 * SecureProxy Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Control access to sensitive operations through an authorization-checking proxy.
 */
public class SecureProxy {
static class Document { String read(){ return "secret-content"; } }
    static class SecureProxy { Document doc; String token;
        SecureProxy(Document d,String t){doc=d;token=t;}
        String read(){ if(!token.equals("valid")){ System.out.println("[SecureProxy] denied"); return ""; }
            System.out.println("[SecureProxy] authorized"); return doc.read(); } }
    static void run(){
        System.out.println(new SecureProxy(new Document(),"bad").read());
        System.out.println(new SecureProxy(new Document(),"valid").read());
    }
    public static void main(String[] args) {
        System.out.println("=== SecureProxy Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
