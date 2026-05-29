/*
 * SecureProxy Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Control access to sensitive operations through an authorization-checking proxy.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
class Document { public string Read()=>"secret-content"; }
class SecureProxy { readonly Document doc; readonly string token;
    public SecureProxy(Document d,string t){doc=d;token=t;}
    public string Read(){ if(token!="valid"){ Console.WriteLine("[SecureProxy] denied"); return ""; }
        Console.WriteLine("[SecureProxy] authorized"); return doc.Read(); } }
static void Run(){
    var d=new Document();
    Console.WriteLine(new SecureProxy(d,"bad").Read());
    Console.WriteLine(new SecureProxy(d,"valid").Read());
}
Console.WriteLine("=== SecureProxy Demo ===");
Run();
Console.WriteLine("=== Done ===");
