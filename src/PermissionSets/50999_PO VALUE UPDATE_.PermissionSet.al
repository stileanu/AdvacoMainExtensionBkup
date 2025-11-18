permissionset 50999 "PO VALUE UPDATE"
{
    Assignable = true;
    Caption = 'PO Value Update Report';
    Permissions = report "Update PO Value for Quotes"=X,
        tabledata WorkOrderDetail=RIMD;
}
