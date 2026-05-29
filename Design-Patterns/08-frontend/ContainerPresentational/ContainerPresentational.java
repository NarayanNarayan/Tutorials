/*
 * ContainerPresentational Pattern (08-frontend)
 * Theme: UI state and data flow
 * Split components into smart (data/logic) and dumb (render-only) parts.
 */
public class ContainerPresentational {
static class UserList { java.util.List<String> users; UserList(java.util.List<String> u){users=u;}
        void render(){ System.out.println("[Presentational] users="+users); } }
    static class UserListContainer { UserList load(){
        System.out.println("[Container] fetched users");
        return new UserList(java.util.Arrays.asList("Ada","Lin")); } }
    static void run(){ new UserListContainer().load().render(); }
    public static void main(String[] args) {
        System.out.println("=== ContainerPresentational Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
