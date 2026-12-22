namespace Mergen.Api;
public sealed class NewsWorker(IServiceScopeFactory scopes, IConfiguration config, ILogger<NewsWorker> logger) : BackgroundService
{
    protected override async Task ExecuteAsync(CancellationToken stoppingToken)
    {
        if (!config.GetValue<bool>("Collector:Enabled")) return;
        var interval = TimeSpan.FromSeconds(Math.Clamp(config.GetValue<int?>("Collector:IntervalSeconds") ?? 900, 60, 86400));
        while (!stoppingToken.IsCancellationRequested)
        {
            foreach (var source in (config.GetSection("Sources").Get<FeedSource[]>() ?? []).Where(s => s.Enabled))
            {
                try
                {
                    using var scope = scopes.CreateScope();
                    var result = await scope.ServiceProvider.GetRequiredService<FeedCollector>().CollectAsync(source, stoppingToken);
                    logger.LogInformation("Source {Source}: parsed {Parsed}, inserted {Inserted}", result.SourceId, result.Parsed, result.Inserted);
                }
                catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested) { return; }
                catch (Exception ex)
                {
                    logger.LogWarning("Source {Source} collection failed ({Type}); retry next round", source.Id, ex.GetType().Name);
                }
            }
            try { await Task.Delay(interval, stoppingToken); }
            catch (OperationCanceledException) when (stoppingToken.IsCancellationRequested) { return; }
        }
    }
}
