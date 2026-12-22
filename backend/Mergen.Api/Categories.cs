namespace Mergen.Api;
public record Category(string Slug, string Name);
public static class Categories
{
    public static readonly Category[] All = [
        new("gundem", "Gündem"), new("spor", "Spor"), new("magazin", "Magazin"),
        new("teknoloji", "Teknoloji"), new("saglik", "Sağlık"),
        new("yazilim", "Yazılım"), new("siber-guvenlik", "Siber Güvenlik")];
}
