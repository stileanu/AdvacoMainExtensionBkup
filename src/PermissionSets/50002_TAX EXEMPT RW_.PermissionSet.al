permissionset 50002 "TAX EXEMPT RW"
{
    Assignable = true;
    Caption = 'Tax Exempt Certificate - Read/Write Access';
    Permissions = // === TABLE DATA PERMISSIONS (RIM = Read, Insert, Modify - No Delete) ===
    // Tax Exempt Certificate tables
    tabledata "Tax Exempt Certificate"=RIM,
        tabledata "Ship-to Tax Exempt Certificate"=RIM,
        tabledata "Unified Tax Exempt Cert Buffer"=RIM,
    // Related Business Central tables (Read and Modify only)
        tabledata Customer=RM,
        tabledata "Ship-to Address"=RM,
        tabledata "Sales Header"=R,
        tabledata "Sales Line"=R,
    // === TABLE SCHEMA PERMISSIONS (X = Execute/Access) ===
    // Tax Exempt Certificate tables
        table "Tax Exempt Certificate"=X,
        table "Ship-to Tax Exempt Certificate"=X,
        table "Unified Tax Exempt Cert Buffer"=X,
    // Related Business Central tables
        table Customer=X,
        table "Ship-to Address"=X,
        table "Sales Header"=X,
        table "Sales Line"=X,
    // === REPORT PERMISSIONS (X = Execute) ===
    // Tax Exempt Certificate reports
        report "Tax Exempt Cert. List"=X,
        report "Ship-to Tax Exempt Cert. List"=X,
    // === CODEUNIT PERMISSIONS (X = Execute) ===
    // Tax Exempt Certificate management codeunits
        codeunit "Tax Exempt Cert. Management"=X,
        codeunit "Tax Exempt Integration"=X,
        codeunit "Ship-to Tax Exempt Mgt."=X,
        codeunit "Ship-to Tax Exempt Integration"=X,
    // === PAGE PERMISSIONS (X = Execute/Access) ===
    // Tax Exempt Certificate pages
        page "Tax Exempt Certificate List"=X,
        page "Tax Exempt Certificate Card"=X,
        page "Ship-to Tax Exempt Cert. List"=X,
        page "Ship-to Tax Exempt Cert. Card"=X,
        page "Unified Tax Exempt Cert. List"=X,
    // Related Business Central pages needed for Tax Exempt functionality
        page "Customer Card"=X,
        page "Customer List"=X,
        page "Ship-to Address List"=X,
        page "Ship-to Address"=X,
        page "Sales Order"=X,
        page "Sales Invoice"=X,
        page "Sales Credit Memo"=X,
        page "Sales Quote"=X;
}
