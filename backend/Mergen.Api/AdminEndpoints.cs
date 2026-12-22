using Microsoft.EntityFrameworkCore;
namespace Mergen.Api;
public record Visibility(bool Hidden);
public record SourcePause(bool Paused);
public static class AdminEndpoints
{
    public static void MapAdmin(this WebApplication app)
    {
        app.MapPost("/api/admin/login", (AdminLogin input, AdminSecurity security)=>security.LoginAsync(input));
        var group=app.MapGroup("/api/admin");
        group.AddEndpointFilter(async (context,next)=> {
            var http=context.HttpContext;
            http.Response.Headers.CacheControl="no-store";
            var security=http.RequestServices.GetRequiredService<AdminSecurity>();
            if(await security.AuthenticateAsync(http) is not {} session) return Results.Unauthorized();
            http.Items["admin-session"]=session;
            return await next(context);
        });
        group.MapPost("/logout", async (HttpContext http,NewsDb db,AdminSecurity security)=> {
            db.AdminSessions.Remove((AdminSession)http.Items["admin-session"]!);
            security.Audit("logout"); await db.SaveChangesAsync(); return Results.NoContent();
        });
        group.MapPost("/sources/{id}/pause",async (string id,SourcePause input,NewsDb db,AdminSecurity security,IConfiguration config)=> {
            var state=await db.SourceStates.FindAsync(id);
            if(state is null) {
                if(!(config.GetSection("Sources").Get<FeedSource[]>()??[]).Any(s=>s.Id==id)) return Results.NotFound();
                state=new(){Id=id}; db.SourceStates.Add(state);
            }
            if(state.Paused!=input.Paused) {state.Paused=input.Paused; security.Audit(input.Paused?"source_paused":"source_resumed",id); await db.SaveChangesAsync();}
            return Results.NoContent();
        });
        group.MapGet("/dashboard",async (NewsDb db,IConfiguration config,TimeProvider clock)=> {
            var states=await db.SourceStates.AsNoTracking().ToListAsync();
            var configured=config.GetSection("Sources").Get<FeedSource[]>()??[];
            var sources=configured.Select(source=> {
                var state=states.FirstOrDefault(s=>s.Id==source.Id)??new SourceState{Id=source.Id};
                var stale=source.Enabled && !state.Paused && (state.LastSuccessAt is null || clock.GetUtcNow()-state.LastSuccessAt>TimeSpan.FromHours(1));
                return new {source.Id,source.Name,source.Enabled,state.Paused,state.LastAttemptAt,state.LastSuccessAt,state.ConsecutiveFailures,state.LastError,stale};
            });
            var alerts=await db.SourceErrors.AsNoTracking().Where(e=>e.ResolvedAt==null && e.AcknowledgedAt==null).OrderByDescending(e=>e.At).Take(100).ToListAsync();
            return Results.Ok(new{sources,alerts,openErrorCount=await db.SourceErrors.CountAsync(e=>e.ResolvedAt==null),alertCount=await db.SourceErrors.CountAsync(e=>e.ResolvedAt==null&&e.AcknowledgedAt==null),notification="admin_panel_only"});
        });
        group.MapGet("/sources/{id}/history",async (string id,int? page,NewsDb db)=> {
            var number=page??1; if(number<1 || number>100000) return Results.BadRequest();
            var query=db.CollectionRuns.AsNoTracking().Where(r=>r.SourceId==id);
            return Results.Ok(new{items=await query.OrderByDescending(r=>r.StartedAt).Skip((number-1)*50).Take(50).ToListAsync(),total=await query.CountAsync(),page=number,pageSize=50});
        });
        group.MapGet("/errors",async (bool? includeResolved,int? page,NewsDb db)=> {
            var number=page??1; if(number<1 || number>100000) return Results.BadRequest();
            var query=db.SourceErrors.AsNoTracking(); if(includeResolved!=true) query=query.Where(e=>e.ResolvedAt==null);
            return Results.Ok(new{items=await query.OrderByDescending(e=>e.At).Skip((number-1)*50).Take(50).ToListAsync(),total=await query.CountAsync(),page=number,pageSize=50});
        });
        group.MapPost("/errors/{id:guid}/acknowledge",async (Guid id,NewsDb db,AdminSecurity security,TimeProvider clock)=> {
            var error=await db.SourceErrors.FindAsync(id); if(error is null) return Results.NotFound();
            if(error.AcknowledgedAt is null) {error.AcknowledgedAt=clock.GetUtcNow(); security.Audit("error_acknowledged",id.ToString()); await db.SaveChangesAsync();}
            return Results.NoContent();
        });
        group.MapGet("/articles",async (NewsDb db,int? page,bool? hidden,string? q)=> {
            var number=page??1;
            if(number<1 || number>100000 || (q?.Length??0)>200) return Results.BadRequest();
            var query=db.Articles.AsNoTracking();
            if(hidden is not null) query=query.Where(a=>a.Hidden==hidden);
            if(!string.IsNullOrWhiteSpace(q)) query=query.Where(a=>a.Title.ToLower().Contains(q.Trim().ToLower()));
            var total=await query.CountAsync();
            var items=await query.OrderByDescending(a=>a.PublishedAt).ThenBy(a=>a.Id).Skip((number-1)*20).Take(20)
                .Select(a=>new{a.Id,a.Title,a.SourceName,a.Hidden,a.PublishedAt}).ToListAsync();
            return Results.Ok(new {items,total,page=number,pageSize=20});
        });
        group.MapPost("/articles/{id:guid}/visibility",async (Guid id,Visibility input,NewsDb db,AdminSecurity security)=> {
            var article=await db.Articles.FindAsync(id); if(article is null) return Results.NotFound();
            if(article.Hidden!=input.Hidden) {
                article.Hidden=input.Hidden; security.Audit(input.Hidden?"article_hidden":"article_published",id.ToString()); await db.SaveChangesAsync();
            }
            return Results.NoContent();
        });
        group.MapGet("/audit",async (NewsDb db,int? page)=> {
            var number=page??1; if(number<1 || number>100000) return Results.BadRequest();
            return Results.Ok(new{items=await db.AdminAudits.AsNoTracking().OrderByDescending(a=>a.At).ThenBy(a=>a.Id).Skip((number-1)*50).Take(50).ToListAsync(),total=await db.AdminAudits.CountAsync(),page=number,pageSize=50});
        });
    }
}
