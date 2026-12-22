using Mergen.Api;
using Microsoft.EntityFrameworkCore;
var builder = WebApplication.CreateBuilder(args);
var connectionString = builder.Configuration.GetConnectionString("Orkhon");
if (string.IsNullOrWhiteSpace(connectionString))
{
    connectionString = new Npgsql.NpgsqlConnectionStringBuilder {
        Host = builder.Configuration["Database:Host"] ?? "localhost",
        Database = builder.Configuration["POSTGRES_DB"] ?? "orkhon",
        Username = builder.Configuration["POSTGRES_USER"] ?? "postgres",
        Password = builder.Configuration["POSTGRES_PASSWORD"] ?? "",
        Timeout = 10, CommandTimeout = 15,
        GssEncryptionMode = Npgsql.GssEncryptionMode.Disable
    }.ConnectionString;
}
builder.Services.AddDbContext<NewsDb>(o => o.UseNpgsql(connectionString));
builder.Services.AddScoped<AdminSecurity>();
builder.Services.AddScoped<ArticleWriter>();
builder.Services.AddHttpClient<TranslationService>(http => http.Timeout=TimeSpan.FromMilliseconds(500));
builder.Services.AddHttpClient<FeedCollector>(http => {
    http.Timeout = TimeSpan.FromSeconds(20);
    http.MaxResponseContentBufferSize = 3_000_000;
    http.DefaultRequestHeaders.UserAgent.ParseAdd("Mergen/0.1");
}).ConfigurePrimaryHttpMessageHandler(() => new HttpClientHandler {
    AllowAutoRedirect = false,
    AutomaticDecompression = System.Net.DecompressionMethods.All
});
builder.Services.AddSingleton<TimeProvider>(TimeProvider.System);
builder.Services.AddHttpClient("SuperLig", http => {
    http.Timeout = TimeSpan.FromSeconds(15);
    http.MaxResponseContentBufferSize = 3_000_000;
    http.DefaultRequestHeaders.UserAgent.ParseAdd("Mergen/0.4");
}).ConfigurePrimaryHttpMessageHandler(() => new HttpClientHandler {
    AllowAutoRedirect = false,
    AutomaticDecompression = System.Net.DecompressionMethods.All
});
builder.Services.AddSingleton(sp => new SuperLigService(
    sp.GetRequiredService<IHttpClientFactory>().CreateClient("SuperLig"),
    sp.GetRequiredService<TimeProvider>()));
if (!builder.Environment.IsEnvironment("Testing")) {
    builder.Services.AddHostedService<NewsWorker>();
    builder.Services.AddHostedService<TranslationWorker>();
}
var app = builder.Build();
if (args.Contains("--migrate"))
{
    using var scope = app.Services.CreateScope();
    await scope.ServiceProvider.GetRequiredService<NewsDb>().Database.MigrateAsync();
    Console.WriteLine("Database migrations applied.");
    return;
}
if (args.Contains("--collect-once"))
{
    var failures = 0;
    foreach (var source in (app.Configuration.GetSection("Sources").Get<FeedSource[]>() ?? []).Where(s => s.Enabled))
    {
        try
        {
            using var scope = app.Services.CreateScope();
            var result = await scope.ServiceProvider.GetRequiredService<FeedCollector>().CollectAsync(source);
            Console.WriteLine(System.Text.Json.JsonSerializer.Serialize(result));
        }
        catch (Exception ex) { failures++; Console.Error.WriteLine($"Source {source.Id} failed ({ex.GetType().Name})."); }
    }
    Environment.ExitCode = failures > 0 ? 1 : 0;
    return;
}
app.MapGet("/health", () => Results.Ok(new { status = "ok", application = "Mergen" }));
app.MapGet("/api/categories", () => Mergen.Api.Categories.All);
app.MapGet("/ready", async (NewsDb db, CancellationToken ct) =>
    await db.Database.CanConnectAsync(ct) ? Results.Ok(new { status = "ready" }) : Results.StatusCode(503));
app.MapAdmin();
app.MapArticles();
app.MapSuperLig();
app.Run();
public partial class Program { }