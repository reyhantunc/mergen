using System.Text.Json;
using Mergen.Api;
using Xunit;
using Microsoft.Extensions.DependencyInjection;
using Microsoft.Extensions.DependencyInjection.Extensions;
using Microsoft.AspNetCore.Hosting;
using Microsoft.EntityFrameworkCore;
using System.Net;
using System.Net.Http.Json;
using Microsoft.Extensions.Configuration;

namespace Mergen.Tests;
public class TranslationTests
{
    [Fact]
    public void Original_article_fields_remain_verbatim_and_translation_has_explicit_state()
    {
        var a = new Article {Title="CVE-2026-12345 — Microsoft Windows 11", Summary="Original description", SourceName="CISA KEV", CveId="CVE-2026-12345"};
        var dto = ArticleEndpoints.ToDto(a);
        var j = JsonSerializer.SerializeToElement(dto, new JsonSerializerOptions(JsonSerializerDefaults.Web));
        Assert.Equal(a.Title,j.GetProperty("title").GetString());
        Assert.Equal(a.Summary,j.GetProperty("summary").GetString());
        Assert.True(j.TryGetProperty("translation", out var translation), "Translation state is missing");
        Assert.Equal("unavailable",translation.GetProperty("status").GetString());
        Assert.Equal("en",j.GetProperty("originalLanguage").GetString());
    }

    [Fact]
    public async Task Translation_enrichment_keeps_originals_and_batches_english_only()
    {
        var original=ArticleEndpoints.ToDto(new Article {Title="GitHub 3.14.2",Summary="Original",SourceName="CISA KEV"});
        var turkish=ArticleEndpoints.ToDto(new Article {Title="Türkçe haber",SourceName="TRT Haber"});
        var handler=new TranslationHandler(original.Id);
        var config=new ConfigurationBuilder().AddInMemoryCollection(new Dictionary<string,string?> { ["Translation:BaseUrl"]="http://translation/" }).Build();
        var type=typeof(Article).Assembly.GetType("Mergen.Api.TranslationService");
        Assert.True(type is not null,"Translation enrichment service is missing");
        dynamic service=Activator.CreateInstance(type!,new HttpClient(handler),config)!;
        ArticleDto[] result=await service.EnrichAsync(new[]{original,turkish},CancellationToken.None);
        Assert.Equal(original.Title,result[0].Title);
        Assert.Equal(original.Id,result[0].Id);
        Assert.Equal("ready",result[0].Translation!.Status);
        Assert.Equal("Türkçe başlık GitHub 3.14.2",result[0].Translation!.Title);
        Assert.Equal("not_required",result[1].Translation!.Status);
        Assert.Equal(1,handler.Calls);
        handler.Fail=true;
        result=await service.EnrichAsync(new[]{original},CancellationToken.None);
        Assert.Equal("unavailable",result[0].Translation!.Status);
        Assert.Null(result[0].Translation!.Title);
    }

    [Fact]
    public async Task Detail_list_and_background_scan_enrich_existing_and_new_english_articles()
    {
        var article=new Article {Title="GitHub 3.14.2",Summary="Original",SourceName="CISA KEV"};
        var handler=new TranslationHandler(article.Id);
        var dbName=Guid.NewGuid().ToString();
        await using var app=new Microsoft.AspNetCore.Mvc.Testing.WebApplicationFactory<Program>().WithWebHostBuilder(b=>{
            b.UseEnvironment("Testing");
            b.ConfigureAppConfiguration((_,c)=>c.AddInMemoryCollection(new Dictionary<string,string?>{["Translation:BaseUrl"]="http://translation/"}));
            b.ConfigureServices(s=>{
                s.RemoveAll<Microsoft.EntityFrameworkCore.DbContextOptions<NewsDb>>();
                s.RemoveAll<Microsoft.EntityFrameworkCore.Infrastructure.IDbContextOptionsConfiguration<NewsDb>>();
                s.RemoveAll<NewsDb>();
                s.AddDbContext<NewsDb>(o=>o.UseInMemoryDatabase(dbName));
                s.AddHttpClient<TranslationService>().ConfigurePrimaryHttpMessageHandler(()=>handler);
            });
        });
        using(var scope=app.Services.CreateScope()){
            var db=scope.ServiceProvider.GetRequiredService<NewsDb>();
            db.Articles.Add(article); await db.SaveChangesAsync();
        }
        var client=app.CreateClient();
        var detail=await client.GetFromJsonAsync<ArticleDto>("/api/articles/"+article.Id);
        Assert.Equal("ready",detail!.Translation!.Status);
        var page=await client.GetFromJsonAsync<ArticlePage>("/api/articles");
        Assert.Equal("ready",Assert.Single(page!.Items).Translation!.Status);
        var workerType=typeof(Article).Assembly.GetType("Mergen.Api.TranslationWorker");
        Assert.True(workerType is not null,"Automatic translation worker is missing");
        dynamic worker=ActivatorUtilities.CreateInstance(app.Services,workerType!);
        var before=handler.Calls;
        await worker.RunOnceAsync(CancellationToken.None);
        Assert.Equal(before+1,handler.Calls);
    }
    private sealed class TranslationHandler(Guid id):HttpMessageHandler
    {
        public int Calls; public bool Fail;
        protected override async Task<HttpResponseMessage> SendAsync(HttpRequestMessage request,CancellationToken ct)
        {
            Calls++;
            Assert.True(request.Content!.Headers.ContentLength is > 0,"Translator requires a bounded Content-Length, not chunked JSON");
            if(Fail) throw new HttpRequestException("offline");
            var items=await request.Content!.ReadFromJsonAsync<JsonElement[]>(ct);
            Assert.Single(items!);
            Assert.Equal("GitHub 3.14.2",items![0].GetProperty("title").GetString());
            return new HttpResponseMessage(HttpStatusCode.OK){Content=JsonContent.Create(new Dictionary<string,object>{[id.ToString()]=new {status="ready",language="tr",title="Türkçe başlık GitHub 3.14.2",summary="Türkçe özet",engine="local"}})};
        }
    }
}