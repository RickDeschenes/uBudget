using Microsoft.EntityFrameworkCore;
using uBudget.Models;

namespace uBudget.Data;

public class BudgetContext(DbContextOptions<BudgetContext> options) : DbContext(options)
{
    public DbSet<BudgetEntry> BudgetEntries { get; set; }
}
