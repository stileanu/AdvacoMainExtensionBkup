codeunit 50100 CorrectSalesRep
{
    Permissions = tabledata "Sales Invoice Header"=rm;

    trigger OnRun()
    // This codeunit is used to correct the Sales Rep on the Work Order Detail table.
    // It will set the Sales Rep to the value of the Sales Rep on the Work Order table.
    // This codeunit is called from a page action on the Work Order page.
    var
        SalesInvoice: Record "Sales Invoice Header";
        WorkOrder: Record WorkOrderMaster;
    begin
        // Get the Sales Invoice Header record for the current Work Order
        IF SalesInvoice.GET('SPI-111935')THEN BEGIN
            // Get the Work Order record for the current Work Order
            SalesInvoice.Rep:='';
            SalesInvoice.MODIFY(false);
        END;
        // Get the Work Order record for the current Work Order
        if WorkOrder.GET('7145300')then begin
            // Set the Sales Rep on the Work Order Detail table to the value of the Sales Rep on the Work Order table
            WorkOrder."Inside Sales":='';
            WorkOrder.MODIFY(false);
        END;
    end;
}
