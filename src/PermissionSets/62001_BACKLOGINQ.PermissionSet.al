permissionset 62001 "Advaco Backlog Rpt"
{
    Assignable = true;
    Caption = 'Advaco Backlog Inquiry Report';
    Permissions = // Report Permission
    report "Advaco Merge Special Inquiry" = X,
    // Table Data Permissions - Read access to core tables
        tabledata WorkOrderDetail = R,
        tabledata Parts = R,
        tabledata OriginalQuotedParts = R,
        tabledata Customer = R,
        tabledata "Excel Buffer" = RIMD,
    // Table Data Permissions - Full access to temporary selection tables
        tabledata "Income Code Temp" = RIMD,
        tabledata "State Code" = RIMD,
        tabledata "Quote Options Temp" = RIMD,
        tabledata "Build Ahead Options Temp" = RIMD,
    // Table Permissions - Execute access
        table WorkOrderDetail = X,
        table Parts = X,
        table OriginalQuotedParts = X,
        table Customer = X,
        table "Excel Buffer" = X,
        table "Income Code Temp" = X,
        table "State Code" = X,
        table "Quote Options Temp" = X,
        table "Build Ahead Options Temp" = X,
    // Page Permissions - Execute access for filter selection pages
        page "Income Code Selection" = X,
        page "State Selection" = X,
        page "Quote Selection" = X,
        page "Build Ahead Selection" = X;
}
