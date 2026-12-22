using Microsoft.EntityFrameworkCore;
namespace Mergen.Api;
public record CollectionResult(string SourceId, int Parsed, int Inserted);
public sealed class FeedCollector(HttpClient http, ArticleWriter writer)
{
    public async Task<CollectionResult> CollectAsync(FeedSource source, CancellationToken ct = default)
    {
        var db=writer.Database;
        var state=await db.SourceStates.FindAsync([source.Id],ct);
        if(state is null) {state=new(){Id=source.Id}; db.SourceStates.Add(state);}
        if(state.Paused || !source.Enabled) return new CollectionResult(source.Id,0,0);
        var run=new CollectionRun {SourceId=source.Id,StartedAt=DateTimeOffset.UtcNow};
        state.LastAttemptAt=run.StartedAt; db.CollectionRuns.Add(run); await db.SaveChangesAsync(ct);
        try {
            var xml = await http.GetStringAsync(source.Url, ct);
            var items = source.Kind == "security-json"
                ? SecurityFeedParser.Parse(xml, source, DateTimeOffset.UtcNow)
                : FeedParser.Parse(xml, source, DateTimeOffset.UtcNow);
            var inserted = await writer.StoreAsync(items, ct);
            run.Status="success"; run.FinishedAt=DateTimeOffset.UtcNow; run.Parsed=items.Count; run.Inserted=inserted;
            state.LastSuccessAt=run.FinishedAt; state.ConsecutiveFailures=0; state.LastError=null;
            foreach(var error in await db.SourceErrors.Where(e=>e.SourceId==source.Id && e.ResolvedAt==null).ToListAsync(ct)) error.ResolvedAt=run.FinishedAt;
            await db.SaveChangesAsync(ct);
            return new CollectionResult(source.Id, items.Count, inserted);
        } catch(Exception ex) {
            // Only an exception category is persisted: never payloads, secrets or arbitrary exception messages.
            run.Status=ct.IsCancellationRequested?"cancelled":"failed"; run.FinishedAt=DateTimeOffset.UtcNow; run.Error=ex.GetType().Name;
            state.ConsecutiveFailures++; state.LastError=run.Error;
            db.SourceErrors.Add(new(){SourceId=source.Id,RunId=run.Id,At=run.FinishedAt.Value,Error=run.Error});
            // A cancelled collection still has a durable terminal state.
            await db.SaveChangesAsync(CancellationToken.None);
            throw;
        }
    }
}
