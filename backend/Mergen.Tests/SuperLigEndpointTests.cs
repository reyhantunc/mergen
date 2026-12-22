using System.Net;
using System.Text;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.Extensions.DependencyInjection;
using Mergen.Api;
using Xunit;
namespace Mergen.Tests;

public class SuperLigEndpointTests
{
    private sealed class Handler(bool fail) : HttpMessageHandler {
        protected override Task<HttpResponseMessage> SendAsync(HttpRequestMessage request,CancellationToken ct) =>
            fail ? Task.FromException<HttpResponseMessage>(new HttpRequestException("offline")) :
            Task.FromResult(new HttpResponseMessage(HttpStatusCode.OK) {Content=new StringContent(SuperLigParserTests.Fixture(),Encoding.UTF8,"text/html")});
    }
    private static WebApplicationFactory<Program> App(bool fail=false)=>new WebApplicationFactory<Program>().WithWebHostBuilder(b=>b.UseEnvironment("Testing").ConfigureServices(s=>s.AddSingleton(new SuperLigService(new HttpClient(new Handler(fail)),TimeProvider.System))));
    [Theory]
    [InlineData("0")][InlineData("61")][InlineData("abc")][InlineData("9&week=10")]
    public async Task Invalid_week_is_bad_request_without_fetch(string week) {
        await using var app=App();using var client=app.CreateClient();
        Assert.Equal(HttpStatusCode.BadRequest,(await client.GetAsync("/api/sports/super-lig?week="+week)).StatusCode);
    }
    [Fact]
    public async Task Returns_real_adapter_contract_or_explicit_unavailable() {
        await using var app=App();using var client=app.CreateClient();
        var response=await client.GetAsync("/api/sports/super-lig");Assert.Equal(HttpStatusCode.OK,response.StatusCode);
        var body=await response.Content.ReadAsStringAsync();Assert.Contains("\"standings\"",body);Assert.Contains("\"homeScore\":null",body);
        await using var failed=App(true);using var other=failed.CreateClient();
        var unavailable=await other.GetAsync("/api/sports/super-lig");Assert.Equal(HttpStatusCode.ServiceUnavailable,unavailable.StatusCode);
        Assert.DoesNotContain("standings",await unavailable.Content.ReadAsStringAsync());
    }
}
