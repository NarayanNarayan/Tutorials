/*
 * FluxRedux Pattern (08-frontend)
 * Theme: UI state and data flow
 * Unidirectional data flow: actions → reducer → new state → view.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Store { public int Count; public void Dispatch(string a){ if(a=="INC") Count++; Console.WriteLine($"[Store] {a} -> count={Count}"); } }
static void Run(){ var s=new Store(); s.Dispatch("INC"); s.Dispatch("INC"); }
Console.WriteLine("=== FluxRedux Demo ===");
Run();
Console.WriteLine("=== Done ===");
