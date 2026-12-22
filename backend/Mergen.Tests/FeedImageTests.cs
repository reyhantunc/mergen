using Mergen.Api;
using Xunit;
namespace Mergen.Tests;
public class FeedImageTests
{
    private static readonly DateTimeOffset Now = DateTimeOffset.Parse("2026-12-03T13:00:00Z");
    internal static string? Image(Article article) => (string?)typeof(Article).GetProperty("ImageUrl")?.GetValue(article);
    internal static Article Parse(string metadata, string source = "trt-gundem", bool atom = false)
    {
        var entry = $"<title>Haber</title><link{(atom ? " href='https://example.com/news'/>" : ">https://example.com/news</link>")}<published>2026-12-03T12:00:00Z</published>{metadata}";
        var xml = atom ? $"<feed xmlns='http://www.w3.org/2005/Atom' xmlns:media='http://search.yahoo.com/mrss/'><entry>{entry}</entry></feed>" : $"<rss xmlns:media='http://search.yahoo.com/mrss/'><channel><item>{entry}</item></channel></rss>";
        return Assert.Single(FeedParser.Parse(xml, new FeedSource(source, source, "https://example.com/rss", "gundem"), Now));
    }
    [Theory]
    [InlineData("<media:content type='image/jpeg' url='https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg'/>", "trt-gundem", false, "https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg")]
    [InlineData("<enclosure type='image/jpeg' url='https://images.ntv.com.tr/images/aa-670758.jpg'/>", "ntv-gundem", true, "https://images.ntv.com.tr/images/aa-670758.jpg")]
    [InlineData("<link rel='enclosure' type='image/jpeg' href='https://images.ntv.com.tr/a.jpg'/>", "ntv-teknoloji", true, "https://images.ntv.com.tr/a.jpg")]
    [InlineData("<media:content medium='image' url='https://cdn.webrazzi.com/a.png'/>", "webrazzi", false, "https://cdn.webrazzi.com/a.png")]
    [InlineData("<image>https://im.haberturk.com/l/2026/12/03/3931996/jpg/1920x1080</image>", "haberturk-magazin", false, "https://im.haberturk.com/l/2026/12/03/3931996/jpg/1920x1080")]
    [InlineData("<image><url>https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg</url></image>", "trt-spor", false, "https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg")]
    [InlineData("<description><![CDATA[<img src='https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg?width=930&amp;format=webp'>]]></description>", "trt-saglik", false, "https://trthaberstatic.cdn.wp.trt.com.tr/a.jpg?width=930&format=webp")]
    [InlineData("<content type='html'>&lt;img src=&quot;https://images.ntv.com.tr/a.jpg?width=930&amp;amp;format=webp&quot;&gt;</content>", "ntv-gundem", true, "https://images.ntv.com.tr/a.jpg?width=930&format=webp")]
    public void Real_feed_forms_are_supported(string metadata, string source, bool atom, string expected)
        => Assert.Equal(expected, Image(Parse(metadata, source, atom)));

    [Theory]
    [InlineData("javascript:alert(1)")]
    [InlineData("data:image/png;base64,abc")]
    [InlineData("file:///etc/passwd")]
    [InlineData("http://trthaberstatic.cdn.wp.trt.com.tr/a.jpg")]
    [InlineData("https://evil.com/a.jpg")]
    [InlineData("https://trthaberstatic.cdn.wp.trt.com.tr.evil.com/a.jpg")]
    [InlineData("https://user@trthaberstatic.cdn.wp.trt.com.tr/a.jpg")]
    [InlineData("https://127.0.0.1/a.jpg")]
    [InlineData("https://192.168.1.1/a.jpg")]
    [InlineData("https://[::1]/a.jpg")]
    [InlineData("https://localhost/a.jpg")]
    [InlineData("https://images.ntv.com.tr/a.jpg")]
    [InlineData("https://trthaberstatic.cdn.wp.trt.com.tr/a b.jpg")]
    [InlineData("https://trthaberstatic.cdn.wp.trt.com.tr:8443/a.jpg")]
    [InlineData("not a URL")]
    public void Unsafe_images_are_ignored(string url)
        => Assert.Null(Image(Parse($"<media:thumbnail url='{System.Security.SecurityElement.Escape(url)}'/>")));

    [Fact]
    public void Unknown_security_source_and_overlong_images_are_ignored()
    {
        Assert.Null(Image(Parse("<media:thumbnail url='https://cdn.webrazzi.com/a.jpg'/>", "cisa-kev")));
        Assert.Null(Image(Parse($"<media:thumbnail url='https://trthaberstatic.cdn.wp.trt.com.tr/{new string('a', 2100)}'/>")));
    }

    [Fact]
    public void Invalid_thumbnail_falls_back_to_enclosure_not_video_or_html()
    {
        Assert.Equal("https://trthaberstatic.cdn.wp.trt.com.tr/photo.jpg", Image(Parse("<media:thumbnail url='https://evil.com/a.jpg'/><media:content type='video/mp4' url='https://trthaberstatic.cdn.wp.trt.com.tr/video.mp4'/><enclosure type='image/jpeg' url='https://trthaberstatic.cdn.wp.trt.com.tr/photo.jpg'/><description><![CDATA[<img src='https://trthaberstatic.cdn.wp.trt.com.tr/html.jpg'>]]></description>")));
    }

    [Fact]
    public void Rss_thumbnail_is_article_specific_and_preferred_to_other_images()
    {
        var a = Parse("<media:content medium='image' url='https://trthaberstatic.cdn.wp.trt.com.tr/large.jpg'/><media:thumbnail url='https://trthaberstatic.cdn.wp.trt.com.tr/one.jpg'/>");
        var b = Parse("<media:thumbnail url='https://trthaberstatic.cdn.wp.trt.com.tr/two.jpg'/>");
        Assert.Equal("https://trthaberstatic.cdn.wp.trt.com.tr/one.jpg", Image(a));
        Assert.Equal("https://trthaberstatic.cdn.wp.trt.com.tr/two.jpg", Image(b));
    }
}
