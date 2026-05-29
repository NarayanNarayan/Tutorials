/*
 * SecretsVault Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Centralize secret storage, access control, rotation, and audit.
 */
public class SecretsVault {
interface Vault { String get(String key); }
    static class FileVault implements Vault {
        java.util.Map<String,String> secrets=new java.util.HashMap<>();
        FileVault(){ secrets.put("DB_PASSWORD","local-dev-secret"); }
        public String get(String key){ System.out.println("[Vault] read "+key); return secrets.get(key); }
    }
    static void run(){ Vault v=new FileVault(); System.out.println("[App] connect with pwd len="+v.get("DB_PASSWORD").length()); }
    public static void main(String[] args) {
        System.out.println("=== SecretsVault Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
