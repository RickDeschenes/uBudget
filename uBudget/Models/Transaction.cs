using System;
using System.Collections.Generic;

namespace uBudget.Models;

public partial class Transaction
{
    public int Id { get; set; }

    public int ItemId { get; set; }

    public string TransactionDate { get; set; } = null!;

    public decimal Amount { get; set; }

    public string? Description { get; set; }

    public string? Note { get; set; }

    public virtual Item Item { get; set; } = null!;
}
