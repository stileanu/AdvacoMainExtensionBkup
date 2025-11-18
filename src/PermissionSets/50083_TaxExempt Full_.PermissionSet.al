permissionset 50083 "TaxExempt Full"
{
    Assignable = true;
    Caption = 'Tax Exempt Full Access';
    Permissions = // Table Data Permissions - Full RIMD access
    tabledata "Tax Exempt Certificate"=RIMD,
        tabledata "Ship-to Tax Exempt Certificate"=RIMD,
        tabledata "Unified Tax Exempt Cert Buffer"=RIMD,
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
    // Page Permissions - Standard pages
        page "Tax Exempt Certificate List"=X,
        page "Tax Exempt Certificate Card"=X,
        page "Ship-to Tax Exempt Cert. List"=X,
        page "Ship-to Tax Exempt Cert. Card"=X,
        page "Unified Tax Exempt Cert. List"=X,
    // XMLport Permissions - Import/Export functionality
        xmlport "Tax Exempt Cert CSV Import"=X,
        xmlport "Ship-to Tax Exempt CSV Import"=X,
        xmlport "Unified Tax Exempt CSV Import"=X;
}
