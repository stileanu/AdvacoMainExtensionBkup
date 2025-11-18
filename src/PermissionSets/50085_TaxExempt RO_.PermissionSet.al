permissionset 50085 "TaxExempt RO"
{
    Assignable = true;
    Caption = 'Tax Exempt Read Only';
    Permissions = // Table Data Permissions - Read only
    tabledata "Tax Exempt Certificate"=R,
        tabledata "Ship-to Tax Exempt Certificate"=R,
        tabledata "Unified Tax Exempt Cert Buffer"=R,
    // Table Permissions - Execute access
        table "Tax Exempt Certificate"=X,
        table "Ship-to Tax Exempt Certificate"=X,
        table "Unified Tax Exempt Cert Buffer"=X,
    // Report Permissions
        report "Tax Exempt Cert. List"=X,
        report "Ship-to Tax Exempt Cert. List"=X,
    // Codeunit Permissions - Limited to read operations
        codeunit "Tax Exempt Cert. Management"=X,
        codeunit "Tax Exempt Integration"=X,
        codeunit "Ship-to Tax Exempt Mgt."=X,
        codeunit "Ship-to Tax Exempt Integration"=X,
    // Page Permissions - List and card pages for viewing only
        page "Tax Exempt Certificate List"=X,
        page "Tax Exempt Certificate Card"=X,
        page "Ship-to Tax Exempt Cert. List"=X,
        page "Ship-to Tax Exempt Cert. Card"=X,
        page "Unified Tax Exempt Cert. List"=X;
// Note: No XMLport or admin page permissions for read-only users
}
