using System;
using System.Collections.Generic;
using Microsoft.EntityFrameworkCore;
using uBudget.Models;

namespace uBudget.Data;

public partial class BudgetContext : DbContext
{
    public BudgetContext()
    {
    }

    public BudgetContext(DbContextOptions<BudgetContext> options)
        : base(options)
    {
    }

    public virtual DbSet<Amount> Amounts { get; set; }

    public virtual DbSet<Category> Categories { get; set; }

    public virtual DbSet<Frequency> Frequencies { get; set; }

    public virtual DbSet<Item> Items { get; set; }

    public virtual DbSet<ItemType> ItemTypes { get; set; }

    public virtual DbSet<Ledger> Ledgers { get; set; }

    public virtual DbSet<Member> Members { get; set; }

    public virtual DbSet<PayeeMapping> PayeeMappings { get; set; }

    public virtual DbSet<Transaction> Transactions { get; set; }

    protected override void OnModelCreating(ModelBuilder modelBuilder)
    {
        modelBuilder.Entity<Amount>(entity =>
        {
            entity.ToTable("Amount");

            entity.HasIndex(e => new { e.ItemId, e.EffectiveDate }, "IX_Amount_ItemId_EffectiveDate").IsUnique();

            entity.HasIndex(e => new { e.ItemId, e.EffectiveDate, e.EndDate }, "IX_Amount_ItemId_EffectiveDate_EndDate");

            entity.Property(e => e.Estimated).HasColumnType("NUMERIC");

            entity.HasOne(d => d.Item).WithMany(p => p.Amounts)
                .HasForeignKey(d => d.ItemId)
                .OnDelete(DeleteBehavior.ClientSetNull);
        });

        modelBuilder.Entity<Category>(entity =>
        {
            entity.ToTable("Category");

            entity.HasIndex(
                e => new { e.ParentCategoryId, e.Name },
                "UX_Category_Parent_Name")
                .IsUnique();

            entity.HasIndex(
                e => e.ParentCategoryId,
                "IX_Category_ParentCategoryId");

            entity.Property(e => e.Name)
                .IsRequired();

            entity.Property(e => e.Type)
                .IsRequired();

            entity.HasOne(d => d.ParentCategory)
                .WithMany(p => p.InverseParentCategory)
                .HasForeignKey(d => d.ParentCategoryId);
        });

        modelBuilder.Entity<Frequency>(entity =>
        {
            entity.ToTable("Frequency");

            entity.HasIndex(e => e.Name, "IX_Frequency_Name").IsUnique();
        });

        modelBuilder.Entity<Item>(entity =>
        {
            entity.ToTable("Item");

            entity.HasIndex(e => e.Name, "IX_Item_Name").IsUnique();

            entity.HasIndex(e => e.DueFrequencyId, "IX_Item_DueFrequencyId");

            entity.HasIndex(e => e.FrequencyId, "IX_Item_FrequencyId");

            entity.HasIndex(e => e.ItemTypeId, "IX_Item_ItemTypeId");

            entity.Property(e => e.IsActive).HasDefaultValue(1);
            entity.Property(e => e.OpeningBalance).HasColumnType("NUMERIC");

            entity.HasOne(d => d.DueFrequency).WithMany(p => p.ItemDueFrequencies).HasForeignKey(d => d.DueFrequencyId);

            entity.HasOne(d => d.Frequency).WithMany(p => p.ItemFrequencies)
                .HasForeignKey(d => d.FrequencyId)
                .OnDelete(DeleteBehavior.ClientSetNull);

            entity.HasOne(d => d.ItemType).WithMany(p => p.Items)
                .HasForeignKey(d => d.ItemTypeId)
                .OnDelete(DeleteBehavior.ClientSetNull);
        });

        modelBuilder.Entity<ItemType>(entity =>
        {
            entity.ToTable("ItemType");

            entity.HasIndex(e => e.Name, "IX_ItemType_Name").IsUnique();
        });

        modelBuilder.Entity<Ledger>(entity =>
        {
            entity.ToTable("Ledger");

            entity.HasIndex(e => e.Name, "IX_Ledger_Name").IsUnique();

            entity.HasIndex(e => e.FrequencyId, "IX_Ledger_FrequencyId");

            entity.Property(e => e.IsActive).HasDefaultValue(1);

            entity.HasOne(d => d.Frequency).WithMany(p => p.Ledgers)
                .HasForeignKey(d => d.FrequencyId)
                .OnDelete(DeleteBehavior.ClientSetNull);
        });

        modelBuilder.Entity<Member>(entity =>
        {
            entity.ToTable("Member");

            entity.HasIndex(e => new { e.LedgerId, e.ItemId }, "IX_Member_LedgerId_ItemId").IsUnique();

            entity.HasIndex(e => e.ItemId, "IX_Member_ItemId");

            entity.HasOne(d => d.Item).WithMany(p => p.Members).HasForeignKey(d => d.ItemId);

            entity.HasOne(d => d.Ledger).WithMany(p => p.Members).HasForeignKey(d => d.LedgerId);
        });

        modelBuilder.Entity<PayeeMapping>(entity =>
        {
            entity.ToTable("PayeeMapping");

            entity.HasIndex(
                e => e.CategoryId,
                "IX_PayeeMapping_CategoryId");

            entity.HasIndex(
                e => e.PayeePattern,
                "UX_PayeeMapping_PayeePattern")
                .IsUnique();

            entity.Property(e => e.PayeePattern)
                .IsRequired();

            entity.Property(e => e.PayeeName)
                .IsRequired();

            entity.HasOne(d => d.Category)
                .WithMany(p => p.PayeeMappings)
                .HasForeignKey(d => d.CategoryId)
                .OnDelete(DeleteBehavior.ClientSetNull);
        });


        modelBuilder.Entity<Transaction>(entity =>
        {
            entity.ToTable("Transaction");

            entity.HasIndex(e => new { e.ItemId, e.TransactionDate }, "IX_Transaction_ItemId_TransactionDate");

            entity.Property(e => e.Amount).HasColumnType("NUMERIC");

            entity.HasOne(d => d.Item).WithMany(p => p.Transactions)
                .HasForeignKey(d => d.ItemId)
                .OnDelete(DeleteBehavior.ClientSetNull);
        });

        OnModelCreatingPartial(modelBuilder);
    }

    partial void OnModelCreatingPartial(ModelBuilder modelBuilder);
}
