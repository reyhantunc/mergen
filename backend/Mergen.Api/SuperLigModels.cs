namespace Mergen.Api;

public sealed record SuperLigStanding(int Position, string Team, int Played, int Won, int Drawn,
    int Lost, int GoalsFor, int GoalsAgainst, int GoalDifference, int Points);
public sealed record SuperLigMatch(string Id, DateTimeOffset? Date, string HomeTeam, string AwayTeam,
    int? HomeScore, int? AwayScore, string Status, string SourceUrl);
public sealed record SuperLigSnapshot(string SourceName, string SourceUrl, string Season, string RoundLabel,
    DateTimeOffset FetchedAt, bool Stale, IReadOnlyList<SuperLigStanding> Standings, IReadOnlyList<SuperLigMatch> Matches);
