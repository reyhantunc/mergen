using System.Net;
using Mergen.Api;
using Microsoft.EntityFrameworkCore;
using Xunit;
namespace Mergen.Tests;
public class FeedCollectorTests
{
    [Fact]
    public async Task Security_source_uses_json_adapter()
    {
        const string json="""[{"summary":"Test advisory","description":"Test","html_url":"https://github.com/advisories/GHSA-2345-6789-abcd","published_at":"2026-10-22T12:00:00Z","withdrawn_at":null}]""";
        using var http=new HttpClient(new FixtureHandler(json));
        await using var db=new NewsDb(new DbContextOptionsBuilder<NewsDb>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        var collector=new FeedCollector(http,new ArticleWriter(db));
        var result=await collector.CollectAsync(new FeedSource("test","GitHub","https://example.com/json","yazilim",Kind:"security-json"));
        Assert.Equal(1,result.Inserted);
        Assert.Equal("Test advisory",(await db.Articles.SingleAsync()).Title);
    }
    [Fact]
    public async Task Downloaded_feed_is_persisted_and_repeat_is_idempotent()
    {
        var xml = """<rss><channel><item><title>Test haberi</title><link>https://example.com/item</link><pubDate>Fri, 23 Oct 2026 12:00:00 GMT</pubDate></item></channel></rss>""";
        using var http = new HttpClient(new FixtureHandler(xml));
        await using var db = new NewsDb(new DbContextOptionsBuilder<NewsDb>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options);
        var collector = new FeedCollector(http, new ArticleWriter(db));
        var source = new FeedSource("test", "Test Yayını", "https://example.com/rss", "gundem");
        var first = await collector.CollectAsync(source);
        Assert.Equal(1, first.Parsed);
        Assert.Equal(1, first.Inserted);
        Assert.Equal("Test haberi", (await db.Articles.SingleAsync()).Title);
        Assert.Equal(0, (await collector.CollectAsync(source)).Inserted);
    }
    private sealed class FixtureHandler(string xml) : HttpMessageHandler
    {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request, CancellationToken ct) =>
            Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) { Content = new StringContent(xml) });
    }
}
