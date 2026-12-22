using System.Net;
namespace Mergen.Api;
internal static class FeedImageUrl
{
    internal static string? Validate(string? value, string sourceId)
    {
        var host = sourceId switch {
            "trt-gundem" or "trt-spor" or "trt-saglik" => "trthaberstatic.cdn.wp.trt.com.tr",
            "ntv-gundem" or "ntv-teknoloji" => "images.ntv.com.tr",
            "haberturk-magazin" => "im.haberturk.com",
            "webrazzi" => "cdn.webrazzi.com",
            _ => null
        };
        var url = WebUtility.HtmlDecode(value)?.Trim();
        if (host is null || string.IsNullOrEmpty(url) || url.Length > 2048 || url.Any(char.IsWhiteSpace)
            || url.Any(char.IsControl) || url.Contains('\\') || !url.StartsWith("https://", StringComparison.OrdinalIgnoreCase)
            || !Uri.TryCreate(url, UriKind.Absolute, out var uri) || uri.Scheme != "https"
            || uri.UserInfo.Length > 0 || uri.HostNameType != UriHostNameType.Dns
            || !string.Equals(uri.Host, host, StringComparison.OrdinalIgnoreCase) || !uri.IsDefaultPort
            || uri.AbsoluteUri.Length > 2048) return null;
        return uri.AbsoluteUri;
    }
}
