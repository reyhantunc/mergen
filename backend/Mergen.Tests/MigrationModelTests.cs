using Mergen.Api;
using Microsoft.EntityFrameworkCore;
using Xunit;

public class MigrationModelTests
{
    [Fact]
    public void MigrationsMatchCurrentPostgresModel()
    {
        using var db = new NewsDb(new DbContextOptionsBuilder<NewsDb>()
            .UseNpgsql("Host=localhost;Database=model_check;Username=model_check")
            .Options);
        Assert.False(db.Database.HasPendingModelChanges(),
            "Add a migration before distributing code with new database tables.");
    }
}
