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
public class ArticleApiTests
{
    private static WebApplicationFactory<Program> CreateApp()
    {
        var name = Guid.NewGuid().ToString();
        return new WebApplicationFactory<Program>()
        .WithWebHostBuilder(b => b.UseEnvironment("Testing").ConfigureServices(s => {
            s.RemoveAll<DbContextOptions<NewsDb>>();
            s.RemoveAll<IDbContextOptionsConfiguration<NewsDb>>();
            s.RemoveAll<NewsDb>();
            s.AddDbContext<NewsDb>(o => o.UseInMemoryDatabase(name));
        }));
    }
    [Fact]
    public async Task Image_url_is_nullable_string_in_list_and_detail_json()
    {
        await using var app = CreateApp();
        var withImage = FeedImageTests.Parse("<media:thumbnail url='https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg'/>");
        var withoutImage = new Article { Title = "No image", Url = "https://example.com/without", PublishedAt = withImage.PublishedAt };
        using (var scope = app.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<NewsDb>();
            db.Articles.AddRange(withImage, withoutImage);
            await db.SaveChangesAsync();
        }
        var client = app.CreateClient();
        foreach (var article in new[] { withImage, withoutImage })
        {
            using var json = System.Text.Json.JsonDocument.Parse(await client.GetStringAsync("/api/articles/" + article.Id));
            Assert.Equal(article.ImageUrl, json.RootElement.GetProperty("imageUrl").GetString());
        }
        using var page = System.Text.Json.JsonDocument.Parse(await client.GetStringAsync("/api/articles"));
        foreach (var item in page.RootElement.GetProperty("items").EnumerateArray())
            Assert.Equal(item.GetProperty("id").GetGuid() == withImage.Id ? withImage.ImageUrl : null, item.GetProperty("imageUrl").GetString());
    }
    [Fact]
    public async Task Articles_filter_by_category_and_search_then_paginate()
    {
        await using var app = CreateApp();
        using (var scope = app.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<NewsDb>();
            db.Articles.AddRange(
                new Article { Title="Linux güncellemesi", Url="https://example.com/1", CategorySlug="yazilim", PublishedAt=DateTimeOffset.UtcNow },
                new Article { Title="Linux güvenliği", Url="https://example.com/2", CategorySlug="yazilim", PublishedAt=DateTimeOffset.UtcNow.AddHours(-1) },
                new Article { Title="Linux etkinliği", Url="https://example.com/3", CategorySlug="gundem", PublishedAt=DateTimeOffset.UtcNow });
            await db.SaveChangesAsync();
        }
        var page = await app.CreateClient().GetFromJsonAsync<ArticlePage>("/api/articles?category=yazilim&q=Linux&page=2&pageSize=1");
        Assert.NotNull(page);
        Assert.Equal(2, page.Total);
        Assert.Equal(2, page.Page);
        Assert.Equal(1, page.PageSize);
        Assert.Equal("Linux güvenliği", Assert.Single(page.Items).Title);
    }
    [Fact]
    public async Task Article_detail_returns_saved_article_and_unknown_id_returns_404()
    {
        await using var app = CreateApp();
        var article = new Article { Title="Test haberi", Url="https://example.com/detail", SourceName="Test kaynağı", CategorySlug="teknoloji", PublishedAt=DateTimeOffset.UtcNow };
        using (var scope = app.Services.CreateScope())
        {
            var db = scope.ServiceProvider.GetRequiredService<NewsDb>();
            db.Articles.Add(article);
            await db.SaveChangesAsync();
        }
        var client = app.CreateClient();
        var response = await client.GetAsync("/api/articles/"+article.Id);
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var item = await response.Content.ReadFromJsonAsync<ArticleDto>();
        Assert.Equal(article.Title, item!.Title);
        Assert.Equal("Teknoloji", item.CategoryName);
        Assert.Equal(HttpStatusCode.NotFound, (await client.GetAsync("/api/articles/"+Guid.NewGuid())).StatusCode);
    }
    [Theory]
    [InlineData("page=0")]
    [InlineData("page=-1")]
    [InlineData("page=1000000")]
    [InlineData("pageSize=0")]
    [InlineData("pageSize=101")]
    [InlineData("category=unknown")]
    public async Task Invalid_query_is_rejected(string query)
    {
        await using var app = CreateApp();
        Assert.Equal(HttpStatusCode.BadRequest, (await app.CreateClient().GetAsync("/api/articles?"+query)).StatusCode);
    }
    [Fact]
    public async Task Readiness_checks_database_connectivity()
    {
        await using var app=CreateApp();
        Assert.Equal(HttpStatusCode.OK,(await app.CreateClient().GetAsync("/ready")).StatusCode);
    }
    [Fact]
    public async Task Empty_database_returns_empty_page_not_demo_news()
    {
        await using var app = CreateApp();
        var response = await app.CreateClient().GetAsync("/api/articles");
        Assert.Equal(HttpStatusCode.OK, response.StatusCode);
        var page = await response.Content.ReadFromJsonAsync<ArticlePage>();
        Assert.NotNull(page);
        Assert.Empty(page.Items);
        Assert.Equal(0, page.Total);
    }
}
