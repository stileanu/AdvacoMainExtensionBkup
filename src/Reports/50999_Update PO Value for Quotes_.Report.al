report 50999 "Update PO Value for Quotes"
{
    ApplicationArea = All;
    UsageCategory = ReportsAndAnalysis;
    Caption = 'Update PO Value for Accepted Quotes';
    ProcessingOnly = true;
    UseRequestPage = true;

    dataset
    {
        dataitem(WorkOrderDetail; WorkOrderDetail)
        {
            DataItemTableView = WHERE(Quote = FILTER(Accepted));

            trigger OnAfterGetRecord()
            begin
                ProcessRecord();
            end;

            trigger OnPostDataItem()
            begin
                if TestMode OR DiagnosticMode then begin
                    if TestModeCount > 0 then begin
                        if DiagnosticMode then
                            Message('DIAGNOSTIC MODE RESULTS:\' + 'Analyzed %1 Work Order Details:\' + '%2', TestModeCount, TestModeResults)
                        else
                            Message('TEST MODE RESULTS:\' + 'Found %1 Work Order Details that would be updated:\' + '%2', TestModeCount, TestModeResults);
                    end
                    else begin
                        if DiagnosticMode then
                            Message('DIAGNOSTIC MODE: No discrepancies found in analyzed records.')
                        else
                            Message('TEST MODE: No records require updating. All PO Values are already synchronized.');
                    end;
                end
                else begin
                    if ProcessedCount > 0 then
                        Message('Successfully updated %1 Work Order Details with PO Value synchronization.', ProcessedCount)
                    else
                        Message('No records required updating. All PO Values are already synchronized.');
                end;
            end;

            trigger OnPreDataItem()
            begin
                ProcessedCount := 0;
                ErrorCount := 0;
                TestModeCount := 0;
                TestModeResults := '';
                // Apply date filters if specified
                if StartDate <> 0D then WorkOrderDetail.SetFilter("Receive Date", '>=%1', StartDate);
                if EndDate <> 0D then WorkOrderDetail.SetFilter("Receive Date", '<=%1', EndDate);
                TotalRecords := WorkOrderDetail.Count();
                if TotalRecords = 0 then begin
                    Message('No Work Order Details found with Quote = Accepted in the specified date range.');
                    CurrReport.Break();
                end;
                if GuiAllowed then begin
                    if TestMode OR DiagnosticMode then begin
                        if DiagnosticMode then
                            Window.Open('DIAGNOSTIC MODE - Analyzing Work Order Details...\' + 'Work Order No.: #1##########\' + 'Progress: #2########## of #3##########\' + 'Analyzed: #4##########')
                        else
                            Window.Open('TEST MODE - Analyzing Work Order Details...\' + 'Work Order No.: #1##########\' + 'Progress: #2########## of #3##########\' + 'Would Update: #4##########');
                    end
                    else begin
                        Window.Open('Processing Work Order Details...\' + 'Work Order No.: #1##########\' + 'Progress: #2########## of #3##########\' + 'Updated: #4##########');
                    end;
                    Window.Update(3, TotalRecords);
                end;
            end;
        }
    }
    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(General)
                {
                    Caption = 'General';

                    field(StartDateField; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date (Receive Date)';
                        ToolTip = 'Specify the start date to filter Work Order Details. Leave blank to include all dates.';
                    }
                    field(EndDateField; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date (Receive Date)';
                        ToolTip = 'Specify the end date to filter Work Order Details. Leave blank to include all dates.';
                    }
                    field(TestModeField; TestMode)
                    {
                        ApplicationArea = All;
                        Caption = 'Test Mode';
                        ToolTip = 'When enabled, the report will show what would be updated without making actual changes.';
                    }
                    field(DiagnosticModeField; DiagnosticMode)
                    {
                        ApplicationArea = All;
                        Caption = 'Diagnostic Mode';
                        ToolTip = 'Shows both Original vs Current Parts/Labor calculations to help identify discrepancies.';
                    }
                }
                group(Information)
                {
                    Caption = 'Information';

                    label(InfoLabel)
                    {
                        ApplicationArea = All;
                        Caption = 'This report updates PO Value for Work Order Details where Quote = Accepted but PO Value does not match the calculated Quote Price (Original Parts Price + Original Labor Price + Order Adj.).';
                        MultiLine = true;
                    }
                }
            }
        }
    }
    var
        Window: Dialog;
        ProcessedCount: Integer;
        ErrorCount: Integer;
        TotalRecords: Integer;
        CurrentRecord: Integer;
        StartDate: Date;
        EndDate: Date;
        TestMode: Boolean;
        TestModeResults: Text;
        TestModeCount: Integer;
        DiagnosticMode: Boolean;

    local procedure ProcessRecord()
    var
        CalculatedPOValue: Decimal;
        CurrentPOValue: Decimal;
        QuotePrice: Decimal;
        UpdateNeeded: Boolean;
        AlternativeQuotePrice: Decimal;
    begin
        CurrentRecord += 1;
        if GuiAllowed then begin
            Window.Update(1, WorkOrderDetail."Work Order No.");
            Window.Update(2, CurrentRecord);
        end;
        // Calculate what the PO Value should be for accepted quotes using Original method
        WorkOrderDetail.CalcFields("Original Parts Price", "Original Labor Price");
        CalculatedPOValue := WorkOrderDetail."Original Parts Price" + WorkOrderDetail."Original Labor Price" + WorkOrderDetail."Order Adj.";
        CurrentPOValue := WorkOrderDetail."PO Value";
        QuotePrice := CalculatedPOValue;
        // For diagnostic mode, also calculate using Parts Quoted + Labor Quoted method
        if DiagnosticMode then begin
            WorkOrderDetail.CalcFields("Parts Quoted", "Labor Quoted");
            AlternativeQuotePrice := WorkOrderDetail."Parts Quoted" + WorkOrderDetail."Labor Quoted" + WorkOrderDetail."Order Adj.";
        end;
        // Check if update is needed (allow for small rounding differences)
        UpdateNeeded := Abs(CurrentPOValue - CalculatedPOValue) > 0.01;
        // In diagnostic mode, also check for discrepancies between Original and Current methods
        if DiagnosticMode then begin
            if (Abs(CalculatedPOValue - AlternativeQuotePrice) > 0.01) OR (Abs(CurrentPOValue - CalculatedPOValue) > 0.01) OR (Abs(CurrentPOValue - AlternativeQuotePrice) > 0.01) then begin
                // Show this record because there are discrepancies
                UpdateNeeded := true;
            end;
        end;
        if UpdateNeeded OR DiagnosticMode then begin
            if TestMode OR DiagnosticMode then begin
                // In test/diagnostic mode, accumulate results instead of showing individual messages
                TestModeCount += 1;
                if TestModeCount <= 10 then begin
                    if TestModeResults <> '' then TestModeResults += '\';
                    if DiagnosticMode then begin
                        // Show detailed diagnostic info with discrepancy indicators and raw field values
                        TestModeResults += StrSubstNo('WO %1: PO %2 | Orig %3 | Curr %4 | Adj %5 | OrigParts %6 | OrigLabor %7 | CurrParts %8 | CurrLabor %9%10', WorkOrderDetail."Work Order No.", CurrentPOValue, CalculatedPOValue, AlternativeQuotePrice, WorkOrderDetail."Order Adj.", WorkOrderDetail."Original Parts Price", WorkOrderDetail."Original Labor Price", WorkOrderDetail."Parts Quoted", WorkOrderDetail."Labor Quoted", GetDiscrepancyIndicator(CurrentPOValue, CalculatedPOValue, AlternativeQuotePrice));
                    end
                    else begin
                        TestModeResults += StrSubstNo('WO %1: Current %2 → New %3 (Diff: %4)', WorkOrderDetail."Work Order No.", CurrentPOValue, CalculatedPOValue, CalculatedPOValue - CurrentPOValue);
                    end;
                end
                else if TestModeCount = 11 then begin
                    TestModeResults += '\... and more records';
                end;
            end
            else begin
                // Actually update the record (only for PO Value vs Original calculation discrepancy)
                if Abs(CurrentPOValue - CalculatedPOValue) > 0.01 then begin
                    if UpdatePOValue(CalculatedPOValue) then
                        ProcessedCount += 1
                    else
                        ErrorCount += 1;
                end;
            end;
        end;
        if GuiAllowed then begin
            if TestMode OR DiagnosticMode then
                Window.Update(4, TestModeCount)
            else
                Window.Update(4, ProcessedCount);
        end;
    end;

    local procedure UpdatePOValue(NewPOValue: Decimal): Boolean
    var
        WODRecord: Record WorkOrderDetail;
    begin
        // Get a fresh copy of the record to avoid locking issues
        if not WODRecord.Get(WorkOrderDetail."Work Order No.") then exit(false);
        // Verify the quote is still accepted (in case it changed)
        if WODRecord.Quote <> WODRecord.Quote::Accepted then exit(false);
        // Update the PO Value
        WODRecord."PO Value" := NewPOValue;
        if WODRecord.Modify(true) then begin
            exit(true);
        end
        else begin
            if GuiAllowed then Message('Error updating Work Order %1: %2', WODRecord."Work Order No.", GetLastErrorText());
            exit(false);
        end;
    end;

    local procedure GetDiscrepancyIndicator(POValue: Decimal; OriginalMethod: Decimal; CurrentMethod: Decimal): Text
    var
        Indicator: Text;
    begin
        Indicator := '';
        if Abs(POValue - OriginalMethod) > 0.01 then Indicator += ' [PO≠Orig]';
        if Abs(POValue - CurrentMethod) > 0.01 then Indicator += ' [PO≠Curr]';
        if Abs(OriginalMethod - CurrentMethod) > 0.01 then Indicator += ' [Orig≠Curr]';
        if Indicator = '' then Indicator := ' [All Match]';
        exit(Indicator);
    end;

    trigger OnInitReport()
    begin
        TestMode := true; // Default to test mode for safety
        DiagnosticMode := false;
    end;

    trigger OnPostReport()
    begin
        if GuiAllowed then Window.Close();
        if not TestMode then begin
            if ErrorCount > 0 then Message('Process completed with %1 updates and %2 errors.', ProcessedCount, ErrorCount);
        end;
    end;
}
