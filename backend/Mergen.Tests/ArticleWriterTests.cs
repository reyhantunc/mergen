using Mergen.Api;
using Microsoft.EntityFrameworkCore;
using Xunit;
namespace Mergen.Tests;
public class ArticleWriterTests
{
    [Fact]
    public async Task Recollection_backfills_then_updates_only_image_and_preserves_it_when_missing()
    {
        var options = new DbContextOptionsBuilder<NewsDb>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options;
        await using var db = new NewsDb(options);
        var writer = new ArticleWriter(db);
        var original = FeedImageTests.Parse("");
        original.Summary = "Original summary";
        var id = original.Id;
        var published = original.PublishedAt;
        var ingested = original.IngestedAt;
        Assert.Equal(1, await writer.StoreAsync([original]));
        foreach (var image in new[] { "one.jpg", "two.jpg", "two.jpg" })
        {
            var updated = FeedImageTests.Parse($"<media:thumbnail url='https://trthaberstatic.cdn.wp.trt.com.tr/{image}'/>");
            updated.Title = "Changed title";
            updated.Summary = "Changed summary";
            updated.IngestedAt = ingested.AddDays(1);
            Assert.Equal(0, await writer.StoreAsync([updated, updated]));
            db.ChangeTracker.Clear();
            var saved = Assert.Single(await db.Articles.ToListAsync());
            Assert.Equal("https://trthaberstatic.cdn.wp.trt.com.tr/" + image, saved.ImageUrl);
            Assert.Equal(id, saved.Id);
            Assert.Equal(original.Title, saved.Title);
            Assert.Equal("Original summary", saved.Summary);
            Assert.Equal(published, saved.PublishedAt);
            Assert.Equal(ingested, saved.IngestedAt);
        }
        Assert.Equal(0, await writer.StoreAsync([FeedImageTests.Parse("")]));
        Assert.Equal("https://trthaberstatic.cdn.wp.trt.com.tr/two.jpg", (await db.Articles.SingleAsync()).ImageUrl);
    }
    [Fact]
    public async Task Repeated_collection_does_not_duplicate_articles()
    {
        var options = new DbContextOptionsBuilder<NewsDb>().UseInMemoryDatabase(Guid.NewGuid().ToString()).Options;
        await using var db = new NewsDb(options);
        var writer = new ArticleWriter(db);
        Article Item() => new() { Title="Test haberi", Url="https://example.com/news", PublishedAt=DateTimeOffset.UtcNow };
        Assert.Equal(1, await writer.StoreAsync([Item(), Item()]));
        Assert.Equal(0, await writer.StoreAsync([Item()]));
        Assert.Equal(1, await db.Articles.CountAsync());
    }
}
