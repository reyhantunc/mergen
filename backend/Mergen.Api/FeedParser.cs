using System.Globalization;
using System.Net;
using System.Text.RegularExpressions;
using System.Xml;
using System.Xml.Linq;
namespace Mergen.Api;
public sealed record FeedSource(string Id, string Name, string Url, string CategorySlug, bool Enabled = true, string Kind = "rss");
public static class FeedParser
{
    public static IReadOnlyList<Article> Parse(string xml, FeedSource source, DateTimeOffset now)
    {
        var settings = new XmlReaderSettings { DtdProcessing = DtdProcessing.Prohibit, XmlResolver = null, MaxCharactersInDocument = 3_000_000 };
        using var reader = XmlReader.Create(new StringReader(xml), settings);
        var document = XDocument.Load(reader);
        var articles = new List<Article>();
        foreach (var item in document.Descendants().Where(e => e.Name.LocalName is "item" or "entry"))
        {
            string Value(string name) => item.Elements().FirstOrDefault(e => e.Name.LocalName == name)?.Value ?? "";
            var title = Plain(Value("title"), 500);
            var link = item.Elements().FirstOrDefault(e => e.Name.LocalName == "link" && ((string?)e.Attribute("rel") is null or "alternate"));
            var url = ((string?)link?.Attribute("href") ?? link?.Value ?? "").Trim();
            var dateText = Value("pubDate");
            if (dateText.Length == 0) dateText = Value("published");
            if (dateText.Length == 0) dateText = Value("updated");
            if (title.Length == 0 || !Uri.TryCreate(url, UriKind.Absolute, out var uri)
                || (uri.Scheme != "https" && uri.Scheme != "http") || uri.UserInfo.Length > 0 || uri.AbsoluteUri.Length > 2048
                || !DateTimeOffset.TryParse(dateText, CultureInfo.InvariantCulture, DateTimeStyles.AssumeUniversal, out var date)
                || date > now.AddMinutes(10)) continue;
            articles.Add(new Article {
                Title = title, Summary = Plain(Value("description") is { Length: > 0 } description ? description : Value("summary"), 1000),
                Url = uri.AbsoluteUri, SourceName = source.Name, CategorySlug = source.CategorySlug,
                PublishedAt = date.ToUniversalTime(), IngestedAt = now,
                ImageUrl = Image(item, source.Id)
            });
        }
        return articles;
    }
    private static string? Image(XElement item, string sourceId)
    {
        XNamespace media = "http://search.yahoo.com/mrss/";
        bool IsImage(XElement e) => ((string?)e.Attribute("type"))?.StartsWith("image/", StringComparison.OrdinalIgnoreCase) == true
            || (string?)e.Attribute("medium") == "image";
        var candidates = item.Descendants(media + "thumbnail").Select(e => (string?)e.Attribute("url"))
            .Concat(item.Descendants(media + "content").Where(IsImage).Select(e => (string?)e.Attribute("url")))
            .Concat(item.Elements().Where(e => (e.Name.LocalName == "enclosure" ||
                (e.Name.LocalName == "link" && (string?)e.Attribute("rel") == "enclosure")) && IsImage(e))
                .Select(e => (string?)e.Attribute("url") ?? (string?)e.Attribute("href")))
            .Concat(item.Elements().Where(e => e.Name.LocalName == "image")
                .Select(e => (string?)e.Attribute("url") ?? e.Elements().FirstOrDefault(c => c.Name.LocalName == "url")?.Value ?? e.Value));
        foreach (var value in candidates)
            if (FeedImageUrl.Validate(value, sourceId) is { } valid) return valid;
        foreach (var content in item.Elements().Where(e => e.Name.LocalName is "description" or "content" or "summary" or "encoded"))
        {
            var html = content.HasElements ? string.Concat(content.Nodes()) : WebUtility.HtmlDecode(content.Value);
            foreach (Match match in Regex.Matches(html, "<img\\b[^>]*?\\bsrc\\s*=\\s*(?:\"([^\"]*)\"|'([^']*)'|([^\\s>]+))",
                RegexOptions.IgnoreCase, TimeSpan.FromSeconds(1)))
            {
                var value = match.Groups[1].Success ? match.Groups[1].Value : match.Groups[2].Success ? match.Groups[2].Value : match.Groups[3].Value;
                if (FeedImageUrl.Validate(value, sourceId) is { } valid) return valid;
            }
        }
        return null;
    }
    internal static string Plain(string html, int maxLength)
    {
        var text = Regex.Replace(html, @"<(script|style)\b[^>]*>.*?</\1>", " ", RegexOptions.IgnoreCase | RegexOptions.Singleline, TimeSpan.FromSeconds(1));
        text = Regex.Replace(text, "<[^>]*>", " ", RegexOptions.None, TimeSpan.FromSeconds(1));
        text = Regex.Replace(WebUtility.HtmlDecode(text), @"\s+", " ").Trim();
        return text.Length <= maxLength ? text : text[..maxLength];
    }
}
