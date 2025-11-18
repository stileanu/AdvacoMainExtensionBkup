permissionset 50084 "TaxExempt RW"
{
    Assignable = true;
    Caption = 'Tax Exempt Read/Write';
    Permissions = // Table Data Permissions - RIM access (no Delete)
    tabledata "Tax Exempt Certificate"=RIM,
        tabledata "Ship-to Tax Exempt Certificate"=RIM,
        tabledata "Unified Tax Exempt Cert Buffer"=RIM,
    // Table Permissions - Execute access
        table "Tax Exempt Certificate"=X,
        table "Ship-to Tax Exempt Certificate"=X,
        table "Unified Tax Exempt Cert Buffer"=X,
    // Report Permissions
        report "Tax Exempt Cert. List"=X,
        report "Ship-to Tax Exempt Cert. List"=X,
    // Codeunit Permissions
        codeunit "Tax Exempt Cert. Management"=X,
        codeunit "Tax Exempt Integration"=X,
        codeunit "Ship-to Tax Exempt Mgt."=X,
        codeunit "Ship-to Tax Exempt Integration"=X,
    // Page Permissions - Standard pages only (no admin pages)
        page "Tax Exempt Certificate List"=X,
        page "Tax Exempt Certificate Card"=X,
        page "Ship-to Tax Exempt Cert. List"=X,
        page "Ship-to Tax Exempt Cert. Card"=X,
        page "Unified Tax Exempt Cert. List"=X,
    // XMLport Permissions - Import functionality
        xmlport "Tax Exempt Cert CSV Import"=X,
        xmlport "Ship-to Tax Exempt CSV Import"=X,
        xmlport "Unified Tax Exempt CSV Import"=X;
}
