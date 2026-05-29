/*
 * C# Idiom: Async/Await (TAP)
 * Task-based asynchronous pattern.
 */

async Task<User> FetchUserAsync(string id)
{
    await Task.Delay(50);
    if (id == "404") throw new InvalidOperationException("User not found");
    return new User(id, "Ada Lovelace");
}

record User(string Id, string Name);

Console.WriteLine("=== Async/Await TAP Demo ===");
try
{
    var user = await FetchUserAsync("1");
    Console.WriteLine($"Loaded: {user}");
    await FetchUserAsync("404");
}
catch (Exception ex)
{
    Console.WriteLine($"Error: {ex.Message}");
}
Console.WriteLine("=== Done ===");
