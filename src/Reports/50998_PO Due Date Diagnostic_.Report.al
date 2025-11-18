report 50998 "PO Due Date Diagnostic"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'PO Due Date Diagnostic';
    ProcessingOnly = true;

    dataset
    {
        dataitem(WorkOrderDetail; WorkOrderDetail)
        {
            DataItemTableView = sorting("Work Order No.");

            trigger OnAfterGetRecord()
            begin
                if WorkOrderDetail."Work Order No." = '5075301' then begin
                    Message('Work Order Detail: %1\PO Due Date: %2\Customer ID: %3\Model No.: %4', WorkOrderDetail."Work Order No.", WorkOrderDetail."PO Due Date", WorkOrderDetail."Customer ID", WorkOrderDetail."Model No.");
                end;
            end;
        }
    }
    requestpage
    {
    }
    labels
    {
    }
    var
}
