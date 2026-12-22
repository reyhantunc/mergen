using Microsoft.EntityFrameworkCore;
namespace Mergen.Api;

public sealed class Article
{
    public bool Hidden { get; set; }
    public Guid Id { get; set; } = Guid.NewGuid();
    public string Title { get; set; } = "";
    public string Summary { get; set; } = "";
    public string Url { get; set; } = "";
    public string SourceName { get; set; } = "";
    public string CategorySlug { get; set; } = "gundem";
    public DateTimeOffset PublishedAt { get; set; }
    public DateTimeOffset IngestedAt { get; set; } = DateTimeOffset.UtcNow;
    public string? CveId { get; set; }
    public string? ImageUrl { get; set; }
}
public sealed class NewsDb(DbContextOptions<NewsDb> options) : DbContext(options)
{
    public DbSet<SourceError> SourceErrors => Set<SourceError>();
    public DbSet<SourceState> SourceStates => Set<SourceState>();
    public DbSet<CollectionRun> CollectionRuns => Set<CollectionRun>();
    public DbSet<AdminAccount> AdminAccounts => Set<AdminAccount>();
    public DbSet<AdminSession> AdminSessions => Set<AdminSession>();
    public DbSet<AdminAudit> AdminAudits => Set<AdminAudit>();
    public DbSet<Article> Articles => Set<Article>();
    protected override void OnModelCreating(ModelBuilder b)
    {
        b.Entity<AdminSession>().HasKey(x=>x.TokenHash);
        b.Entity<AdminSession>().Property(x=>x.TokenHash).HasMaxLength(64);
        b.Entity<AdminAccount>().Property(x=>x.Id).HasMaxLength(20);
        b.Entity<AdminAccount>().Property(x=>x.PasswordHash).HasMaxLength(512);
        b.Entity<AdminAudit>().Property(x=>x.Action).HasMaxLength(64);
        b.Entity<AdminAudit>().Property(x=>x.Target).HasMaxLength(150);
        var a = b.Entity<Article>();
        a.HasKey(x => x.Id);
        a.Property(x => x.Title).HasMaxLength(500);
        a.Property(x => x.Summary).HasMaxLength(1000);
        a.Property(x => x.Url).HasMaxLength(2048);
        a.Property(x => x.ImageUrl).HasMaxLength(2048);
        a.Property(x => x.SourceName).HasMaxLength(150);
        a.Property(x => x.CategorySlug).HasMaxLength(50);
        a.Property(x => x.CveId).HasMaxLength(40);
        a.HasIndex(x => x.Url).IsUnique();
        a.HasIndex(x => new { x.CategorySlug, x.PublishedAt });
        a.HasIndex(x => x.PublishedAt);
    }
}
public record ArticleDto(Guid Id, string Title, string Summary, string Url,
    string SourceName, string CategorySlug, string CategoryName,
    DateTimeOffset PublishedAt, DateTimeOffset IngestedAt, string? CveId, string? ImageUrl = null,
    string OriginalLanguage = "tr", ArticleTranslation? Translation = null);
public record ArticleTranslation(string Status, string Language = "tr", string? Title = null,
    string? Summary = null, string? Engine = null, string? Error = null);
public record ArticlePage(IReadOnlyList<ArticleDto> Items, int Total, int Page, int PageSize);
