using Microsoft.EntityFrameworkCore;
using Npgsql;
namespace Mergen.Api;
public sealed class ArticleWriter(NewsDb db)
{
    internal NewsDb Database => db;
    public async Task<int> StoreAsync(IEnumerable<Article> articles, CancellationToken ct = default)
    {
        var inserted = 0;
        foreach (var article in articles.DistinctBy(a => a.Url))
        {
            if (await db.Articles.SingleOrDefaultAsync(a => a.Url == article.Url, ct) is { } existing)
            {
                // Missing feed metadata must not erase a previously collected image.
                if (article.ImageUrl is not null && existing.ImageUrl != article.ImageUrl)
                {
                    existing.ImageUrl = article.ImageUrl;
                    await db.SaveChangesAsync(ct);
                }
                continue;
            }
            db.Articles.Add(article);
            try
            {
                await db.SaveChangesAsync(ct);
                inserted++;
            }
            catch (DbUpdateException ex) when (ex.InnerException is PostgresException { SqlState: PostgresErrorCodes.UniqueViolation })
            {
                db.Entry(article).State = EntityState.Detached;
            }
        }
        return inserted;
    }
}
