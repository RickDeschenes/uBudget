using System;
using System.Collections.Generic;

namespace uBudget.Models;

public partial class Ledger
{
    public int Id { get; set; }

    public int FrequencyId { get; set; }

    public string Name { get; set; } = null!;

    public string StartDate { get; set; } = null!;

    public string? EndDate { get; set; }

    public int IsActive { get; set; }

    public virtual Frequency Frequency { get; set; } = null!;

    public virtual ICollection<Member> Members { get; set; } = new List<Member>();
}
