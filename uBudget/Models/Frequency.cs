using System;
using System.Collections.Generic;

namespace uBudget.Models;

public partial class Frequency
{
    public int Id { get; set; }

    public string Name { get; set; } = null!;

    public int Interval { get; set; }

    public string Unit { get; set; } = null!;

    public virtual ICollection<Item> ItemDueFrequencies { get; set; } = new List<Item>();

    public virtual ICollection<Item> ItemFrequencies { get; set; } = new List<Item>();

    public virtual ICollection<Ledger> Ledgers { get; set; } = new List<Ledger>();
}
