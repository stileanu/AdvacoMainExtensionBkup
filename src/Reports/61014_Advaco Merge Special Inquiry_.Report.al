report 61014 "Advaco Merge Special Inquiry"
{
    ApplicationArea = All;
    Caption = 'Advaco Backlog Inquiry Report';
    UsageCategory = ReportsAndAnalysis;
    //DefaultLayout = RDLC;
    //RDLCLayout = './Reports/61014_MergeSpecialInquiry.rdl';
    ProcessingOnly = true;

    dataset
    {
        dataitem("Integer"; "Integer")
        {
            DataItemTableView = SORTING(Number);
            MaxIteration = 1;

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle; 'Advaco Merge Special Inquiry Report')
            {
            }
            column(FilterDescription; FilterDescription)
            {
            }
            column(PrintDate; Today)
            {
            }
            column(UserId; UserId)
            {
            }
            trigger OnPreDataItem()
            begin
                ProcessWorkOrderDetails();
                ExportToExcel();
            end;
        }
        dataitem(MergedLines; "Integer")
        {
            DataItemTableView = SORTING(Number);

            column(CustomerID; TempCustomerID)
            {
            }
            column(WorkOrderNo; TempWorkOrderNo)
            {
            }
            column(IncomeCode; TempIncomeCode)
            {
            }
            column(ModelNo; TempModelNo)
            {
            }
            column(LaborHours1; TempLaborHours1)
            {
            }
            column(ModelNo2; TempModelNo2)
            {
            }
            column(LaborHours2; TempLaborHours2)
            {
            }
            column(ModelNo3; TempModelNo3)
            {
            }
            column(LaborHours3; TempLaborHours3)
            {
            }
            column(ModelNo4; TempModelNo4)
            {
            }
            column(LaborHours4; TempLaborHours4)
            {
            }
            column(Description; TempDescription)
            {
            }
            column(SerialNo; TempSerialNo)
            {
            }
            column(CustomerPartNo; TempCustomerPartNo)
            {
            }
            column(CustomerPONo; TempCustomerPONo)
            {
            }
            column(OrderType; TempOrderType)
            {
            }
            column(InitialOrderType; TempInitialOrderType)
            {
            }
            column(ReceiveDate; TempReceiveDate)
            {
            }
            // ver.1.0.0.116 - ITDEV 11/17/2025 Adding PO Date column
            column(PODate; TempPODate)
            {
            }
            // ver.1.0.0.116 - ITDEV 11/13/2025 Adding PO Due Date column
            column(PODueDate; TempPODueDate)
            {
            }
            column(ShipDate; TempShipDate)
            {
            }
            column(ToolID; TempToolID)
            {
            }
            column(POValue; TempPOValue)
            {
            }
            column(QuotePrice; TempQuotePrice)
            {
            }
            column(OrderAdj; TempOrderAdj)
            {
            }
            column(BuildAhead; TempBuildAhead)
            {
            }
            column(Quote; TempQuote)
            {
            }
            trigger OnPreDataItem()
            begin
                SetRange(Number, 1, MergedLineCount);
            end;

            trigger OnAfterGetRecord()
            begin
                GetMergedLineData(Number);
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Report Options';

                    field(CustomerIDFilter; CustomerIDFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Customer ID Filter';
                        ToolTip = 'Filter records by specific Customer ID. Leave blank to include all customers.';
                    }
                    field(ReceiveDateFilter; ReceiveDateFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Receive Date Filter';
                        ToolTip = 'Filter records by receive date range. Enter single date (8/1/2024) or range (8/1/2024..8/10/2024). Leave blank to include all dates.';
                    }
                    field(WorkOrderDateFilter; WorkOrderDateFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Work Order Date Filter';
                        ToolTip = 'Filter records by work order date range. Enter single date (8/1/2024) or range (8/1/2024..8/10/2024). Leave blank to include all dates.';
                    }
                    field(IncomeCodeFilter; IncomeCodeFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Income Code Filter';
                        ToolTip = 'Filter records by Income Code. Supports ranges (e.g., "Service..Turbo") and multiple values (e.g., "Service|Sales"). Leave blank to include all income codes.';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            IncomeCodeTemp: Record "Income Code Temp";
                            IncomeCodeSelection: Page "Income Code Selection";
                            SelectedFilter: Text;
                        begin
                            IncomeCodeTemp.PopulateIncomeCodes();
                            IncomeCodeSelection.SetTableView(IncomeCodeTemp);
                            // Set current filter if any
                            if IncomeCodeFilter <> '' then IncomeCodeSelection.SetSelectionFromFilter(IncomeCodeFilter);
                            IncomeCodeSelection.Editable(true); // Force editable mode
                            IncomeCodeSelection.LookupMode(false); // Disable lookup mode to allow editing
                            if IncomeCodeSelection.RunModal() = Action::OK then begin
                                SelectedFilter := IncomeCodeSelection.GetSelectionFilter();
                                Text := SelectedFilter;
                                IncomeCodeFilter := SelectedFilter; // Explicitly update the field variable
                                exit(true);
                            end;
                            exit(false);
                        end;
                    }
                    field(ShipToCountyFilter; ShipToCountyFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Ship-to State Filter';
                        ToolTip = 'Filter records by Ship-to State using 2-character state codes. Supports ranges (e.g., "CA..FL") and multiple values (e.g., "CA|TX|NY"). Leave blank to include all states.';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            StateCode: Record "State Code";
                            StateSelectionPage: Page "State Selection";
                            SelectedStates: Text;
                        begin
                            StateCode.PopulateStates();
                            StateSelectionPage.SetTableView(StateCode);
                            // Set current filter if any
                            if ShipToCountyFilter <> '' then StateSelectionPage.SetSelectionFromFilter(ShipToCountyFilter);
                            StateSelectionPage.Editable(true); // Force editable mode
                            StateSelectionPage.LookupMode(false); // Disable lookup mode to allow editing
                            if StateSelectionPage.RunModal() = Action::OK then begin
                                SelectedStates := StateSelectionPage.GetSelectionFilter();
                                if SelectedStates <> '' then begin
                                    Text := SelectedStates;
                                    exit(true);
                                end;
                            end;
                            exit(false);
                        end;
                    }
                    field(CustomerPartNoFilter; CustomerPartNoFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Customer Part No Filter';
                        ToolTip = 'Filter records by Customer Part No. Supports ranges (e.g., "A001..Z999") and multiple values (e.g., "A001|B002|C003"). Leave blank to include all customer part numbers.';
                    }
                    field(CustomerPONumberFilter; CustomerPONumberFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Customer PO Number Filter';
                        ToolTip = 'Filter records by Customer PO Number. Supports ranges (e.g., "PO001..PO999") and multiple values (e.g., "PO001|PO002|PO003"). Leave blank to include all customer PO numbers.';
                    }
                    field(QuoteFilter; QuoteFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Quote Filter';
                        ToolTip = 'Filter records by Quote status. Supports multiple values (e.g., "None|Accepted"). Leave blank to include all quote statuses.';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            QuoteOptionsTemp: Record "Quote Options Temp";
                            QuoteSelection: Page "Quote Selection";
                            SelectedFilter: Text;
                        begin
                            // Populate the temporary table
                            QuoteOptionsTemp.PopulateQuoteOptions();
                            // Set current filter if any
                            if QuoteFilter <> '' then QuoteOptionsTemp.SetSelectionFromFilter(QuoteFilter);
                            // Pass the populated table to the page
                            QuoteSelection.SetSourceTable(QuoteOptionsTemp);
                            QuoteSelection.Editable(true); // Force editable mode
                            QuoteSelection.LookupMode(false); // Disable lookup mode to allow editing
                            if QuoteSelection.RunModal() = Action::OK then begin
                                SelectedFilter := QuoteSelection.GetPageSelectionFilter();
                                Text := SelectedFilter;
                                QuoteFilter := SelectedFilter; // Explicitly update the field variable
                                exit(true);
                            end;
                            exit(false);
                        end;
                    }
                    field(BuildAheadFilter; BuildAheadFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Build Ahead Filter';
                        ToolTip = 'Filter records by Build Ahead status. Supports multiple values (e.g., "Yes|No"). Leave blank to include all build ahead statuses.';

                        trigger OnLookup(var Text: Text): Boolean
                        var
                            BuildAheadOptionsTemp: Record "Build Ahead Options Temp";
                            BuildAheadSelection: Page "Build Ahead Selection";
                            SelectedFilter: Text;
                        begin
                            // Populate the temporary table
                            BuildAheadOptionsTemp.PopulateBuildAheadOptions();
                            // Set current filter if any
                            if BuildAheadFilter <> '' then BuildAheadOptionsTemp.SetSelectionFromFilter(BuildAheadFilter);
                            // Pass the populated table to the page
                            BuildAheadSelection.SetSourceTable(BuildAheadOptionsTemp);
                            BuildAheadSelection.Editable(true); // Force editable mode
                            BuildAheadSelection.LookupMode(false); // Disable lookup mode to allow editing
                            if BuildAheadSelection.RunModal() = Action::OK then begin
                                SelectedFilter := BuildAheadSelection.GetPageSelectionFilter();
                                Text := SelectedFilter;
                                BuildAheadFilter := SelectedFilter; // Explicitly update the field variable
                                exit(true);
                            end;
                            exit(false);
                        end;
                    }
                }
            }
        }
    }
    var
        FilterDescription: Text;
        CustomerIDFilter: Code[20];
        ReceiveDateFilter: Text;
        WorkOrderDateFilter: Text;
        IncomeCodeFilter: Text;
        ShipToCountyFilter: Text;
        CustomerPartNoFilter: Text;
        CustomerPONumberFilter: Text;
        QuoteFilter: Text;
        BuildAheadFilter: Text;
        QuotePriceCalc: Decimal;
        MergedLineCount: Integer;
        TempExcelBuffer: Record "Excel Buffer" temporary;
        // Temporary variables to hold merged line data
        TempCustomerID: Code[20];
        TempWorkOrderNo: Code[20];
        TempModelNo: Code[20];
        TempModelNo2: Code[20];
        TempModelNo3: Code[20];
        TempModelNo4: Code[20];
        TempDescription: Text[50];
        TempSerialNo: Code[20];
        TempCustomerPartNo: Code[20];
        TempCustomerPONo: Code[30];
        TempOrderType: Text[30];
        TempInitialOrderType: Text[30];
        TempReceiveDate: Date;
        // ver.1.0.0.116 - ITDEV 11/17/2025 Adding PO Date variable
        TempPODate: Date;
        // ver.1.0.0.116 - ITDEV 11/13/2025 Adding PO Due Date variable
        TempPODueDate: Date;
        TempShipDate: Date;
        TempToolID: Code[20];
        TempPOValue: Decimal;
        TempQuotePrice: Decimal;
        TempOrderAdj: Decimal;
        TempBuildAhead: Boolean;
        TempQuote: Enum QuoteOptions;
        TempIncomeCode: Enum IncomeCode;
        TempLaborHours1: Decimal;
        TempLaborHours2: Decimal;
        TempLaborHours3: Decimal;
        TempLaborHours4: Decimal;
        // Arrays to store merged data
        WorkOrderDetailTemp: Record WorkOrderDetail temporary;
        ProcessedGroups: Dictionary of [Text, Boolean];
        // Arrays to store labor hours for each merged line (indexed by MergedLineCount)
        StoredLaborHours1: array[4000] of Decimal;
        StoredLaborHours2: array[4000] of Decimal;
        StoredLaborHours3: array[4000] of Decimal;
        StoredLaborHours4: array[4000] of Decimal;

    trigger OnInitReport()
    begin
        // Initialize variables
        CustomerIDFilter := 'GFUS02';
        ReceiveDateFilter := '';
        WorkOrderDateFilter := '';
        IncomeCodeFilter := ''; // Initialize to blank/empty
        ShipToCountyFilter := '';
        MergedLineCount := 0;
        Clear(ProcessedGroups);
    end;

    trigger OnPreReport()
    begin
        if FilterDescription = '' then FilterDescription := 'Ship Date: Not Shipped, Unrepairable Reason: Blank (Repairable), Work Order Date: As Specified';
    end;

    local procedure ProcessWorkOrderDetails()
    var
        WorkOrderDetail: Record WorkOrderDetail;
        WorkOrderDetail2: Record WorkOrderDetail;
        FirstWorkOrderDetailRec: Record WorkOrderDetail;
        Item: Record Item;
        SystemShipmentGroupKey: Text;
        GroupRecordCount: Integer;
        CurrentGroup: Text;
        FirstRecord: Boolean;
        ModelNumbers: array[4] of Code[20];
        i: Integer;
    begin
        // Clear temporary data
        WorkOrderDetailTemp.DeleteAll();
        Clear(ProcessedGroups);
        MergedLineCount := 0; // Apply filters to WorkOrderDetail
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail);
        // Build custom filter description showing only non-empty filters
        BuildFilterDescription();
        // Process records directly without complex sorting
        ProcessRecordsDirectly();
    end;

    local procedure ProcessSystemShipmentGroup(GroupKey: Text)
    var
        WorkOrderDetail: Record WorkOrderDetail;
        FirstWorkOrderDetailRec: Record WorkOrderDetail;
        ModelNumbers: array[4] of Code[20];
        GroupRecordCount: Integer;
        FirstRecord: Boolean;
        TotalPartsQuoted: Decimal;
        TotalLaborQuoted: Decimal;
        TotalOrderAdj: Decimal;
    begin
        // Apply filters but exclude Income Code filter for System Shipment groups
        // This ensures all members of the group are included since the group already qualified
        // based on the record with smallest Order No. matching the Income Code filter
        ApplyFiltersToWorkOrderDetailForSystemShipment(WorkOrderDetail);
        // Filter for this specific System Shipment group
        WorkOrderDetail.SetRange("Work Order Master No.", GroupKey);
        WorkOrderDetail.SetRange("System Shipment", true);
        WorkOrderDetail.SetCurrentKey("Work Order No."); // Sort by Work Order No. to process smallest first
        // Clear model numbers array and totals
        Clear(ModelNumbers);
        GroupRecordCount := 0;
        FirstRecord := true;
        TotalPartsQuoted := 0;
        TotalLaborQuoted := 0;
        TotalOrderAdj := 0;
        if WorkOrderDetail.FindSet() then begin
            repeat
                GroupRecordCount += 1;
                if GroupRecordCount <= 4 then ModelNumbers[GroupRecordCount] := WorkOrderDetail."Model No.";
                // Calculate quote price and order adj. components using WOD screen logic for each record
                WorkOrderDetail.CalcFields("Original Parts Price", "Original Labor Price");
                if WorkOrderDetail.Quote = WorkOrderDetail.Quote::Accepted then begin
                    TotalPartsQuoted += WorkOrderDetail."Original Parts Price";
                    TotalLaborQuoted += WorkOrderDetail."Original Labor Price";
                    TotalOrderAdj += WorkOrderDetail."Order Adj.";
                end
                else if WorkOrderDetail.Quote = WorkOrderDetail.Quote::"Not Repairable" then begin
                    // For Not Repairable, add the Unrepairable Charge to total
                    TotalPartsQuoted += WorkOrderDetail."Unrepairable Charge";
                    // Note: For Not Repairable, we don't add Order Adj. (following WOD screen logic)
                end;
                // For other Quote states (blank/None), nothing is added to totals
                if FirstRecord then begin
                    // Store the first record for later use (for non-financial fields)
                    FirstWorkOrderDetailRec := WorkOrderDetail;
                    FirstWorkOrderDetailRec.CalcFields("Receive Date");
                    FirstRecord := false;
                end;
            until WorkOrderDetail.Next() = 0;
            // Add the merged line with all model numbers collected and summed financials
            if GroupRecordCount > 0 then AddMergedLineWithTotals(FirstWorkOrderDetailRec, ModelNumbers, TotalPartsQuoted, TotalLaborQuoted, TotalOrderAdj);
        end;
        // Mark this group as processed
        MarkGroupAsProcessed(GroupKey);
    end;

    local procedure AddMergedLine(WorkOrderDetailRec: Record WorkOrderDetail; ModelNumbers: array[4] of Code[20])
    begin
        // For non-System Shipments, calculate individual financial values
        WorkOrderDetailRec.CalcFields("Parts Quoted", "Labor Quoted");
        // Call the enhanced procedure with individual values (not summed)
        AddMergedLineWithTotals(WorkOrderDetailRec, ModelNumbers, WorkOrderDetailRec."Parts Quoted", WorkOrderDetailRec."Labor Quoted", WorkOrderDetailRec."Order Adj.");
    end;

    local procedure AddMergedLineWithTotals(WorkOrderDetailRec: Record WorkOrderDetail; ModelNumbers: array[4] of Code[20]; TotalPartsQuoted: Decimal; TotalLaborQuoted: Decimal; TotalOrderAdj: Decimal)
    var
        LaborHours: array[4] of Decimal;
        i: Integer;
    begin
        MergedLineCount += 1;
        // Check array bounds to prevent index out of bounds error
        if MergedLineCount > 4000 then begin
            Error('Maximum number of merged lines (4000) exceeded. Please apply more restrictive filters.');
        end;
        // Calculate labor hours based on System Shipment flag
        if WorkOrderDetailRec."System Shipment" then begin
            // For System Shipment: Calculate hours for models 1-4
            for i := 1 to 4 do begin
                if ModelNumbers[i] <> '' then begin
                    LaborHours[i] := CalculateLaborHoursFromBOM(ModelNumbers[i]);
                end
                else
                    LaborHours[i] := 0;
            end;
        end
        else begin
            // For non-System Shipment: Only calculate hours for model 1
            if ModelNumbers[1] <> '' then begin
                LaborHours[1] := CalculateLaborHoursFromBOM(ModelNumbers[1]);
            end
            else
                LaborHours[1] := 0;
            // Set positions 2-4 to 0 for non-System Shipment
            LaborHours[2] := 0;
            LaborHours[3] := 0;
            LaborHours[4] := 0;
        end;
        // Store the data in temporary record (will be retrieved by GetMergedLineData)
        WorkOrderDetailTemp.Init();
        WorkOrderDetailTemp."Work Order No." := Format(MergedLineCount); // Use this as unique key
        WorkOrderDetailTemp."Customer ID" := WorkOrderDetailRec."Customer ID";
        WorkOrderDetailTemp."Detail No." := WorkOrderDetailRec."Detail No.";
        WorkOrderDetailTemp."Model No." := ModelNumbers[1];
        WorkOrderDetailTemp.Description := WorkOrderDetailRec.Description;
        WorkOrderDetailTemp."Serial No." := WorkOrderDetailRec."Serial No.";
        WorkOrderDetailTemp."Customer Part No." := WorkOrderDetailRec."Customer Part No.";
        WorkOrderDetailTemp."Customer PO No." := WorkOrderDetailRec."Customer PO No.";
        WorkOrderDetailTemp."Order Type" := WorkOrderDetailRec."Order Type";
        WorkOrderDetailTemp."Initial Order Type" := WorkOrderDetailRec."Initial Order Type";
        WorkOrderDetailTemp."Ship Date" := WorkOrderDetailRec."Ship Date";
        WorkOrderDetailTemp."Tool ID" := WorkOrderDetailRec."Tool ID";
        WorkOrderDetailTemp."PO Value" := WorkOrderDetailRec."PO Value";
        // ver.1.0.0.116 - ITDEV 11/17/2025 Copy PO Date to temporary record
        WorkOrderDetailTemp."PO Date" := WorkOrderDetailRec."PO Date";
        // ver.1.0.0.116 - ITDEV 11/15/2025 Copy PO Due Date to temporary record
        WorkOrderDetailTemp."PO Due Date" := WorkOrderDetailRec."PO Due Date";
        // Use provided totals for System Shipments, individual values for non-System
        if WorkOrderDetailRec."System Shipment" then begin
            // Store summed quote price for System Shipments
            WorkOrderDetailTemp.Freightin := TotalPartsQuoted + TotalLaborQuoted;
            WorkOrderDetailTemp."Order Adj." := TotalOrderAdj;
        end
        else begin
            // For non-System Shipments, calculate using WOD screen logic
            WorkOrderDetailRec.CalcFields("Original Parts Price", "Original Labor Price");
            // Calculate Quote Price and Order Adj. same as WOD screen
            if WorkOrderDetailRec.Quote = WorkOrderDetailRec.Quote::Accepted then begin
                WorkOrderDetailTemp.Freightin := WorkOrderDetailRec."Original Parts Price" + WorkOrderDetailRec."Original Labor Price" + WorkOrderDetailRec."Order Adj.";
                WorkOrderDetailTemp."Order Adj." := WorkOrderDetailRec."Order Adj.";
            end
            else if WorkOrderDetailRec.Quote = WorkOrderDetailRec.Quote::"Not Repairable" then begin
                WorkOrderDetailTemp.Freightin := WorkOrderDetailRec."Unrepairable Charge";
                WorkOrderDetailTemp."Order Adj." := 0; // No Order Adj. for Not Repairable
            end
            else begin
                WorkOrderDetailTemp.Freightin := 0;
                WorkOrderDetailTemp."Order Adj." := 0; // No Order Adj. for None/blank Quote
            end;
        end;
        // Store Receive Date in Work Order Date field as workaround
        WorkOrderDetailRec.CalcFields("Receive Date");
        WorkOrderDetailTemp."Work Order Date" := WorkOrderDetailRec."Receive Date";
        WorkOrderDetailTemp."Income Code" := WorkOrderDetailRec."Income Code";
        WorkOrderDetailTemp."Build Ahead" := WorkOrderDetailRec."Build Ahead";
        WorkOrderDetailTemp.Quote := WorkOrderDetailRec.Quote;
        // Store additional model numbers in unused fields for temporary storage
        WorkOrderDetailTemp."Oil Type" := ModelNumbers[2]; // Model No. 2
        WorkOrderDetailTemp.Notes := CopyStr(ModelNumbers[3], 1, MaxStrLen(WorkOrderDetailTemp.Notes)); // Model No. 3
        WorkOrderDetailTemp.Diagnosis := CopyStr(ModelNumbers[4], 1, MaxStrLen(WorkOrderDetailTemp.Diagnosis)); // Model No. 4
        // Store labor hours in global arrays instead of table fields
        StoredLaborHours1[MergedLineCount] := LaborHours[1];
        StoredLaborHours2[MergedLineCount] := LaborHours[2];
        StoredLaborHours3[MergedLineCount] := LaborHours[3];
        StoredLaborHours4[MergedLineCount] := LaborHours[4];
        // Store the original work order number in another field
        WorkOrderDetailTemp."Work Order Master No." := WorkOrderDetailRec."Work Order No.";
        WorkOrderDetailTemp.Insert();
    end;

    local procedure GetMergedLineData(LineNo: Integer)
    begin
        WorkOrderDetailTemp.SetRange("Work Order No.", Format(LineNo));
        if WorkOrderDetailTemp.FindFirst() then begin
            TempCustomerID := WorkOrderDetailTemp."Customer ID";
            TempWorkOrderNo := WorkOrderDetailTemp."Work Order Master No."; // Original Work Order No
            TempModelNo := WorkOrderDetailTemp."Model No.";
            TempModelNo2 := CopyStr(WorkOrderDetailTemp."Oil Type", 1, 20); // Model No. 2
            TempModelNo3 := CopyStr(WorkOrderDetailTemp.Notes, 1, 20); // Model No. 3
            TempModelNo4 := CopyStr(WorkOrderDetailTemp.Diagnosis, 1, 20); // Model No. 4
            TempDescription := WorkOrderDetailTemp.Description;
            TempSerialNo := WorkOrderDetailTemp."Serial No.";
            TempCustomerPartNo := WorkOrderDetailTemp."Customer Part No.";
            TempCustomerPONo := WorkOrderDetailTemp."Customer PO No.";
            TempOrderType := Format(WorkOrderDetailTemp."Order Type");
            TempInitialOrderType := Format(WorkOrderDetailTemp."Initial Order Type");
            // Retrieve Receive Date from Work Order Date field (workaround)
            TempReceiveDate := WorkOrderDetailTemp."Work Order Date";
            // ver.1.0.0.116 - ITDEV 11/17/2025 Retrieve PO Date
            TempPODate := WorkOrderDetailTemp."PO Date";
            // ver.1.0.0.116 - ITDEV 11/13/2025 Retrieve PO Due Date
            TempPODueDate := WorkOrderDetailTemp."PO Due Date";
            TempShipDate := WorkOrderDetailTemp."Ship Date";
            TempToolID := WorkOrderDetailTemp."Tool ID";
            TempPOValue := WorkOrderDetailTemp."PO Value";
            TempQuotePrice := WorkOrderDetailTemp.Freightin; // Retrieve from regular field
            TempOrderAdj := WorkOrderDetailTemp."Order Adj.";
            TempBuildAhead := WorkOrderDetailTemp."Build Ahead";
            TempQuote := WorkOrderDetailTemp.Quote;
            TempIncomeCode := WorkOrderDetailTemp."Income Code";
            // Retrieve labor hours from global arrays
            TempLaborHours1 := StoredLaborHours1[LineNo];
            TempLaborHours2 := StoredLaborHours2[LineNo];
            TempLaborHours3 := StoredLaborHours3[LineNo];
            TempLaborHours4 := StoredLaborHours4[LineNo];
        end;
        WorkOrderDetailTemp.Reset();
    end;

    local procedure IsGroupProcessed(GroupKey: Text): Boolean
    begin
        exit(ProcessedGroups.ContainsKey(GroupKey));
    end;

    local procedure MarkGroupAsProcessed(GroupKey: Text)
    begin
        ProcessedGroups.Set(GroupKey, true);
    end;

    local procedure ExportToExcel()
    var
        RowNo: Integer;
        ColNo: Integer;
        i: Integer;
        ReportCaption: Text;
    begin
        TempExcelBuffer.DeleteAll();
        // Add Report Title with bold formatting
        ReportCaption := 'Advaco Backlog Inquiry Report';
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn(ReportCaption, false, '', true, false, true, '', TempExcelBuffer."Cell Type"::Text);
        // Add Report Generation Date/Time
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('Generated: ' + Format(CurrentDateTime, 0, '<Month,2>/<Day,2>/<Year4> <Hours12,2>:<Minutes,2> <AM/PM>'), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
        // Add Filter Description
        if FilterDescription <> '' then begin
            TempExcelBuffer.NewRow();
            TempExcelBuffer.AddColumn('Filters Applied: ' + FilterDescription, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
        end;
        // Add empty row for spacing
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('', false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
        // Header row
        TempExcelBuffer.NewRow();
        TempExcelBuffer.AddColumn('Customer ID', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Work Order No', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Income Code', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Model No', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Labor Hours 1', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Model No 2', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Labor Hours 2', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Model No 3', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Labor Hours 3', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Model No 4', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Labor Hours 4', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Description', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Customer Part No', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Customer PO No', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Order Type', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Initial Order Type', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('PO Value', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Quote Price', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Order Adj', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Build Ahead', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Quote', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Receive Date', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        // ver.1.0.0.116 - ITDEV 11/17/2025 Adding PO Date column header
        TempExcelBuffer.AddColumn('PO Date', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        // ver.1.0.0.116 - ITDEV 11/13/2025 Adding PO Due Date column header
        TempExcelBuffer.AddColumn('PO Due Date', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        TempExcelBuffer.AddColumn('Total Labor Hours', false, '', true, false, false, '', TempExcelBuffer."Cell Type"::Text);
        // Add data rows (original order - sorting to be implemented in future enhancement)
        for i := 1 to MergedLineCount do begin
            GetMergedLineData(i);
            TempExcelBuffer.NewRow();
            TempExcelBuffer.AddColumn(TempCustomerID, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempWorkOrderNo, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(Format(TempIncomeCode), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempModelNo, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempLaborHours1, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempModelNo2, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempLaborHours2, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempModelNo3, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempLaborHours3, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempModelNo4, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempLaborHours4, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempDescription, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempCustomerPartNo, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempCustomerPONo, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempOrderType, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempInitialOrderType, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(TempPOValue, false, '', false, false, false, '$#,##0.00', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempQuotePrice, false, '', false, false, false, '$#,##0.00', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempOrderAdj, false, '', false, false, false, '$#,##0.00', TempExcelBuffer."Cell Type"::Number);
            TempExcelBuffer.AddColumn(TempBuildAhead, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            TempExcelBuffer.AddColumn(Format(TempQuote), false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            if TempReceiveDate <> 0D then
                TempExcelBuffer.AddColumn(TempReceiveDate, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Date)
            else
                TempExcelBuffer.AddColumn('', false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            // ver.1.0.0.116 - ITDEV 11/17/2025 Adding PO Date data to Excel
            if TempPODate <> 0D then
                TempExcelBuffer.AddColumn(TempPODate, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Date)
            else
                TempExcelBuffer.AddColumn('', false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            // ver.1.0.0.116 - ITDEV 11/13/2025 Adding PO Due Date data to Excel
            if TempPODueDate <> 0D then
                TempExcelBuffer.AddColumn(TempPODueDate, false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Date)
            else
                TempExcelBuffer.AddColumn('', false, '', false, false, false, '', TempExcelBuffer."Cell Type"::Text);
            // Adjust formula to account for title rows: 4 base rows + 1 if filters exist + current data row
            RowNo := 5 + i; // Base: 1(title) + 1(date) + 1(filters/empty) + 1(empty) + 1(header) + current row
            if FilterDescription = '' then RowNo := RowNo - 1; // No filter row if no filters
            TempExcelBuffer.AddColumn('=E' + Format(RowNo) + '+G' + Format(RowNo) + '+I' + Format(RowNo) + '+K' + Format(RowNo), true, '', false, false, false, '', TempExcelBuffer."Cell Type"::Number);
        end;
        TempExcelBuffer.CreateNewBook('Advaco Merge Special Inquiry');
        TempExcelBuffer.WriteSheet('Data', CompanyName, UserId);
        TempExcelBuffer.CloseBook();
        TempExcelBuffer.SetFriendlyFilename('MergeSpecialInquiry_' + Format(Today, 0, '<Year4><Month,2><Day,2>'));
        TempExcelBuffer.OpenExcel();
    end;

    local procedure CalculateLaborHoursFromBOM(ItemNo: Code[20]): Decimal
    var
        BOMComponent: Record "BOM Component";
        Item: Record Item;
        TotalLaborHours: Decimal;
        ResourceCount: Integer;
    begin
        TotalLaborHours := 0;
        ResourceCount := 0;
        if ItemNo = '' then exit(0);
        // First check if the item exists and has Assembly BOM
        if not Item.Get(ItemNo) then begin
            // Debug: Item not found
            // Message('BOM Calc - Item %1 not found', ItemNo);
            exit(0);
        end;
        // Check if the item has Assembly BOM flag set
        Item.CalcFields("Assembly BOM");
        if not Item."Assembly BOM" then begin
            // Debug: No Assembly BOM
            // Message('BOM Calc - Item %1 has no Assembly BOM', ItemNo);
            exit(0);
        end;
        // Get BOM components for the item where Type = Resource
        BOMComponent.SetRange("Parent Item No.", ItemNo);
        BOMComponent.SetRange(Type, BOMComponent.Type::Resource);
        if BOMComponent.FindSet() then begin
            repeat
                TotalLaborHours += BOMComponent."Quantity per";
                ResourceCount += 1;
            until BOMComponent.Next() = 0;
        end;
        // Debug: Show results
        // Message('BOM Calc - Item %1: Found %2 resources, Total Hours: %3', ItemNo, ResourceCount, TotalLaborHours);
        exit(TotalLaborHours);
    end;

    local procedure CollectRecordsForSortedProcessing()
    var
        WorkOrderDetail: Record WorkOrderDetail;
        WorkOrderDetail2: Record WorkOrderDetail;
        TempSortedRecord: Record WorkOrderDetail temporary;
        SystemShipmentGroupKey: Text;
        ProcessedSystemGroups: Dictionary of [Text, Boolean];
        RecordCount: Integer;
        SystemShipmentCount: Integer;
        NonSystemShipmentCount: Integer;
        CollectedSystemGroups: Integer;
        CollectedNonSystem: Integer;
        UniqueCounter: Integer;
    begin
        // Apply all the same filters to both WorkOrderDetail variables
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail);
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail2);
        // Count total records for debugging
        RecordCount := WorkOrderDetail.Count();
        // Count System Shipment records
        WorkOrderDetail.SetRange("System Shipment", true);
        SystemShipmentCount := WorkOrderDetail.Count();
        // Count Non-System Shipment records
        WorkOrderDetail.Reset();
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail);
        WorkOrderDetail.SetRange("System Shipment", false);
        NonSystemShipmentCount := WorkOrderDetail.Count();
        // Reset and collect unique System Shipment groups first
        WorkOrderDetail2.SetRange("System Shipment", true);
        if WorkOrderDetail2.FindSet() then begin
            repeat
                SystemShipmentGroupKey := WorkOrderDetail2."Work Order Master No.";
                // Check if we've already collected this System Shipment group
                if not ProcessedSystemGroups.ContainsKey(SystemShipmentGroupKey) then begin
                    // Add one representative record for this System Shipment group
                    TempSortedRecord := WorkOrderDetail2;
                    TempSortedRecord.Insert();
                    ProcessedSystemGroups.Set(SystemShipmentGroupKey, true);
                    CollectedSystemGroups += 1;
                end;
            until WorkOrderDetail2.Next() = 0;
        end;
        // Collect all non-System Shipment records
        WorkOrderDetail.SetRange("System Shipment", false); // Explicitly set to false
        if WorkOrderDetail.FindSet() then begin
            repeat
                TempSortedRecord := WorkOrderDetail;
                TempSortedRecord.Insert();
                CollectedNonSystem += 1;
            until WorkOrderDetail.Next() = 0;
        end;
        // Copy all collected records to WorkOrderDetailTemp for sorting
        WorkOrderDetailTemp.DeleteAll();
        UniqueCounter := 0;
        if TempSortedRecord.FindSet() then begin
            repeat
                WorkOrderDetailTemp := TempSortedRecord;
                // Assign a unique key to avoid primary key conflicts
                UniqueCounter += 1;
                WorkOrderDetailTemp."Detail No." := CopyStr(Format(UniqueCounter), 1, MaxStrLen(WorkOrderDetailTemp."Detail No."));
                WorkOrderDetailTemp.Insert();
            until TempSortedRecord.Next() = 0;
        end;
    end;

    local procedure ProcessCollectedRecords()
    var
        ModelNumbers: array[4] of Code[20];
        SystemGroupsProcessed: Integer;
        NonSystemProcessed: Integer;
    begin
        // Sort all records by Work Order Master No.
        WorkOrderDetailTemp.SetCurrentKey("Work Order Master No.");
        if WorkOrderDetailTemp.FindSet() then begin
            repeat
                if WorkOrderDetailTemp."System Shipment" then begin
                    // Process as System Shipment group
                    ProcessSystemShipmentGroup(WorkOrderDetailTemp."Work Order Master No.");
                    SystemGroupsProcessed += 1;
                end
                else begin
                    // Process as individual non-System Shipment record
                    Clear(ModelNumbers);
                    ModelNumbers[1] := WorkOrderDetailTemp."Model No.";
                    AddMergedLine(WorkOrderDetailTemp, ModelNumbers);
                    NonSystemProcessed += 1;
                end;
            until WorkOrderDetailTemp.Next() = 0;
        end;
    end;

    local procedure ApplyFiltersToWorkOrderDetail(var WorkOrderDetail: Record WorkOrderDetail)
    begin
        // Apply all the same filters as main processing
        WorkOrderDetail.SetRange("Ship Date", 0D);
        WorkOrderDetail.SetRange(Complete, false); // Only incomplete orders
        if CustomerIDFilter <> '' then WorkOrderDetail.SetRange("Customer ID", CustomerIDFilter);
        if ReceiveDateFilter <> '' then WorkOrderDetail.SetFilter("Receive Date", ReceiveDateFilter);
        if WorkOrderDateFilter <> '' then WorkOrderDetail.SetFilter("Work Order Date", WorkOrderDateFilter);
        if IncomeCodeFilter <> '' then WorkOrderDetail.SetFilter("Income Code", IncomeCodeFilter);
        if ShipToCountyFilter <> '' then WorkOrderDetail.SetFilter("Ship To State", ShipToCountyFilter);
        if CustomerPartNoFilter <> '' then begin
            WorkOrderDetail.SetCurrentKey("Customer Part No.");
            WorkOrderDetail.SetFilter("Customer Part No.", CustomerPartNoFilter);
        end;
        if CustomerPONumberFilter <> '' then WorkOrderDetail.SetFilter("Customer PO No.", CustomerPONumberFilter);
        if QuoteFilter <> '' then ApplyQuoteFilter(WorkOrderDetail);
        if BuildAheadFilter <> '' then ApplyBuildAheadFilter(WorkOrderDetail);
        WorkOrderDetail.SetFilter("Unrepairable Reason", '=0');
        // Filter out records with blank Model No.
        WorkOrderDetail.SetFilter("Model No.", '<>%1', '');
    end;

    local procedure ApplyFiltersToWorkOrderDetailForSystemShipment(var WorkOrderDetail: Record WorkOrderDetail)
    begin
        // Apply all filters except Income Code filter for System Shipment group processing
        // This ensures all members of a qualifying group are included
        WorkOrderDetail.SetRange("Ship Date", 0D);
        WorkOrderDetail.SetRange(Complete, false); // Only incomplete orders
        if CustomerIDFilter <> '' then WorkOrderDetail.SetRange("Customer ID", CustomerIDFilter);
        if ReceiveDateFilter <> '' then WorkOrderDetail.SetFilter("Receive Date", ReceiveDateFilter);
        if WorkOrderDateFilter <> '' then WorkOrderDetail.SetFilter("Work Order Date", WorkOrderDateFilter);
        // Skip Income Code filter for System Shipment groups
        if ShipToCountyFilter <> '' then WorkOrderDetail.SetFilter("Ship To State", ShipToCountyFilter);
        if CustomerPartNoFilter <> '' then begin
            WorkOrderDetail.SetCurrentKey("Customer Part No.");
            WorkOrderDetail.SetFilter("Customer Part No.", CustomerPartNoFilter);
        end;
        if CustomerPONumberFilter <> '' then WorkOrderDetail.SetFilter("Customer PO No.", CustomerPONumberFilter);
        if QuoteFilter <> '' then ApplyQuoteFilter(WorkOrderDetail);
        if BuildAheadFilter <> '' then ApplyBuildAheadFilter(WorkOrderDetail);
        WorkOrderDetail.SetFilter("Unrepairable Reason", '=0');
        // Filter out records with blank Model No.
        WorkOrderDetail.SetFilter("Model No.", '<>%1', '');
    end;

    local procedure ProcessRecordsDirectly()
    var
        WorkOrderDetail: Record WorkOrderDetail;
        ProcessedSystemGroups: Dictionary of [Text, Boolean];
        QualifyingSystemGroups: Dictionary of [Text, Boolean];
        SystemShipmentGroupKey: Text;
        ModelNumbers: array[4] of Code[20];
        TotalRecords: Integer;
        SystemRecords: Integer;
        NonSystemRecords: Integer;
        SystemGroupsProcessed: Integer;
        NonSystemProcessed: Integer;
    begin
        // First pass: Identify System Shipment groups where the record with smallest Order No. matches Income Code filter
        if IncomeCodeFilter <> '' then IdentifyQualifyingSystemGroups(QualifyingSystemGroups);
        // Apply filters and count records
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail);
        TotalRecords := WorkOrderDetail.Count();
        WorkOrderDetail.SetRange("System Shipment", true);
        SystemRecords := WorkOrderDetail.Count();
        WorkOrderDetail.Reset();
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail);
        WorkOrderDetail.SetRange("System Shipment", false);
        NonSystemRecords := WorkOrderDetail.Count();
        // Reset and process all records sorted by Work Order No. (mixed System and Non-System)
        WorkOrderDetail.Reset();
        ApplyFiltersToWorkOrderDetail(WorkOrderDetail);
        WorkOrderDetail.SetCurrentKey("Work Order No."); // Sort by Work Order No.
        if WorkOrderDetail.FindSet() then begin
            repeat
                if WorkOrderDetail."System Shipment" then begin
                    // Handle System Shipment grouping
                    SystemShipmentGroupKey := WorkOrderDetail."Work Order Master No.";
                    if not ProcessedSystemGroups.ContainsKey(SystemShipmentGroupKey) then begin
                        // Only process this System Shipment group if:
                        // 1. No Income Code filter is applied, OR
                        // 2. The record with smallest Order No. in this group matches the Income Code filter
                        if (IncomeCodeFilter = '') or QualifyingSystemGroups.ContainsKey(SystemShipmentGroupKey) then begin
                            ProcessSystemShipmentGroup(SystemShipmentGroupKey);
                            ProcessedSystemGroups.Set(SystemShipmentGroupKey, true);
                            SystemGroupsProcessed += 1;
                        end;
                    end;
                end
                else begin
                    // Handle individual Non-System Shipment record
                    WorkOrderDetail.CalcFields("Parts Quoted", "Labor Quoted", "Receive Date");
                    Clear(ModelNumbers);
                    ModelNumbers[1] := WorkOrderDetail."Model No.";
                    AddMergedLine(WorkOrderDetail, ModelNumbers);
                    NonSystemProcessed += 1;
                end;
            until WorkOrderDetail.Next() = 0;
        end;
    end;

    local procedure BuildFilterDescription()
    var
        FilterParts: List of [Text];
        FilterText: Text;
    begin
        // Always include these base filters
        FilterParts.Add('Ship Date: Not Shipped');
        FilterParts.Add('Complete: false (Incomplete orders only)');
        FilterParts.Add('Unrepairable Reason: Blank (Repairable)');
        FilterParts.Add('Model No.: Not blank');
        // Add user-specified filters only if they have values
        if CustomerIDFilter <> '' then FilterParts.Add('Customer ID: ' + CustomerIDFilter);
        if ReceiveDateFilter <> '' then FilterParts.Add('Receive Date: ' + ReceiveDateFilter);
        if WorkOrderDateFilter <> '' then FilterParts.Add('Work Order Date: ' + WorkOrderDateFilter);
        if IncomeCodeFilter <> '' then FilterParts.Add('Income Code: ' + IncomeCodeFilter);
        if ShipToCountyFilter <> '' then FilterParts.Add('Ship-to State: ' + ShipToCountyFilter);
        if CustomerPartNoFilter <> '' then FilterParts.Add('Customer Part No.: ' + CustomerPartNoFilter);
        if CustomerPONumberFilter <> '' then FilterParts.Add('Customer PO Number: ' + CustomerPONumberFilter);
        if QuoteFilter <> '' then FilterParts.Add('Quote: ' + QuoteFilter);
        if BuildAheadFilter <> '' then FilterParts.Add('Build Ahead: ' + BuildAheadFilter);
        // Build the final filter description
        FilterDescription := '';
        foreach FilterText in FilterParts do begin
            if FilterDescription <> '' then FilterDescription += ', ';
            FilterDescription += FilterText;
        end;
    end;

    local procedure IdentifyQualifyingSystemGroups(var QualifyingSystemGroups: Dictionary of [Text, Boolean])
    var
        WorkOrderDetail: Record WorkOrderDetail;
        FirstRecordWorkOrderDetail: Record WorkOrderDetail;
        SystemShipmentGroupKey: Text;
        ProcessedGroups: Dictionary of [Text, Boolean];
    begin
        // Find System Shipment groups where the record with smallest Order No. matches the Income Code filter
        // Apply filters WITHOUT Income Code first to get all System Shipment groups
        ApplyFiltersToWorkOrderDetailForSystemShipment(WorkOrderDetail);
        WorkOrderDetail.SetRange("System Shipment", true);
        if WorkOrderDetail.FindSet() then begin
            repeat
                SystemShipmentGroupKey := WorkOrderDetail."Work Order Master No.";
                // Only process each group once
                if not ProcessedGroups.ContainsKey(SystemShipmentGroupKey) then begin
                    ProcessedGroups.Set(SystemShipmentGroupKey, true);
                    // Get the record with the smallest Order No. in this System Shipment group
                    FirstRecordWorkOrderDetail.Reset();
                    ApplyFiltersToWorkOrderDetailForSystemShipment(FirstRecordWorkOrderDetail);
                    FirstRecordWorkOrderDetail.SetRange("Work Order Master No.", SystemShipmentGroupKey);
                    FirstRecordWorkOrderDetail.SetRange("System Shipment", true);
                    FirstRecordWorkOrderDetail.SetCurrentKey("Work Order No."); // Sort by Work Order No. to get smallest first
                    if FirstRecordWorkOrderDetail.FindFirst() then begin
                        // Check if this first record matches the Income Code filter
                        if (IncomeCodeFilter = '') or DoesRecordMatchIncomeCodeFilter(FirstRecordWorkOrderDetail) then QualifyingSystemGroups.Set(SystemShipmentGroupKey, true);
                    end;
                end;
            until WorkOrderDetail.Next() = 0;
        end;
    end;

    local procedure DoesRecordMatchIncomeCodeFilter(WorkOrderDetailRec: Record WorkOrderDetail): Boolean
    var
        TempWorkOrderDetail: Record WorkOrderDetail temporary;
    begin
        // Create a temporary record to test against the Income Code filter
        TempWorkOrderDetail := WorkOrderDetailRec;
        TempWorkOrderDetail.Insert();
        // Apply the Income Code filter to the temporary record
        if IncomeCodeFilter <> '' then TempWorkOrderDetail.SetFilter("Income Code", IncomeCodeFilter);
        // Return true if the record passes the filter
        exit(not TempWorkOrderDetail.IsEmpty());
    end;

    local procedure ApplyQuoteFilter(var WorkOrderDetail: Record WorkOrderDetail)
    var
        QuoteFilterOptions: List of [Text];
        QuoteFilterValue: Text;
        FilterString: Text;
        i: Integer;
    begin
        // Parse the QuoteFilter string which can be like "None|Accepted"
        QuoteFilterOptions := QuoteFilter.Split('|');
        FilterString := '';
        for i := 1 to QuoteFilterOptions.Count() do begin
            QuoteFilterOptions.Get(i, QuoteFilterValue);
            QuoteFilterValue := QuoteFilterValue.Trim();
            if FilterString <> '' then FilterString += '|';
            // Convert readable names back to enum values
            case QuoteFilterValue of
                'None':
                    FilterString += '" "'; // Empty value for None option
                'Accepted':
                    FilterString += 'Accepted';
                'Not Repairable':
                    FilterString += '"Not Repairable"';
            end;
        end;
        if FilterString <> '' then WorkOrderDetail.SetFilter(Quote, FilterString);
    end;

    local procedure ApplyBuildAheadFilter(var WorkOrderDetail: Record WorkOrderDetail)
    var
        BuildAheadFilterOptions: List of [Text];
        BuildAheadFilterValue: Text;
        FilterString: Text;
        i: Integer;
    begin
        // Parse the BuildAheadFilter string which can be like "Yes|No"
        BuildAheadFilterOptions := BuildAheadFilter.Split('|');
        FilterString := '';
        for i := 1 to BuildAheadFilterOptions.Count() do begin
            BuildAheadFilterOptions.Get(i, BuildAheadFilterValue);
            BuildAheadFilterValue := BuildAheadFilterValue.Trim();
            if FilterString <> '' then FilterString += '|';
            // Convert readable names back to boolean values
            case BuildAheadFilterValue of
                'Yes':
                    FilterString += 'true';
                'No':
                    FilterString += 'false';
            end;
        end;
        if FilterString <> '' then WorkOrderDetail.SetFilter("Build Ahead", FilterString);
    end;
}
