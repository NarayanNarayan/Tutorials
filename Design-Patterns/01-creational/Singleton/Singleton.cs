/*
 * Singleton Pattern (creational)
 * Theme: AppConfig / Document creation
 * Ensure a single AppConfig instance with global access.
 */
sealed class AppConfig
{
    private static readonly Lazy<AppConfig> InstanceField = new(() => new AppConfig());
    public static AppConfig Instance => InstanceField.Value;

    public string Environment { get; } = "production";
    private readonly Dictionary<string, string> settings = new()
    {
        ["theme"] = "light",
        ["locale"] = "en-US",
    };

    private AppConfig()
    {
        Console.WriteLine("[Singleton] AppConfig constructed");
    }

    public string Get(string key) => settings.TryGetValue(key, out var v) ? v : "";
    public void Set(string key, string value) => settings[key] = value;
}

Console.WriteLine("=== Singleton Demo ===");
var first = AppConfig.Instance;
var second = AppConfig.Instance;
Console.WriteLine($"Same instance: {ReferenceEquals(first, second)}");
first.Set("theme", "dark");
Console.WriteLine($"Environment: {second.Environment}");
Console.WriteLine($"Theme from second ref: {second.Get("theme")}");
Console.WriteLine("=== Done ===");
