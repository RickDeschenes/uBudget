$ErrorActionPreference = 'Stop'

$project = Join-Path (Get-Location) 'uBudget'
$pages = Join-Path $project 'Pages\Maintenance'

if (-not (Test-Path (Join-Path $project 'uBudget.csproj'))) {
    throw "Run this from C:\Source\uBudget. Could not find .\uBudget\uBudget.csproj"
}

$entities = @(
    @{ Folder='ItemTypes'; Entity='ItemType'; DbSet='ItemTypes'; Title='Item Types' },
    @{ Folder='Frequencies'; Entity='Frequency'; DbSet='Frequencies'; Title='Frequencies' },
    @{ Folder='Ledgers'; Entity='Ledger'; DbSet='Ledgers'; Title='Ledgers' },
    @{ Folder='Items'; Entity='Item'; DbSet='Items'; Title='Items' },
    @{ Folder='Amounts'; Entity='Amount'; DbSet='Amounts'; Title='Amounts' },
    @{ Folder='Members'; Entity='Member'; DbSet='Members'; Title='Members' },
    @{ Folder='Transactions'; Entity='Transaction'; DbSet='Transactions'; Title='Transactions' }
)

New-Item -ItemType Directory -Force -Path $pages | Out-Null

@'
@page
@model uBudget.Pages.Maintenance.IndexModel
@{
    ViewData["Title"] = "Maintenance";
}

<h1>Maintenance</h1>
<p>Database table views for support and development.</p>

<ul>
    <li><a asp-page="/Maintenance/ItemTypes/Index">Item Types</a></li>
    <li><a asp-page="/Maintenance/Frequencies/Index">Frequencies</a></li>
    <li><a asp-page="/Maintenance/Ledgers/Index">Ledgers</a></li>
    <li><a asp-page="/Maintenance/Items/Index">Items</a></li>
    <li><a asp-page="/Maintenance/Amounts/Index">Amounts</a></li>
    <li><a asp-page="/Maintenance/Members/Index">Members</a></li>
    <li><a asp-page="/Maintenance/Transactions/Index">Transactions</a></li>
</ul>
'@ | Set-Content -Encoding UTF8 (Join-Path $pages 'Index.cshtml')

@'
using Microsoft.AspNetCore.Mvc.RazorPages;

namespace uBudget.Pages.Maintenance;

public class IndexModel : PageModel
{
    public void OnGet()
    {
    }
}
'@ | Set-Content -Encoding UTF8 (Join-Path $pages 'Index.cshtml.cs')

foreach ($e in $entities) {
    $folder = Join-Path $pages $e.Folder
    New-Item -ItemType Directory -Force -Path $folder | Out-Null

    $entity = $e.Entity
    $dbSet = $e.DbSet
    $title = $e.Title

    @"
@page
@model uBudget.Pages.Maintenance.$($e.Folder).IndexModel
@{
    ViewData[\"Title\"] = \"$title\";
}

<h1>$title</h1>
<p><a asp-page=\"/Maintenance/Index\">Back to Maintenance</a></p>

@if (Model.Rows.Count == 0)
{
    <p>No rows.</p>
}
else
{
    <table class=\"table table-striped table-sm\">
        <thead>
            <tr>
            @foreach (var property in Model.Properties)
            {
                <th>@property.Name</th>
            }
            </tr>
        </thead>
        <tbody>
        @foreach (var row in Model.Rows)
        {
            <tr>
            @foreach (var property in Model.Properties)
            {
                <td>@(property.GetValue(row))</td>
            }
            </tr>
        }
        </tbody>
    </table>
}
"@ | Set-Content -Encoding UTF8 (Join-Path $folder 'Index.cshtml')

    @"
using Microsoft.AspNetCore.Mvc.RazorPages;
using Microsoft.EntityFrameworkCore;
using System.Reflection;
using uBudget.Data;
using uBudget.Models;

namespace uBudget.Pages.Maintenance.$($e.Folder);

public class IndexModel : PageModel
{
    private readonly BudgetContext _context;

    public IndexModel(BudgetContext context)
    {
        _context = context;
    }

    public List<$entity> Rows { get; private set; } = [];

    public PropertyInfo[] Properties { get; } = typeof($entity)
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
        Rows = await _context.$dbSet.AsNoTracking().ToListAsync();
    }
}
"@ | Set-Content -Encoding UTF8 (Join-Path $folder 'Index.cshtml.cs')
}

Write-Host "Created Maintenance pages under: $pages"
Write-Host "Run: dotnet build .\uBudget\uBudget.csproj"
Write-Host "Then browse to: /Maintenance"
