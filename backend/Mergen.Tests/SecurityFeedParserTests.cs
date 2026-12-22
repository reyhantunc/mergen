using Mergen.Api;
using Xunit;
namespace Mergen.Tests;
public class SecurityFeedParserTests
{
    private static readonly DateTimeOffset Now=DateTimeOffset.Parse("2026-10-23T13:00:00Z");
    [Fact]
    public void Github_reviewed_advisory_uses_original_url_and_skips_withdrawn_items()
    {
        const string json="""[{"summary":"Test package vulnerability","description":"Update the test package.","html_url":"https://github.com/advisories/GHSA-2345-6789-abcd","cve_id":"CVE-2026-12345","published_at":"2026-10-22T12:00:00Z","withdrawn_at":null},{"summary":"Withdrawn","html_url":"https://github.com/advisories/GHSA-withdrawn","published_at":"2026-10-22T12:00:00Z","withdrawn_at":"2026-10-23T12:00:00Z"}]""";
        var source=new FeedSource("github","GitHub Advisories","https://api.github.com/advisories","yazilim");
        var a=Assert.Single(SecurityFeedParser.Parse(json,source,Now));
        Assert.Equal("Test package vulnerability",a.Title);
        Assert.Equal("https://github.com/advisories/GHSA-2345-6789-abcd",a.Url);
        Assert.Equal("yazilim",a.CategorySlug);
        Assert.Equal("CVE-2026-12345",a.CveId);
    }
    [Fact]
    public void Cisa_kev_preserves_cve_and_addition_date_with_distinct_source_links()
    {
        const string json="""{"vulnerabilities":[{"cveID":"CVE-2026-12345","vulnerabilityName":"Test Product Vulnerability","dateAdded":"2026-10-22","shortDescription":"Test description.","requiredAction":"Apply updates."},{"cveID":"CVE-2026-12346","vulnerabilityName":"Other Vulnerability","dateAdded":"2026-10-23","shortDescription":"Other description.","requiredAction":"Update."}]}""";
        var source=new FeedSource("cisa","CISA KEV","https://www.cisa.gov/feed","siber-guvenlik");
        var articles=SecurityFeedParser.Parse(json,source,Now);
        Assert.Equal(2,articles.Count);
        Assert.Equal("CVE-2026-12345",articles[0].CveId);
        Assert.Equal("siber-guvenlik",articles[0].CategorySlug);
        Assert.Equal(DateTimeOffset.Parse("2026-10-22T00:00:00Z"),articles[0].PublishedAt);
        Assert.NotEqual(articles[0].Url,articles[1].Url);
        Assert.Contains("CVE-2026-12345",articles[0].Url);
    }
}
