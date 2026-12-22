using System.Net.Http.Json;
namespace Mergen.Api;

public sealed class TranslationService(HttpClient http, IConfiguration configuration)
{
    public async Task<ArticleDto[]> EnrichAsync(ArticleDto[] articles, CancellationToken ct)
    {
        var english=articles.Where(a=>a.OriginalLanguage=="en").ToArray();
        var baseUrl=configuration["Translation:BaseUrl"];
        if(english.Length==0 || string.IsNullOrWhiteSpace(baseUrl)) return articles;
        try
        {
            using var content=new StringContent(System.Text.Json.JsonSerializer.Serialize(
                english.Select(a=>new {id=a.Id.ToString(),a.Title,a.Summary}),System.Text.Json.JsonSerializerOptions.Web),System.Text.Encoding.UTF8,"application/json");
            using var response=await http.PostAsync(new Uri(new Uri(baseUrl.TrimEnd('/')+"/"),"translations/batch"),content,ct);
            response.EnsureSuccessStatusCode();
            var translations=await response.Content.ReadFromJsonAsync<Dictionary<string,ArticleTranslation>>(ct);
            return articles.Select(a=>a.OriginalLanguage=="en" && translations is not null && translations.TryGetValue(a.Id.ToString(),out var tr)
                ? a with {Translation=Sanitize(tr)} : a).ToArray();
        }
        catch(Exception ex) when(ex is HttpRequestException or TaskCanceledException or System.Text.Json.JsonException)
        {
            if(ct.IsCancellationRequested) ct.ThrowIfCancellationRequested();
            return articles; // Originals remain readable if the independent translator is down.
        }
    }
    private static ArticleTranslation Sanitize(ArticleTranslation tr) => tr.Status switch
    {
        "ready" when !string.IsNullOrWhiteSpace(tr.Title) && tr.Language=="tr" => tr,
        "pending" => new("pending",Engine:tr.Engine),
        "error" => new("error",Engine:tr.Engine,Error:"translation_failed"),
        _ => new("unavailable")
    };
}
