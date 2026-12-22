using System.Globalization;
using System.Text.Json;
using System.Text.RegularExpressions;
namespace Mergen.Api;
public static class SecurityFeedParser
{
    public static IReadOnlyList<Article> Parse(string json, FeedSource source, DateTimeOffset now)
    {
        using var document=JsonDocument.Parse(json);
        var articles=new List<Article>();
        if (document.RootElement.ValueKind == JsonValueKind.Array)
        {
            foreach (var item in document.RootElement.EnumerateArray())
            {
                if (Text(item,"withdrawn_at").Length > 0) continue;
                var title=FeedParser.Plain(Text(item,"summary"),500);
                if (title.Length==0 || !Uri.TryCreate(Text(item,"html_url"),UriKind.Absolute,out var url)
                    || url.Scheme!="https" || url.Host!="github.com" || !url.AbsolutePath.StartsWith("/advisories/",StringComparison.Ordinal)
                    || !DateTimeOffset.TryParse(Text(item,"published_at"),CultureInfo.InvariantCulture,DateTimeStyles.AssumeUniversal|DateTimeStyles.AdjustToUniversal,out var date)
                    || date>now.AddMinutes(10)) continue;
                articles.Add(new Article {
                    Title=title,Summary=FeedParser.Plain(Text(item,"description"),1000),Url=url.AbsoluteUri,
                    SourceName=source.Name,CategorySlug=source.CategorySlug,
                    CveId=Text(item,"cve_id") is { Length: > 0 } cve ? cve : null,
                    PublishedAt=date,IngestedAt=now
                });
            }
            return articles.Take(100).ToArray();
        }
        foreach(var item in document.RootElement.GetProperty("vulnerabilities").EnumerateArray())
        {
            var cve=Text(item,"cveID");
            if(!Regex.IsMatch(cve,@"^CVE-\d{4}-\d{4,}$")) continue;
            if(!DateTimeOffset.TryParse(Text(item,"dateAdded"),CultureInfo.InvariantCulture,DateTimeStyles.AssumeUniversal|DateTimeStyles.AdjustToUniversal,out var date)
                || date>now.AddMinutes(10) || date<now.AddDays(-30)) continue;
            articles.Add(new Article {
                Title=FeedParser.Plain(cve+" — "+Text(item,"vulnerabilityName"),500),
                Summary=FeedParser.Plain(Text(item,"shortDescription")+" "+Text(item,"requiredAction"),1000),
                Url="https://www.cisa.gov/known-exploited-vulnerabilities-catalog?search_api_fulltext="+Uri.EscapeDataString(cve),
                SourceName=source.Name,CategorySlug=source.CategorySlug,CveId=cve,
                PublishedAt=date,IngestedAt=now
            });
        }
        return articles.Take(100).ToArray();
    }
    private static string Text(JsonElement element,string name) =>
        element.TryGetProperty(name,out var value) && value.ValueKind==JsonValueKind.String ? value.GetString() ?? "" : "";
}
