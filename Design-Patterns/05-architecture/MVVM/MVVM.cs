/*
 * MVVM Pattern (05-architecture)
 * Theme: System structure and boundaries
 * View binds to ViewModel properties; ViewModel exposes Model state for UI.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class MockView { public void Bind(string p, object v)=>Console.WriteLine($"[View] bind {p}={v}"); }
class LoginViewModel { public string Username=""; public bool IsValid;
    public void SetUsername(string v){ Username=v; IsValid=v.Length>=3; } }
static void Run(){ var vm=new LoginViewModel(); var v=new MockView(); vm.SetUsername("ada"); v.Bind("username",vm.Username); v.Bind("isValid",vm.IsValid); }
Console.WriteLine("=== MVVM Demo ===");
Run();
Console.WriteLine("=== Done ===");
