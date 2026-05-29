/*
 * C# Idiom: Records as DTOs
 * Immutable data transfer objects with value-based equality.
 */

record OrderDto(string Id, string Customer, decimal Total);

var original = new OrderDto("ORD-1", "Ada", 99.50m);
var copy = original with { Total = 120.00m };

Console.WriteLine("=== Records as DTOs Demo ===");
Console.WriteLine($"Original: {original}");
Console.WriteLine($"Copy:     {copy}");
Console.WriteLine($"Equal IDs: {original.Id == copy.Id}");
Console.WriteLine("=== Done ===");
