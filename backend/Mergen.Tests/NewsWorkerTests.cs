using System.Net;
using Mergen.Api;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Configuration;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.Logging.Abstractions;
using Xunit;
namespace Mergen.Tests;
public class NewsWorkerTests
{
    [Fact]
    public async Task Worker_collects_without_manual_trigger_and_continues_after_source_error()
    {
        var config = new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string,string?> {
            ["Collector:Enabled"]="true", ["Collector:IntervalSeconds"]="60",
            ["Sources:0:Id"]="bad", ["Sources:0:Name"]="Bad", ["Sources:0:Url"]="https://example.com/bad", ["Sources:0:CategorySlug"]="gundem",
            ["Sources:1:Id"]="good", ["Sources:1:Name"]="Good", ["Sources:1:Url"]="https://example.com/good", ["Sources:1:CategorySlug"]="gundem"
        }).Build();
        var name=Guid.NewGuid().ToString();
        var services = new ServiceCollection();
        services.AddDbContext<NewsDb>(o=>o.UseInMemoryDatabase(name));
        services.AddScoped<ArticleWriter>();
        services.AddSingleton(new HttpClient(new FixtureHandler()));
        services.AddScoped<FeedCollector>();
        await using var provider = services.BuildServiceProvider();
        using var worker = new NewsWorker(provider.GetRequiredService<IServiceScopeFactory>(), config, NullLogger<NewsWorker>.Instance);
        await worker.StartAsync(CancellationToken.None);
        var found=false;
        for(var i=0;i<100;i++)
        {
            using var scope=provider.CreateScope();
            if(await scope.ServiceProvider.GetRequiredService<NewsDb>().Articles.AnyAsync()) { found=true; break; }
            await Task.Delay(20);
        }
        await worker.StopAsync(CancellationToken.None);
        Assert.True(found,"Background worker did not collect from the healthy source.");
    }
    private sealed class FixtureHandler : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request,CancellationToken ct)
        {
            if(request.RequestUri!.AbsolutePath=="/bad") return Task.FromResult(new HttpResponseMessage(HttpStatusCode.ServiceUnavailable));
            const string xml="<rss><channel><item><title>Test</title><link>https://example.com/item</link><pubDate>Fri, 23 Oct 2026 12:00:00 GMT</pubDate></item></channel></rss>";
            return Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK){Content=new StringContent(xml)});
        }
    }
}
