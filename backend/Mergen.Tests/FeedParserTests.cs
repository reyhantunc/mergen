using Mergen.Api;
using Xunit;
namespace Mergen.Tests;
public class FeedParserTests
{
    private static readonly DateTimeOffset Now = DateTimeOffset.Parse("2026-10-23T13:00:00Z");
    private static readonly FeedSource Source = new("test", "Test Yayıncısı", "https://example.com/rss", "teknoloji");
    [Theory]
    [InlineData("https://example.com/future", "Fri, 23 Oct 2026 23:00:00 GMT")]
    [InlineData("https://user:pass@example.com/private", "Fri, 23 Oct 2026 12:00:00 GMT")]
    [InlineData("javascript:alert(1)", "Fri, 23 Oct 2026 12:00:00 GMT")]
    [InlineData("https://example.com/bad-date", "not-a-date")]
    public void Unsafe_or_unreliable_item_is_not_published(string url, string date)
    {
        var xml = $"<rss><channel><item><title>Test</title><link>{url}</link><pubDate>{date}</pubDate></item></channel></rss>";
        Assert.Empty(FeedParser.Parse(xml, Source, Now));
    }
    [Fact]
    public void Xml_external_entities_are_prohibited()
    {
        const string xml = "<!DOCTYPE rss [<!ENTITY xxe SYSTEM 'file:///etc/hostname'>]><rss><channel><item><title>&xxe;</title></item></channel></rss>";
        Assert.Throws<System.Xml.XmlException>(() => FeedParser.Parse(xml, Source, Now));
    }
    [Fact]
    public void Atom_entry_is_read_with_namespace_and_alternate_link()
    {
        var xml = """<feed xmlns="http://www.w3.org/2005/Atom"><entry><title>Yeni sürüm</title><link rel="alternate" href="https://example.com/atom"/><summary>Güvenlik güncellemesi</summary><published>2026-10-23T12:00:00Z</published></entry></feed>""";
        var a = Assert.Single(FeedParser.Parse(xml, Source, Now));
        Assert.Equal("https://example.com/atom", a.Url);
        Assert.Equal("Yeni sürüm", a.Title);
        Assert.Equal("Güvenlik güncellemesi", a.Summary);
    }
    [Fact]
    public void Rss_item_is_plain_text_with_original_date_and_source()
    {
        var xml = """<rss version="2.0"><channel><item><title>Yazılım &amp; güvenlik</title><link>https://example.com/news</link><description><![CDATA[<p>Yeni <b>sürüm</b> geldi.</p>]]></description><pubDate>Fri, 23 Oct 2026 12:00:00 GMT</pubDate></item></channel></rss>""";
        var a = Assert.Single(FeedParser.Parse(xml, Source, Now));
        Assert.Equal("Yazılım & güvenlik", a.Title);
        Assert.Equal("Yeni sürüm geldi.", a.Summary);
        Assert.Equal("https://example.com/news", a.Url);
        Assert.Equal("Test Yayıncısı", a.SourceName);
        Assert.Equal("teknoloji", a.CategorySlug);
        Assert.Equal(DateTimeOffset.Parse("2026-10-23T12:00:00Z"), a.PublishedAt);
        Assert.Equal(Now, a.IngestedAt);
    }
}
