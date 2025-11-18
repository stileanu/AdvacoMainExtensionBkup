permissionset 50025 DeleteWODataAccess
{
    Caption = 'Delete Work Order Data Access';
    Assignable = true;
    Permissions = // Codeunit permissions
    codeunit DeleteWODData=X,
    // Page permissions for the dialog and parts list
        page GetValueDialog=X,
        page "Parts List"=X,
    // Table data permissions - Full RIMD access for deletion operations
        tabledata WorkOrderDetail=RIMD,
        tabledata WorkOrderMaster=RIM,
        tabledata Parts=RIMD,
        tabledata Status=RIMD,
    // Table object permissions
        table WorkOrderDetail=X,
        table WorkOrderMaster=X,
        table Parts=X,
        table Status=X;
}
