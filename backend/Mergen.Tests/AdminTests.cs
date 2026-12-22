using System.Net;
using System.Net.Http.Json;
using Mergen.Api;
using Microsoft.AspNetCore.Hosting;
using Microsoft.AspNetCore.Mvc.Testing;
using Microsoft.EntityFrameworkCore;
using Microsoft.EntityFrameworkCore.Infrastructure;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Xunit;
namespace Mergen.Tests;
public class AdminTests
{
    internal static WebApplicationFactory<Program> App(TimeProvider? clock = null)
    {
        var name = Guid.NewGuid().ToString();
        return new WebApplicationFactory<Program>().WithWebHostBuilder(b => b.UseEnvironment("Testing").ConfigureServices(s => {
            s.RemoveAll<DbContextOptions<NewsDb>>(); s.RemoveAll<IDbContextOptionsConfiguration<NewsDb>>(); s.RemoveAll<NewsDb>();
            s.AddDbContext<NewsDb>(o => o.UseInMemoryDatabase(name));
            if(clock is not null) { s.RemoveAll<TimeProvider>(); s.AddSingleton(clock); }
        }));
    }
    internal const string TestPassword = "isolated-tests-only-strong-password";
    internal static async Task Provision(WebApplicationFactory<Program> app)
    {
        using var scope = app.Services.CreateScope();
        await new AdminSecurity(scope.ServiceProvider.GetRequiredService<NewsDb>(), scope.ServiceProvider.GetRequiredService<TimeProvider>()).ResetAsync(TestPassword);
    }
    [Fact]
    public async Task Provisioned_login_issues_random_token_storing_only_its_hash()
    {
        await using var app = App(); await Provision(app);
        var client=app.CreateClient();
        var response=await client.PostAsJsonAsync("/api/admin/login",new {username="TENGRI",password=TestPassword});
        Assert.Equal(HttpStatusCode.OK,response.StatusCode);
        var json=await response.Content.ReadFromJsonAsync<System.Text.Json.Nodes.JsonObject>();
        var token=json!["token"]!.GetValue<string>();
        Assert.True(token.Length>=43);
        using var scope=app.Services.CreateScope(); var db=scope.ServiceProvider.GetRequiredService<NewsDb>();
        var account=await db.AdminAccounts.SingleAsync();
        Assert.DoesNotContain(TestPassword,account.PasswordHash);
        Assert.NotEqual(token,(await db.AdminSessions.SingleAsync()).TokenHash);
        Assert.Contains(await db.AdminAudits.ToListAsync(),x=>x.Action=="login");
        client.DefaultRequestHeaders.Authorization=new("Bearer",token);
        Assert.Equal(HttpStatusCode.OK,(await client.GetAsync("/api/admin/dashboard")).StatusCode);
    }
    internal static async Task<string> Login(HttpClient client)
    {
        var r=await client.PostAsJsonAsync("/api/admin/login",new {username="TENGRI",password=TestPassword}); r.EnsureSuccessStatusCode();
        var json=await r.Content.ReadFromJsonAsync<System.Text.Json.Nodes.JsonObject>();
        var token=json!["token"]!.GetValue<string>(); client.DefaultRequestHeaders.Authorization=new("Bearer",token); return token;
    }
    [Fact]
    public async Task Five_failures_lock_all_usernames_and_survive_new_client()
    {
        var clock=new TestClock(); await using var app=App(clock); await Provision(app);
        for(int i=0;i<5;i++) Assert.Equal(HttpStatusCode.Unauthorized,(await app.CreateClient().PostAsJsonAsync("/api/admin/login",new {username="wrong-user",password="wrong"})).StatusCode);
        Assert.Equal(HttpStatusCode.TooManyRequests,(await app.CreateClient().PostAsJsonAsync("/api/admin/login",new {username="TENGRI",password=TestPassword})).StatusCode);
        clock.Advance(TimeSpan.FromMinutes(15)); await Login(app.CreateClient());
        using var scope=app.Services.CreateScope(); Assert.Equal(5,await scope.ServiceProvider.GetRequiredService<NewsDb>().AdminAudits.CountAsync(x=>x.Action=="login_failed"));
    }
    internal sealed class TestClock : TimeProvider
    {
        private DateTimeOffset now=new(2026,12,9,0,0,0,TimeSpan.Zero);
        public override DateTimeOffset GetUtcNow()=>now;
        public void Advance(TimeSpan delta)=>now+=delta;
    }
    [Fact]
    public async Task Idle_timeout_is_sliding_server_side_and_logout_revokes()
    {
        var clock=new TestClock(); await using var app=App(clock); await Provision(app); var client=app.CreateClient(); await Login(client);
        clock.Advance(TimeSpan.FromMinutes(29)); Assert.Equal(HttpStatusCode.OK,(await client.GetAsync("/api/admin/dashboard")).StatusCode);
        clock.Advance(TimeSpan.FromMinutes(29)); Assert.Equal(HttpStatusCode.OK,(await client.GetAsync("/api/admin/dashboard")).StatusCode);
        clock.Advance(TimeSpan.FromMinutes(30)); Assert.Equal(HttpStatusCode.Unauthorized,(await client.GetAsync("/api/admin/dashboard")).StatusCode);
        await Login(client);
        Assert.Equal(HttpStatusCode.NoContent,(await client.PostAsJsonAsync("/api/admin/logout",new {})).StatusCode);
        Assert.Equal(HttpStatusCode.Unauthorized,(await client.GetAsync("/api/admin/dashboard")).StatusCode);
        await Login(client); await Provision(app);
        Assert.Equal(HttpStatusCode.Unauthorized,(await client.GetAsync("/api/admin/dashboard")).StatusCode);
    }
    [Fact]
    public async Task Hidden_article_stays_hidden_on_recollect_and_can_be_republished()
    {
        await using var app=App(); await Provision(app); var client=app.CreateClient(); await Login(client);
        var article=new Article {Title="Original",Url="https://example.com/moderated",PublishedAt=DateTimeOffset.UtcNow};
        using(var scope=app.Services.CreateScope()) {var db=scope.ServiceProvider.GetRequiredService<NewsDb>(); db.Articles.Add(article); await db.SaveChangesAsync();}
        Assert.Equal(HttpStatusCode.NoContent,(await client.PostAsJsonAsync($"/api/admin/articles/{article.Id}/visibility",new {hidden=true})).StatusCode);
        Assert.Equal(HttpStatusCode.NotFound,(await client.GetAsync($"/api/articles/{article.Id}")).StatusCode);
        using(var scope=app.Services.CreateScope()) {
            var db=scope.ServiceProvider.GetRequiredService<NewsDb>();
            await new ArticleWriter(db).StoreAsync([new Article {Title="Changed",Url=article.Url,PublishedAt=article.PublishedAt}]);
        }
        Assert.Equal(0,(await client.GetFromJsonAsync<ArticlePage>("/api/articles"))!.Total);
        var adminJson=await client.GetStringAsync("/api/admin/articles?hidden=true&q=Original"); Assert.Contains(article.Id.ToString(),adminJson);
        Assert.Equal(HttpStatusCode.NoContent,(await client.PostAsJsonAsync($"/api/admin/articles/{article.Id}/visibility",new {hidden=false})).StatusCode);
        Assert.Equal(HttpStatusCode.OK,(await client.GetAsync($"/api/articles/{article.Id}")).StatusCode);
        Assert.Contains("article_hidden",await client.GetStringAsync("/api/admin/audit"));
        Assert.Contains("article_published",await client.GetStringAsync("/api/admin/audit"));
        Assert.Equal(HttpStatusCode.Unauthorized,(await app.CreateClient().PostAsJsonAsync($"/api/admin/articles/{article.Id}/visibility",new{hidden=true})).StatusCode);
    }
    [Fact]
    public async Task Unprovisioned_installation_has_no_default_login()
    {
        await using var app = App();
        var client = app.CreateClient();
        var response = await client.PostAsJsonAsync("/api/admin/login", new {username="TENGRI",password="not-a-real-password"});
        Assert.Equal(HttpStatusCode.ServiceUnavailable,response.StatusCode);
        Assert.Contains("not_provisioned",await response.Content.ReadAsStringAsync());
    }
    [Theory]
    [InlineData("/api/admin/dashboard")]
    [InlineData("/api/admin/articles")]
    [InlineData("/api/admin/audit")]
    public async Task Management_reads_require_authentication(string path)
    {
        await using var app = App();
        Assert.Equal(HttpStatusCode.Unauthorized, (await app.CreateClient().GetAsync(path)).StatusCode);
    }
}
