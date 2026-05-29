/*
 * MVP Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View is passive; Presenter handles all UI logic and updates the View.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class PassiveView { public void Show(string m)=>Console.WriteLine($"[View] {m}"); }
class LoginPresenter { readonly PassiveView view; public LoginPresenter(PassiveView v)=>view=v;
    public void Login(string u,string p)=>view.Show(u=="ada"&&p=="secret"?"OK":"Invalid"); }
static void Run(){ new LoginPresenter(new PassiveView()).Login("ada","secret"); }
Console.WriteLine("=== MVP Demo ===");
Run();
Console.WriteLine("=== Done ===");
