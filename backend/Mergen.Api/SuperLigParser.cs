using System.Globalization;
using System.Net;
using System.Text.RegularExpressions;

namespace Mergen.Api;

// Bounded, source-specific parsing; no scripts or remote resources are executed.
public static class SuperLigParser
{
    private static readonly TimeSpan RegexTimeout = TimeSpan.FromSeconds(1);
    private static MatchCollection Find(string value, string pattern) => Regex.Matches(value, pattern,
        RegexOptions.IgnoreCase | RegexOptions.Singleline | RegexOptions.CultureInvariant, RegexTimeout);
    private static string Text(string value) => Regex.Replace(WebUtility.HtmlDecode(
        Regex.Replace(value, "<[^>]*>", " ", RegexOptions.Singleline, RegexTimeout)), @"\s+", " ",
        RegexOptions.None, RegexTimeout).Trim();
    private static string Element(string html, string tag, string css)
    {
        var pattern = $"<{tag}\\b[^>]*class\\s*=\\s*[\"'][^\"']*\\b{css}\\b[^\"']*[\"'][^>]*>(.*?)</{tag}\\s*>";
        var matches = Find(html, pattern);
        return matches.Count > 0 ? matches[0].Groups[1].Value : throw Invalid("Missing " + css);
    }
    private static InvalidDataException Invalid(string message) => new("Invalid TFF page: " + message);
    private static int Number(string value) => int.TryParse(Text(value), NumberStyles.AllowLeadingSign,
        CultureInfo.InvariantCulture, out var n) ? n : throw Invalid("Invalid number");
    private static string Span(string html, string suffix)
    {
        var matches = Find(html, $"<span\\b[^>]*id=[\"'][^\"']*_{suffix}[\"'][^>]*>(.*?)</span\\s*>");
        return matches.Count == 1 ? Text(matches[0].Groups[1].Value) : throw Invalid("Missing " + suffix);
    }

    public static SuperLigSnapshot Parse(string html, string sourceUrl, DateTimeOffset fetchedAt)
    {
        if (html.Length > 3_000_000) throw Invalid("Page too large");
        var titles = Find(html, "<div\\b[^>]*class=[\"']moduleTitle[\"'][^>]*>(.*?)</div\\s*>");
        var fixtureTitle = titles.Cast<Match>().FirstOrDefault(m => Text(m.Groups[1].Value).Contains("Sezonu Fikstürü", StringComparison.Ordinal));
        if (fixtureTitle is null) throw Invalid("Missing fixture title");
        var title = Text(fixtureTitle.Groups[1].Value);
        var seasonMatch = Find(title, @"\b(20\d{2}-20\d{2})\b");
        if (seasonMatch.Count != 1 || !title.Contains("Süper Lig", StringComparison.Ordinal)) throw Invalid("Missing season");
        var season = seasonMatch[0].Value;
        var nextTitle = titles.Cast<Match>().FirstOrDefault(m => m.Index > fixtureTitle.Index);
        var start = fixtureTitle.Index + fixtureTitle.Length;
        var module = html[start..(nextTitle?.Index ?? html.Length)];
        var round = Text(Element(module, "a", "TRcolor"));
        if (Find(round, @"^\d{1,2}\.\s*Hafta$").Count != 1) throw Invalid("Missing round");
        var table = Element(html, "table", "s-table");
        var standings = new List<SuperLigStanding>();
        foreach (Match row in Find(table, @"<tr\b[^>]*>(.*?)</tr\s*>"))
        {
            var cells = Find(row.Groups[1].Value, @"<td\b[^>]*>(.*?)</td\s*>").Cast<Match>().Select(m => m.Groups[1].Value).ToArray();
            if (cells.Length != 9) throw Invalid("Invalid standings row");
            if (standings.Count == 0 && Text(cells[1]) == "O" && Text(cells[8]) == "P") continue;
            var teamMatch = Find(Text(cells[0]), @"^(\d{1,2})\.\s*(.+)$");
            if (teamMatch.Count != 1) throw Invalid("Invalid team/rank");
            var rank = Number(teamMatch[0].Groups[1].Value);
            var team = teamMatch[0].Groups[2].Value.Trim();
            standings.Add(new(rank, team, Number(cells[1]), Number(cells[2]), Number(cells[3]),
                Number(cells[4]), Number(cells[5]), Number(cells[6]), Number(cells[7]), Number(cells[8])));
        }
        if (standings.Count == 0 || standings.Count > 40) throw Invalid("Empty/oversized standings");
        if (standings.Any(s => s.Position < 1) || standings.Select(s => s.Position).Distinct().Count() != standings.Count ||
            standings.Select(s => s.Team).Distinct(StringComparer.OrdinalIgnoreCase).Count() != standings.Count)
            throw Invalid("Duplicate team/rank");
        var matches = new List<SuperLigMatch>();
        foreach (Match row in Find(module, "<tr\\b[^>]*class=[\"']haftaninMaclariTr[\"'][^>]*>(.*?)</tr\\s*>"))
        {
            var body = row.Groups[1].Value;
            var home = Text(Element(body, "td", "haftaninMaclariEv"));
            var away = Text(Element(body, "td", "haftaninMaclariDeplasman"));
            if (home.Length == 0 || away.Length == 0) throw Invalid("Empty match team");
            var score = Element(body, "td", "haftaninMaclariSkor");
            var ids = Find(WebUtility.HtmlDecode(score), @"href=[""']Default\.aspx\?pageId=29&macId=(\d+)[""']");
            if (ids.Count != 1) throw Invalid("Invalid match id");
            var id = ids[0].Groups[1].Value;
            var dateCell = Element(body, "td", "haftaninMaclariTarih");
            var day = Span(dateCell, "lblTarih");
            var time = Span(dateCell, "lblSaat");
            DateTimeOffset? date = null;
            if (day.Length > 0 && time.Length > 0)
            {
                if (!DateTime.TryParseExact(day + " " + time, "dd.MM.yyyy HH:mm", CultureInfo.InvariantCulture,
                    DateTimeStyles.None, out var local)) throw Invalid("Invalid match time");
                date = new DateTimeOffset(local, TimeSpan.FromHours(3));
            }
            var homeText = Span(score, "Label5");
            var awayText = Span(score, "Label6");
            int? homeScore = homeText.Length == 0 ? null : Number(homeText);
            int? awayScore = awayText.Length == 0 ? null : Number(awayText);
            if ((homeScore is null) != (awayScore is null) || homeScore < 0 || awayScore < 0)
                throw Invalid("Partial/negative score");
            var status = homeScore is not null ? "scoreAvailable" : date is not null ? "scheduled" : "timeUnknown";
            var match = new SuperLigMatch(id, date, home, away, homeScore, awayScore, status,
                "https://www.tff.org/Default.aspx?pageId=29&macId=" + id);
            var previous = matches.FirstOrDefault(m => m.Id == id);
            if (previous is null) matches.Add(match);
            else if (previous != match) throw Invalid("Conflicting duplicate match");
            if (matches.Count > 60) throw Invalid("Oversized fixtures");
        }
        if (matches.Count == 0) throw Invalid("Empty fixtures");
        return new("TFF", sourceUrl, season, round, fetchedAt.ToUniversalTime(), false, standings.AsReadOnly(), matches.AsReadOnly());
    }
}
