using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using System.Reflection;
using uBudget.Data;
using uBudget.Models;

namespace uBudget.Pages.Maintenance.Transactions;

public class IndexModel : PageModel
{
    private readonly BudgetContext _context;

    public IndexModel(BudgetContext context)
    {
        _context = context;
    }

    public List<Transaction> Rows { get; private set; } = [];

    public PropertyInfo[] Properties { get; } = typeof(Transaction)
        .GetProperties(BindingFlags.Public | BindingFlags.Instance)
        .Where(p =>
            p.PropertyType == typeof(string) ||
            p.PropertyType == typeof(int) ||
            p.PropertyType == typeof(int?) ||
            p.PropertyType == typeof(decimal) ||
            p.PropertyType == typeof(decimal?) ||
            p.PropertyType == typeof(DateOnly) ||
            p.PropertyType == typeof(DateOnly?) ||
            p.PropertyType == typeof(DateTime) ||
            p.PropertyType == typeof(DateTime?) ||
            p.PropertyType == typeof(bool) ||
            p.PropertyType == typeof(bool?))
        .ToArray();

    public async Task OnGetAsync()
    {
        Rows = await _context.Transactions.AsNoTracking().ToListAsync();
    }
}
