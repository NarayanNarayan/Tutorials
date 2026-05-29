/*
 * SecretsVault Pattern (10-security)
 * Theme: Auth, claims, and secrets
 * Centralize secret storage, access control, rotation, and audit.
 */
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
interface IVault { string Get(string key); }
class FileVault : IVault { readonly Dictionary<string,string> Secrets=new(){{"DB_PASSWORD","local-dev-secret"}};
    public string Get(string key){ Console.WriteLine($"[Vault] read {key}"); return Secrets[key]; } }
static void Run(){ var pwd=new FileVault().Get("DB_PASSWORD"); Console.WriteLine($"[App] connect with pwd len={pwd.Length}"); }
Console.WriteLine("=== SecretsVault Demo ===");
Run();
Console.WriteLine("=== Done ===");
