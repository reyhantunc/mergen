using Xunit;

// WebApplicationFactory instances in AdminTests and SourceHealthTests share
// AdminSecurity's process-wide login gate. Run these integration tests serially
// so unrelated test databases do not spuriously rate-limit each other.
[assembly: CollectionBehavior(DisableTestParallelization = true)]
