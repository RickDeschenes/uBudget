using System.Reflection;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using uBudget.Data;
using uBudget.Models;

namespace uBudget.Pages.Maintenance.Categories;

public class IndexModel : PageModel
{
    private readonly BudgetContext _context;

    public IndexModel(BudgetContext context)
    {
        _context = context;
    }

    public IList<Category> Rows { get; set; } = new List<Category>();

    public PropertyInfo[] Properties { get; set; } = Array.Empty<PropertyInfo>();

    public async Task OnGetAsync()
    {
        Rows = await _context.Categories
            .AsNoTracking()
            .OrderBy(x => x.CategoryId)
            .ToListAsync();

        Properties = typeof(Category)
            .GetProperties()
            .Where(p =>
                p.PropertyType == typeof(string) ||
                p.PropertyType.IsValueType ||
                Nullable.GetUnderlyingType(p.PropertyType) != null)
            .ToArray();
    }
}