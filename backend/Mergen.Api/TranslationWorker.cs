using Microsoft.EntityFrameworkCore;
namespace Mergen.Api;

public sealed class TranslationWorker(IServiceScopeFactory scopes, IConfiguration configuration,
    ILogger<TranslationWorker> logger) : BackgroundService
{
    public async Task RunOnceAsync(CancellationToken ct)
    {
        if(string.IsNullOrWhiteSpace(configuration["Translation:BaseUrl"])) return;
        using var scope=scopes.CreateScope();
        var db=scope.ServiceProvider.GetRequiredService<NewsDb>();
        var service=scope.ServiceProvider.GetRequiredService<TranslationService>();
        var rows=await db.Articles.AsNoTracking()
            .Where(a=>a.SourceName=="CISA KEV" || a.SourceName=="GitHub Security Advisories")
            .OrderByDescending(a=>a.PublishedAt).Select(a=>a.Id).ToListAsync(ct);
        foreach(var ids in rows.Chunk(100))
        {
            var articles=await db.Articles.AsNoTracking().Where(a=>ids.Contains(a.Id)).ToListAsync(ct);
            await service.EnrichAsync(articles.Select(ArticleEndpoints.ToDto).ToArray(),ct);
        }
    }
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        while(!stoppingToken.IsCancellationRequested)
        {
            try { await RunOnceAsync(stoppingToken); }
            catch(OperationCanceledException) when(stoppingToken.IsCancellationRequested) { break; }
            catch(Exception ex) { logger.LogWarning("Translation queue scan failed ({Type})",ex.GetType().Name); }
            try { await Task.Delay(TimeSpan.FromSeconds(60),stoppingToken); }
            catch(OperationCanceledException) { break; }
        }
    }
}
