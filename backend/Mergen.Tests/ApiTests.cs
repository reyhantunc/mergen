using Microsoft.AspNetCore.Mvc.Testing;
using Xunit;
namespace Mergen.Tests;
public class ApiTests : IClassFixture<WebApplicationFactory<Program>>
{
    private readonly HttpClient client;
    public ApiTests(WebApplicationFactory<Program> app) => client = app.CreateClient();
    [Fact]
    public async Task Categories_include_requested_sections()
    {
        var response = await client.GetAsync("/api/categories");
        Assert.Equal(System.Net.HttpStatusCode.OK, response.StatusCode);
        var json = await response.Content.ReadAsStringAsync();
        Assert.Contains("siber-guvenlik", json);
        Assert.Contains("saglik", json);
    }
    [Fact]
    public async Task Health_returns_success()
    {
        var response = await client.GetAsync("/health");
        Assert.Equal(System.Net.HttpStatusCode.OK, response.StatusCode);
    }
}
