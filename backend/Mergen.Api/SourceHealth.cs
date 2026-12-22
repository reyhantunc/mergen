namespace Mergen.Api;
public sealed class SourceState
{
    public string Id {get;set;}="";
    public bool Paused {get;set;}
    public DateTimeOffset? LastAttemptAt {get;set;}
    public DateTimeOffset? LastSuccessAt {get;set;}
    public int ConsecutiveFailures {get;set;}
    public string? LastError {get;set;}
}
public sealed class SourceError
{
    public Guid Id {get;set;}=Guid.NewGuid();
    public string SourceId {get;set;}="";
    public Guid RunId {get;set;}
    public DateTimeOffset At {get;set;}
    public string Error {get;set;}="";
    public DateTimeOffset? ResolvedAt {get;set;}
    public DateTimeOffset? AcknowledgedAt {get;set;}
}
public sealed class CollectionRun
{
    public Guid Id {get;set;}=Guid.NewGuid();
    public string SourceId {get;set;}="";
    public DateTimeOffset StartedAt {get;set;}
    public DateTimeOffset? FinishedAt {get;set;}
    public string Status {get;set;}="running";
    public int Parsed {get;set;}
    public int Inserted {get;set;}
    public string? Error {get;set;}
}
