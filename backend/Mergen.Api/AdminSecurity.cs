using Microsoft.AspNetCore.Identity;
using Microsoft.EntityFrameworkCore;
using Microsoft.Extensions.Options;
using System.Security.Cryptography;
using System.Text;
namespace Mergen.Api;
public sealed class AdminAccount
{
    public string Id {get;set;}="TENGRI";
    public string PasswordHash {get;set;}="";
    public int Failures {get;set;}
    public DateTimeOffset? LockedUntil {get;set;}
}
public sealed class AdminSession
{
    public string TokenHash {get;set;}="";
    public DateTimeOffset CreatedAt {get;set;}
    public DateTimeOffset LastSeenAt {get;set;}
}
public sealed class AdminAudit
{
    public Guid Id {get;set;}=Guid.NewGuid();
    public DateTimeOffset At {get;set;}
    public string Action {get;set;}="";
    public string Target {get;set;}="";
}
public sealed class AdminSecurity(NewsDb db, TimeProvider clock)
{
    // Identity v3 PBKDF2-HMAC-SHA512; exceeds OWASP's 220k SHA512 work factor.
    private static readonly PasswordHasher<AdminAccount> Hasher = new(Options.Create(new PasswordHasherOptions {IterationCount=600_000}));
    internal static readonly SemaphoreSlim Gate = new(1,1);
    public static string Digest(string token)=>Convert.ToHexString(SHA256.HashData(Encoding.UTF8.GetBytes(token)));
    public void Audit(string action,string target="TENGRI")=>db.AdminAudits.Add(new(){At=clock.GetUtcNow(),Action=action,Target=target});
    public async Task ResetAsync(string password)
    {
        if(password.Length<16 || password.Length>128) throw new ArgumentException("Password must contain 16–128 characters.");
        var account=await db.AdminAccounts.SingleOrDefaultAsync() ?? new AdminAccount();
        if(db.Entry(account).State==EntityState.Detached) db.AdminAccounts.Add(account);
        account.PasswordHash=Hasher.HashPassword(account,password); account.Failures=0; account.LockedUntil=null;
        db.AdminSessions.RemoveRange(db.AdminSessions); Audit("local_password_reset"); await db.SaveChangesAsync();
    }
    public async Task<IResult> LoginAsync(AdminLogin input)
    {
        if(!await Gate.WaitAsync(0)) return Results.StatusCode(429);
        try {
            var account=await db.AdminAccounts.SingleOrDefaultAsync();
            if(account is null) return Results.Json(new {error="not_provisioned"},statusCode:503);
            var now=clock.GetUtcNow();
            if(account.LockedUntil > now) return Results.StatusCode(429);
            if(account.LockedUntil is not null) { account.Failures=0; account.LockedUntil=null; }
            // Verify even unknown usernames against the sole account.
            var valid=input.Password is {Length: >0 and <=128} && Hasher.VerifyHashedPassword(account,account.PasswordHash,input.Password)!=PasswordVerificationResult.Failed;
            if(input.Username!="TENGRI" || !valid) {
                account.Failures++;
                if(account.Failures>=5) account.LockedUntil=now.AddMinutes(15);
                Audit("login_failed"); await db.SaveChangesAsync(); return Results.Unauthorized();
            }
            account.Failures=0; account.LockedUntil=null;
            var token=Convert.ToBase64String(RandomNumberGenerator.GetBytes(32));
            db.AdminSessions.RemoveRange(db.AdminSessions);
            db.AdminSessions.Add(new(){TokenHash=Digest(token),CreatedAt=now,LastSeenAt=now});
            Audit("login"); await db.SaveChangesAsync();
            return Results.Ok(new {token,idleMinutes=30,username="TENGRI"});
        } finally { Gate.Release(); }
    }
    public async Task<AdminSession?> AuthenticateAsync(HttpContext context)
    {
        var header=context.Request.Headers.Authorization.ToString();
        if(!header.StartsWith("Bearer ",StringComparison.Ordinal) || header.Length>100) return null;
        var session=await db.AdminSessions.FindAsync(Digest(header[7..]));
        if(session is null) return null;
        var now=clock.GetUtcNow();
        if(now-session.LastSeenAt>=TimeSpan.FromMinutes(30) || now-session.CreatedAt>=TimeSpan.FromHours(8)) {
            db.AdminSessions.Remove(session); Audit("session_expired"); await db.SaveChangesAsync(); return null;
        }
        session.LastSeenAt=now; await db.SaveChangesAsync(); return session;
    }
}
public record AdminLogin(string? Username,string? Password);
