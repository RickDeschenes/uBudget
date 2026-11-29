using System;
using System.Collections.Generic;

namespace uBudget.Models;

public partial class Amount
{
    public int Id { get; set; }

    public int ItemId { get; set; }

    public string EffectiveDate { get; set; } = null!;

    public string? EndDate { get; set; }

    public decimal Estimated { get; set; }

    public virtual Item Item { get; set; } = null!;
}
