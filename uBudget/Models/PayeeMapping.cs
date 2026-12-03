namespace uBudget.Models;

public partial class PayeeMapping
{
    public long PayeeMappingId { get; set; }

    public string PayeePattern { get; set; } = null!;

    public string PayeeName { get; set; } = null!;

    public long CategoryId { get; set; }

    public long IsActive { get; set; }

    public virtual Category Category { get; set; } = null!;
}