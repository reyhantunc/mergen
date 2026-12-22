using System.Net;
using System.Text;
using Mergen.Api;
using Xunit;
namespace Mergen.Tests;

public class SuperLigServiceTests
{
    private sealed class Clock : TimeProvider {
        public DateTimeOffset Now = SuperLigParserTests.Now;
        public override DateTimeOffset GetUtcNow() => Now;
    }
    private sealed class Handler(Func<int, HttpResponseMessage> reply) : HttpMessageHandler {
        public int Calls;
        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request,CancellationToken ct) {
            var count=Interlocked.Increment(ref Calls); await Task.Delay(10,ct); return reply(count);
        }
    }
    private static HttpResponseMessage Html()=>new(HttpStatusCode.OK) { Content=new StringContent(SuperLigParserTests.Fixture(),Encoding.UTF8,"text/html") };
    [Fact]
    public async Task Concurrent_requests_share_cache_and_expiry_refetches() {
        var clock=new Clock();var handler=new Handler(_=>Html());
        var service=new SuperLigService(new HttpClient(handler),clock);
        var values=await Task.WhenAll(Enumerable.Range(0,8).Select(_=>service.GetAsync()));
        Assert.Equal(1,handler.Calls);Assert.All(values,v=>Assert.False(v.Stale));
        clock.Now=clock.Now.AddMinutes(6);await service.GetAsync();Assert.Equal(2,handler.Calls);
        await Assert.ThrowsAsync<ArgumentOutOfRangeException>(()=>service.GetAsync(0));
        await Assert.ThrowsAsync<ArgumentOutOfRangeException>(()=>service.GetAsync(61));
    }
    [Fact]
    public async Task Upstream_failure_marks_last_success_stale_but_never_older_than_24_hours() {
        var clock=new Clock();var handler=new Handler(n=>n==1?Html():throw new HttpRequestException("offline"));
        var service=new SuperLigService(new HttpClient(handler),clock);
        var first=await service.GetAsync();clock.Now=clock.Now.AddMinutes(6);
        var stale=await service.GetAsync();Assert.True(stale.Stale);Assert.Equal(first.FetchedAt,stale.FetchedAt);
        clock.Now=clock.Now.AddHours(25);
        await Assert.ThrowsAsync<HttpRequestException>(()=>service.GetAsync());
    }
    [Fact]
    public async Task First_fetch_failure_never_returns_demo_data() {
        var service=new SuperLigService(new HttpClient(new Handler(_=>throw new HttpRequestException("offline"))),new Clock());
        await Assert.ThrowsAsync<HttpRequestException>(()=>service.GetAsync());
    }
}
