using System.Reflection;

namespace uBudget.Models;

public class MaintenanceTableModel
{
    public IEnumerable<object> Rows { get; set; } = [];

    public PropertyInfo[] Properties { get; set; } = [];
}