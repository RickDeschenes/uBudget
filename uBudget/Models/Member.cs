using System;
using System.Collections.Generic;

namespace uBudget.Models;

public partial class Member
{
    public int Id { get; set; }

    public int LedgerId { get; set; }

    public int ItemId { get; set; }

    public int? SortOrder { get; set; }

    public virtual Item Item { get; set; } = null!;

    public virtual Ledger Ledger { get; set; } = null!;
}
