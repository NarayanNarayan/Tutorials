/*
 * MVVM Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View binds to ViewModel properties; ViewModel exposes Model state for UI.
 */
public class MVVM {
static class MockView { void bind(String p,Object v){ System.out.println("[View] bind "+p+"="+v); } }
    static class LoginViewModel { String username=""; boolean isValid;
        void setUsername(String v){ username=v; isValid=v.length()>=3; } }
    static void run(){
        LoginViewModel vm=new LoginViewModel(); MockView view=new MockView();
        vm.setUsername("ada"); view.bind("username",vm.username); view.bind("isValid",vm.isValid);
    }
    public static void main(String[] args) {
        System.out.println("=== MVVM Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
