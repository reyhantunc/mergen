using Mergen.Api;
using Xunit;
namespace Mergen.Tests;

public class SuperLigParserTests
{
    internal const string Url = "https://www.tff.org/default.aspx?pageID=198";
    internal static readonly DateTimeOffset Now = new(2026, 10, 28, 12, 0, 0, TimeSpan.Zero);
    // Deliberately synthetic test fixtures; never included in the production assembly.
    internal static string Fixture(string score1 = "", string score2 = "", string day = "30.10.2026", string time = "20:00") => $$"""
        <div class="moduleTitle">Trendyol Süper Lig 2026-2027 Sezonu Fikstürü</div>
        <div class="haftaninMaclariModul"><a class="aspNetDisabled TRcolor"><span>10.Hafta</span></a>
        <table><tr class="haftaninMaclariTr">
        <td class="haftaninMaclariTarih"><span id="x_lblTarih">{{day}}</span><span id="x_lblSaat">{{time}}</span></td>
        <td class="haftaninMaclariEv">ŞİŞLİ &amp; ÜSKÜDAR</td>
        <td class="haftaninMaclariSkor"><a href="Default.aspx?pageId=29&amp;macId=123"><span id="x_Label5">{{score1}}</span>-<span id="x_Label6">{{score2}}</span></a></td>
        <td class="haftaninMaclariDeplasman">ÇIĞLI FK</td></tr></table></div>
        <div class="moduleTitle">Trendyol Süper Lig 2026-2027 Sezonu Puan Cetveli</div>
        <table class="s-table"><tr><td></td><td>O</td><td>G</td><td>B</td><td>M</td><td>A</td><td>Y</td><td>AV</td><td>P</td></tr>
        <tr><td><a>2.ŞİŞLİ &amp; ÜSKÜDAR</a></td><td>9</td><td>4</td><td>3</td><td>2</td><td>13</td><td>12</td><td>1</td><td>12</td></tr>
        <tr><td>1.ÇIĞLI FK</td><td>9</td><td>3</td><td>3</td><td>3</td><td>9</td><td>12</td><td>-3</td><td>12</td></tr></table>
        """;

    [Fact]
    public void Parses_published_order_points_turkish_text_and_module_metadata()
    {
        var result = SuperLigParser.Parse(Fixture(), Url, Now);
        Assert.Equal("TFF", result.SourceName);
        Assert.Equal(Url, result.SourceUrl);
        Assert.Equal("2026-2027", result.Season);
        Assert.Equal("10.Hafta", result.RoundLabel);
        Assert.Equal(Now, result.FetchedAt);
        Assert.False(result.Stale);
        Assert.Equal(new[] { 2, 1 }, result.Standings.Select(x => x.Position));
        Assert.Equal("ŞİŞLİ & ÜSKÜDAR", result.Standings[0].Team);
        Assert.Equal(12, result.Standings[0].Points); // not wins*3+draws
        Assert.Equal(-3, result.Standings[1].GoalDifference);
        var match = Assert.Single(result.Matches);
        Assert.Equal("123", match.Id);
        Assert.Equal("https://www.tff.org/Default.aspx?pageId=29&macId=123", match.SourceUrl);
        Assert.Equal(new DateTimeOffset(2026,10,30,20,0,0,TimeSpan.FromHours(3)), match.Date);
        Assert.Null(match.HomeScore);
        Assert.Null(match.AwayScore);
        Assert.Equal("scheduled", match.Status);
    }

    [Fact]
    public void Parses_zero_scores_and_deduplicates_identical_fixtures()
    {
        var html = Fixture("0", "2");
        var row = System.Text.RegularExpressions.Regex.Match(html, "<tr class=\"haftaninMaclariTr\">.*?</tr>", System.Text.RegularExpressions.RegexOptions.Singleline).Value;
        html = html.Replace("</table></div>", row + "</table></div>");
        var match = Assert.Single(SuperLigParser.Parse(html, Url, Now).Matches);
        Assert.Equal(0, match.HomeScore);
        Assert.Equal(2, match.AwayScore);
        Assert.Equal("scoreAvailable", match.Status);
    }
    [Fact]
    public void Missing_kickoff_is_unknown_and_partial_scores_are_rejected()
    {
        var match = Assert.Single(SuperLigParser.Parse(Fixture(day:"",time:""),Url,Now).Matches);
        Assert.Null(match.Date);
        Assert.Equal("timeUnknown",match.Status);
        Assert.Throws<InvalidDataException>(()=>SuperLigParser.Parse(Fixture("1",""),Url,Now));
    }
    [Fact]
    public void Rejects_duplicate_teams_and_non_tff_markup()
    {
        Assert.Throws<InvalidDataException>(()=>SuperLigParser.Parse(Fixture().Replace("1.ÇIĞLI FK","1.ŞİŞLİ &amp; ÜSKÜDAR"),Url,Now));
        Assert.Throws<InvalidDataException>(()=>SuperLigParser.Parse("<html>unavailable</html>",Url,Now));
    }

    [Fact]
    public void Tff_parser_is_available()
    {
        Assert.NotNull(typeof(Program).Assembly.GetType("Mergen.Api.SuperLigParser"));
    }
}
