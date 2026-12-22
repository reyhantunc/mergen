using Microsoft.EntityFrameworkCore;
namespace Mergen.Api;
public static class ArticleEndpoints
{
    public static void MapArticles(this WebApplication app)
    {
        app.MapGet("/api/articles/{id:guid}", async (Guid id, NewsDb db, TranslationService translations, CancellationToken ct) =>
            await db.Articles.AsNoTracking().Where(a=>!a.Hidden).SingleOrDefaultAsync(a => a.Id == id, ct) is { } article
                ? Results.Ok((await translations.EnrichAsync([ToDto(article)],ct))[0]) : Results.NotFound());
        app.MapGet("/api/articles", async (NewsDb db, TranslationService translations, int? page, int? pageSize, string? category, string? q, CancellationToken ct) => {
            var number = page ?? 1;
            var size = pageSize ?? 20;
            if (number < 1 || number > 100000 || size < 1 || size > 100 || (q?.Length ?? 0) > 200)
                return Results.BadRequest(new { error = "Geçersiz sayfa veya arama parametresi." });
            if (!string.IsNullOrWhiteSpace(category) && !Categories.All.Any(c => c.Slug == category))
                return Results.BadRequest(new { error = "Bilinmeyen kategori." });
            var query = db.Articles.AsNoTracking().Where(a=>!a.Hidden);
            if (!string.IsNullOrWhiteSpace(category)) query = query.Where(a => a.CategorySlug == category);
            if (!string.IsNullOrWhiteSpace(q))
            {
                var term = q.Trim().ToLower();
                query = query.Where(a => a.Title.ToLower().Contains(term) || a.Summary.ToLower().Contains(term));
            }
            var total = await query.CountAsync(ct);
            var rows = await query.OrderByDescending(x => x.PublishedAt).ThenBy(x => x.Id)
                .Skip((number - 1) * size).Take(size).ToListAsync(ct);
            return Results.Ok(new ArticlePage(await translations.EnrichAsync(rows.Select(ToDto).ToArray(),ct), total, number, size));
        });
    }
    public static ArticleDto ToDto(Article a) => new(a.Id,a.Title,a.Summary,a.Url,a.SourceName,
        a.CategorySlug, Categories.All.FirstOrDefault(c=>c.Slug==a.CategorySlug)?.Name ?? a.CategorySlug,
        a.PublishedAt,a.IngestedAt,a.CveId,a.ImageUrl,
        a.SourceName is "CISA KEV" or "GitHub Security Advisories" ? "en" : "tr",
        new ArticleTranslation(a.SourceName is "CISA KEV" or "GitHub Security Advisories" ? "unavailable" : "not_required"));
}