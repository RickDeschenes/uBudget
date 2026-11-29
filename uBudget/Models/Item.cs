using System;
using System.Collections.Generic;

namespace uBudget.Models;

public partial class Item
{
    public int Id { get; set; }

    public int ItemTypeId { get; set; }

    public int FrequencyId { get; set; }

    public string Name { get; set; } = null!;

    public string? Description { get; set; }

    public int IsAccrual { get; set; }

    public string? OpeningDate { get; set; }

    public decimal? OpeningBalance { get; set; }

    public string? NextDueDate { get; set; }

    public int? DueFrequencyId { get; set; }

    public int IsActive { get; set; }

    public virtual ICollection<Amount> Amounts { get; set; } = new List<Amount>();

    public virtual Frequency? DueFrequency { get; set; }

    public virtual Frequency Frequency { get; set; } = null!;

    public virtual ItemType ItemType { get; set; } = null!;

    public virtual ICollection<Member> Members { get; set; } = new List<Member>();

    public virtual ICollection<Transaction> Transactions { get; set; } = new List<Transaction>();
}
