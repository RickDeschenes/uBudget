using System.Reflection;
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using uBudget.Data;
using uBudget.Models;

namespace uBudget.Pages.Maintenance.PayeeMappings;

public class IndexModel : PageModel
{
    private readonly BudgetContext _context;

    public IndexModel(BudgetContext context)
    {
        _context = context;
    }

    public IList<PayeeMapping> Rows { get; set; } = new List<PayeeMapping>();

    public PropertyInfo[] Properties { get; set; } = Array.Empty<PropertyInfo>();

    public async Task OnGetAsync()
    {
        Rows = await _context.PayeeMappings
            .AsNoTracking()
            .OrderBy(x => x.PayeeMappingId)
            .ToListAsync();

        Properties = typeof(PayeeMapping)
            .GetProperties()
            .Where(p =>
                p.PropertyType == typeof(string) ||
                p.PropertyType.IsValueType ||
                Nullable.GetUnderlyingType(p.PropertyType) != null)
            .ToArray();
    }
}