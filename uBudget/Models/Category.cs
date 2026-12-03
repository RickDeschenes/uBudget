namespace uBudget.Models;

public partial class Category
{
    public long CategoryId { get; set; }

    public long? ParentCategoryId { get; set; }

    public string Name { get; set; } = null!;

    public string Type { get; set; } = null!;

    public string? TaxFormLineItem { get; set; }

    public long IsActive { get; set; }

    public long SortOrder { get; set; }

    public virtual Category? ParentCategory { get; set; }

    public virtual ICollection<Category> InverseParentCategory { get; set; }
        = new List<Category>();

    public virtual ICollection<PayeeMapping> PayeeMappings { get; set; }
        = new List<PayeeMapping>();
}