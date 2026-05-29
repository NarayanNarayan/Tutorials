/*
 * MVP Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View is passive; Presenter handles all UI logic and updates the View.
 */
public class MVP {
static class PassiveView { void show(String m){ System.out.println("[View] "+m); } }
    static class LoginPresenter { PassiveView view; LoginPresenter(PassiveView v){view=v;}
        void login(String u,String p){ view.show(u.equals("ada")&&p.equals("secret")?"OK":"Invalid"); } }
    static void run(){ new LoginPresenter(new PassiveView()).login("ada","secret"); }
    public static void main(String[] args) {
        System.out.println("=== MVP Demo ===");
        run();
        System.out.println("=== Done ===");
    }
}
