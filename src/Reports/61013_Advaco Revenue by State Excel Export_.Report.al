report 61013 "Advaco Revenue State Export"
{
    ApplicationArea = All;
    Caption = 'Advaco Revenue State Export';
    UsageCategory = ReportsAndAnalysis;
    ProcessingOnly = true;

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            RequestFilterFields = "Posting Date", "Sell-to Customer No.", "Bill-to Customer No.";

            trigger OnPreDataItem()
            begin
                SetCurrentKey("Bill-to County", "Posting Date", "No.");
                SetRange("Posting Date", StartDate, EndDate);
                // Get unique list of counties (states)
                Clear(StateCodeList);
                if FindSet() then begin
                    repeat
                        if not StateCodeList.Contains("Bill-to County") then StateCodeList.Add("Bill-to County");
                    until Next() = 0;
                end;
            end;

            trigger OnAfterGetRecord()
            begin
                // This dataitem is just used to collect unique counties
                // Actual processing is done in OnPostReport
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
                    Caption = 'Export Options';

                    field(StartDate; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Specify the start date for the report period.';
                    }
                    field(EndDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specify the end date for the report period.';
                    }
                    field(ExportFormat; ExportFormat)
                    {
                        ApplicationArea = All;
                        Caption = 'Export Format';
                        ToolTip = 'Choose how to export the data.';
                    }
                    field(IncludeExpiredCerts; IncludeExpiredCerts)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Tax Exempt Certificates';
                        ToolTip = 'Include customers with expired tax exempt certificates in the analysis.';
                    }
                    field(TaxExemptFilter; TaxExemptFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Tax Exempt Filter';
                        ToolTip = 'Filter records based on tax exempt status.';
                    }
                }
            }
        }
        actions
        {
            area(Processing)
            {
                action(Preview)
                {
                    ApplicationArea = All;
                    Caption = 'Preview States';
                    ToolTip = 'Preview which states will be included in the export.';

                    trigger OnAction()
                    begin
                        PreviewStates();
                    end;
                }
            }
        }
    }
    var
        StateCountyRec: Record "Integer" temporary;
        StateList: List of [Text];
        StartDate: Date;
        EndDate: Date;
        IncludeExpiredCerts: Boolean;
        TaxExemptFilter: Enum "Tax Exempt Filter Option";
        ExportFormat: Option "Separate Files","Single File with Multiple Sheets";
        StateCodeList: List of [Text];

    trigger OnInitReport()
    begin
        StartDate := CalcDate('<-1Y>', Today);
        EndDate := Today;
        TaxExemptFilter := TaxExemptFilter::All;
        ExportFormat := ExportFormat::"Single File with Multiple Sheets";
    end;

    trigger OnPostReport()
    begin
        case ExportFormat of
            ExportFormat::"Separate Files":
                ExportSeparateFiles();
            ExportFormat::"Single File with Multiple Sheets":
                ExportCombinedFile();
        end;
    end;

    local procedure ExportSeparateFiles()
    var
        TempBlob: Codeunit "Temp Blob";
        FileManagement: Codeunit "File Management";
        InStr: InStream;
        OutStr: OutStream;
        FileName: Text;
        StateCode: Text;
        ReportParameters: Text;
        i: Integer;
    begin
        for i := 1 to StateCodeList.Count do begin
            StateCode := StateCodeList.Get(i);
            // Set parameters for individual state report
            ReportParameters := '<?xml version="1.0" encoding="utf-8"?>' + '<ReportParameters>' + '<DataItems>' + '<DataItem name="Sales Invoice Header">Bill-to County: ' + StateCode + '</DataItem>' + '</DataItems>' + '<Options>' + '<Field name="StartDate">' + Format(StartDate) + '</Field>' + '<Field name="EndDate">' + Format(EndDate) + '</Field>' + '<Field name="IncludeExpiredCerts">' + Format(IncludeExpiredCerts) + '</Field>' + '<Field name="TaxExemptFilter">' + Format(TaxExemptFilter) + '</Field>' + '</Options>' + '</ReportParameters>';
            // Generate report for this state
            Clear(TempBlob);
            TempBlob.CreateOutStream(OutStr);
            if Report.SaveAs(Report::"Advaco Revenue by County", ReportParameters, ReportFormat::Excel, OutStr) then begin
                TempBlob.CreateInStream(InStr);
                FileName := 'Revenue_by_County_' + StateCode + '_' + Format(StartDate, 0, '<Year4><Month,2><Day,2>') + '_' + Format(EndDate, 0, '<Year4><Month,2><Day,2>') + '.xlsx';
                FileManagement.BLOBExportWithEncoding(TempBlob, FileName, true, TextEncoding::UTF8);
            end;
        end;
        Message('Export completed. %1 files created for individual states.', StateCodeList.Count);
    end;

    local procedure ExportCombinedFile()
    begin
        // For combined file, we'll create instructions for manual process
        Message('To create a combined Excel file with separate tabs for each state:\n\n' + '1. Run the "Advaco Revenue by County" report\n' + '2. Filter by each state individually\n' + '3. Export each filtered result to Excel\n' + '4. Copy worksheets into a single workbook\n\n' + 'States found in your data: %1', GetStateListText());
    end;

    local procedure PreviewStates()
    var
        StateListText: Text;
    begin
        StateListText := GetStateListText();
        if StateListText = '' then
            Message('No invoices found for the specified date range.')
        else
            Message('States that will be included in export:\n\n%1', StateListText);
    end;

    local procedure GetStateListText(): Text
    var
        StateListText: Text;
        i: Integer;
    begin
        for i := 1 to StateCodeList.Count do begin
            if StateListText <> '' then StateListText += '\n';
            StateListText += '• ' + StateCodeList.Get(i);
        end;
        exit(StateListText);
    end;
}
