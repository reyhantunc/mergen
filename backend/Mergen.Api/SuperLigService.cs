using System.Globalization;
using System.Text;

namespace Mergen.Api;

/// Bounded process-local cache: one slot for default and each validated week.
public sealed class SuperLigService : IDisposable
{
    private sealed class Slot {
        public SuperLigSnapshot? Value;
        public DateTimeOffset Attempted;
        public Exception? Failure;
    }
    private readonly HttpClient _http;
    private readonly TimeProvider _clock;
    private readonly SemaphoreSlim _gate = new(1, 1);
    private readonly Slot[] _slots = Enumerable.Range(0, 61).Select(_ => new Slot()).ToArray();
    public SuperLigService(HttpClient http, TimeProvider clock) {
        _http = http; _clock = clock;
        _http.MaxResponseContentBufferSize = 3_000_000;
        Encoding.RegisterProvider(CodePagesEncodingProvider.Instance);
    }
    public async Task<SuperLigSnapshot> GetAsync(int? week = null, CancellationToken ct = default) {
        if (week is < 1 or > 60) throw new ArgumentOutOfRangeException(nameof(week));
        await _gate.WaitAsync(ct);
        try {
            var slot = _slots[week ?? 0];
            var now = _clock.GetUtcNow();
            bool usable = slot.Value is not null && now - slot.Value.FetchedAt <= TimeSpan.FromHours(24);
            if (slot.Value is not null && now - slot.Value.FetchedAt < TimeSpan.FromMinutes(5)) return slot.Value;
            if (slot.Failure is not null && now - slot.Attempted < TimeSpan.FromSeconds(30)) {
                if (usable) return slot.Value! with { Stale = true };
                throw slot.Failure;
            }
            slot.Attempted = now;
            try {
                var url = "https://www.tff.org/default.aspx?pageID=198" + (week.HasValue ? "&hafta=" + week.Value.ToString(CultureInfo.InvariantCulture) : "");
                using var response = await _http.GetAsync(url, ct);
                response.EnsureSuccessStatusCode();
                var bytes = await response.Content.ReadAsByteArrayAsync(ct);
                if (bytes.Length > 3_000_000) throw new InvalidDataException("TFF response too large.");
                var charset = response.Content.Headers.ContentType?.CharSet?.Trim('"') ?? "windows-1254";
                var encoding = charset.ToLowerInvariant() switch {
                    "utf-8" or "utf8" => Encoding.UTF8,
                    "windows-1254" or "iso-8859-9" => Encoding.GetEncoding(charset),
                    _ => throw new InvalidDataException("Unexpected TFF encoding.")
                };
                var result = SuperLigParser.Parse(encoding.GetString(bytes), url, _clock.GetUtcNow());
                if (week.HasValue && result.RoundLabel.Replace(" ", "") != week.Value + ".Hafta")
                    throw new InvalidDataException("Requested TFF week is unavailable.");
                slot.Value = result; slot.Failure = null;
                return result;
            } catch (Exception ex) when (!ct.IsCancellationRequested && ex is HttpRequestException or InvalidDataException or TaskCanceledException or System.Text.RegularExpressions.RegexMatchTimeoutException) {
                slot.Failure = ex;
                if (usable) return slot.Value! with { Stale = true };
                throw;
            }
        } finally { _gate.Release(); }
    }
    public void Dispose() => _gate.Dispose();
}

public static class SuperLigEndpoints
{
    public static void MapSuperLig(this WebApplication app) {
        app.MapGet("/api/sports/super-lig", async Task<IResult> (HttpContext context, SuperLigService service, CancellationToken ct) => {
            int? week = null;
            if (context.Request.Query.TryGetValue("week", out var values)) {
                if (values.Count != 1 || !int.TryParse(values[0], NumberStyles.None, CultureInfo.InvariantCulture, out var number) || number is < 1 or > 60)
                    return Results.BadRequest(new { message = "Hafta 1 ile 60 arasında olmalı." });
                week = number;
            }
            context.Response.Headers.CacheControl = "no-store";
            try { return Results.Ok(await service.GetAsync(week, ct)); }
            catch (Exception ex) when (!ct.IsCancellationRequested && ex is HttpRequestException or InvalidDataException or TaskCanceledException or System.Text.RegularExpressions.RegexMatchTimeoutException) {
                app.Logger.LogWarning("TFF Süper Lig source unavailable: {FailureType}", ex.GetType().Name);
                return Results.Json(new { message = "TFF verileri şu anda alınamıyor. Yeniden deneyin.", sourceName = "TFF" }, statusCode: 503);
            }
        });
    }
}
