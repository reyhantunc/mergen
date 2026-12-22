using System.Net;
using System.Net.Http.Json;
using Microsoft.Extensions.DependencyInjection;
using Mergen.Api;
using Microsoft.EntityFrameworkCore;
using Xunit;
namespace Mergen.Tests;
public class SourceHealthTests
{
    internal static readonly FeedSource Source=new("test","Test","https://example.com/feed","gundem");
    internal const string Feed="<rss><channel><item><title>Real fixture</title><link>https://example.com/one</link><pubDate>Wed, 09 Dec 2026 00:00:00 GMT</pubDate></item></channel></rss>";
    internal sealed class Handler : HttpMessageHandler
    {
        public int Calls; public HttpStatusCode Status=HttpStatusCode.OK;
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request,CancellationToken ct) {
            Calls++; return Task.FromResult(new HttpResponseMessage(Status){Content=new StringContent(Feed)});
        }
    }
    [Fact]
    public async Task Failed_collection_records_error_queue_then_recovery_resolves_without_erasing_history()
    {
        await using var db=new NewsDb(new DbContextOptionsBuilder<NewsDb>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        var handler=new Handler{Status=HttpStatusCode.ServiceUnavailable}; using var http=new HttpClient(handler);
        var collector=new FeedCollector(http,new ArticleWriter(db));
        await Assert.ThrowsAsync<HttpRequestException>(()=>collector.CollectAsync(Source));
        var state=await db.SourceStates.SingleAsync(); Assert.Equal(1,state.ConsecutiveFailures); Assert.Equal("HttpRequestException",state.LastError);
        Assert.Equal("failed",(await db.CollectionRuns.SingleAsync()).Status);
        var error=await db.SourceErrors.SingleAsync(); Assert.Null(error.ResolvedAt);
        handler.Status=HttpStatusCode.OK; await collector.CollectAsync(Source);
        Assert.Equal(0,state.ConsecutiveFailures); Assert.NotNull(error.ResolvedAt); Assert.Equal(2,await db.CollectionRuns.CountAsync());
    }
    [Fact]
    public async Task Pause_only_blocks_future_collection_and_is_reversible()
    {
        await using var app=AdminTests.App(); await AdminTests.Provision(app); var client=app.CreateClient(); await AdminTests.Login(client);
        var handler=new Handler(); using var http=new HttpClient(handler);
        using(var scope=app.Services.CreateScope()) await new FeedCollector(http,new ArticleWriter(scope.ServiceProvider.GetRequiredService<NewsDb>())).CollectAsync(Source);
        Assert.Equal(HttpStatusCode.NoContent,(await client.PostAsJsonAsync("/api/admin/sources/test/pause",new{paused=true})).StatusCode);
        using(var scope=app.Services.CreateScope()) await new FeedCollector(http,new ArticleWriter(scope.ServiceProvider.GetRequiredService<NewsDb>())).CollectAsync(Source);
        Assert.Equal(1,handler.Calls);
        Assert.Equal(1,(await client.GetFromJsonAsync<ArticlePage>("/api/articles"))!.Total);
        Assert.Equal(HttpStatusCode.NoContent,(await client.PostAsJsonAsync("/api/admin/sources/test/pause",new{paused=false})).StatusCode);
        using(var scope=app.Services.CreateScope()) await new FeedCollector(http,new ArticleWriter(scope.ServiceProvider.GetRequiredService<NewsDb>())).CollectAsync(Source);
        Assert.Equal(2,handler.Calls);
        Assert.Contains("source_resumed",await client.GetStringAsync("/api/admin/audit"));
    }
    [Fact]
    public async Task Dashboard_exposes_persisted_alerts_and_acknowledgement_keeps_history()
    {
        await using var app=AdminTests.App(); await AdminTests.Provision(app); var client=app.CreateClient(); await AdminTests.Login(client);
        using(var scope=app.Services.CreateScope()) {
            var db=scope.ServiceProvider.GetRequiredService<NewsDb>(); using var http=new HttpClient(new Handler{Status=HttpStatusCode.BadGateway});
            await Assert.ThrowsAsync<HttpRequestException>(()=>new FeedCollector(http,new ArticleWriter(db)).CollectAsync(Source));
        }
        var dashboard=System.Text.Json.Nodes.JsonNode.Parse(await client.GetStringAsync("/api/admin/dashboard"))!;
        Assert.Contains("HttpRequestException",dashboard.ToJsonString());
        var errorId=dashboard["alerts"]![0]!["id"]!.GetValue<string>();
        Assert.Equal(HttpStatusCode.NoContent,(await client.PostAsJsonAsync($"/api/admin/errors/{errorId}/acknowledge",new{})).StatusCode);
        Assert.Contains("acknowledgedAt",await client.GetStringAsync("/api/admin/errors?includeResolved=true"));
        Assert.Contains("failed",await client.GetStringAsync("/api/admin/sources/test/history"));
        Assert.Contains("error_acknowledged",await client.GetStringAsync("/api/admin/audit"));
    }
    [Fact]
    public async Task Successful_collection_records_persistent_health_and_history()
    {
        var options=new DbContextOptionsBuilder<NewsDb>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options;
        var handler=new Handler(); using var http=new HttpClient(handler);
        await using(var db=new NewsDb(options)) await new FeedCollector(http,new ArticleWriter(db)).CollectAsync(Source);
        await using var reopened=new NewsDb(options);
        var health=await reopened.SourceStates.SingleAsync(); Assert.Equal("test",health.Id); Assert.NotNull(health.LastSuccessAt); Assert.Equal(0,health.ConsecutiveFailures);
        var run=await reopened.CollectionRuns.SingleAsync(); Assert.Equal("success",run.Status); Assert.Equal(1,run.Inserted);
    }
}
