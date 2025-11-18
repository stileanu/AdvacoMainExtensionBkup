report 61010 "Advaco Revenue by County"
{
    ApplicationArea = All;
    Caption = 'Advaco Revenue by County';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Reports/61010_RevenueByCountyDetail.rdl';
    WordMergeDataItem = "Sales Invoice Header";

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            RequestFilterFields = "Posting Date", "Sell-to Customer No.", "Bill-to Customer No.";

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle; 'Advaco Revenue by County Report')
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
            column(CountyName; "Bill-to County")
            {
            }
            column(ExcelTabName; 'State ' + "Bill-to County")
            {
                IncludeCaption = false;
            }
            column(CountyTotalAmount; CountyTotalAmount)
            {
            }
            column(CountyTotalAmountIncludingVAT; CountyTotalAmountIncludingVAT)
            {
            }
            column(CountyTotalTaxAmount; CountyTotalTaxAmount)
            {
            }
            column(ShowCountyHeader; ShowCountyHeader)
            {
            }
            column(ShowCountyFooter; ShowCountyFooter)
            {
            }
            column(InvoiceNo; "No.")
            {
            }
            column(InvoiceDate; "Posting Date")
            {
            }
            column(CustomerNo; "Bill-to Customer No.")
            {
            }
            column(CustomerName; "Bill-to Name")
            {
            }
            column(CustomerCity; "Bill-to City")
            {
            }
            column(CustomerCounty; "Bill-to County")
            {
            }
            column(InvoiceAmount; Amount)
            {
            }
            column(InvoiceAmountIncludingVAT; "Amount Including VAT")
            {
            }
            column(TaxAmount; "Amount Including VAT" - Amount)
            {
            }
            column(SalespersonCode; "Salesperson Code")
            {
            }
            column(TaxLiable; "Tax Liable")
            {
            }
            column(TaxExemptionNo; "Tax Exemption No.")
            {
            }
            column(HasTaxExemptCert; HasTaxExemptCert)
            {
            }
            column(TaxExemptCertNo; TaxExemptCertNo)
            {
            }
            column(TaxExemptStatus; TaxExemptStatus)
            {
            }
            column(WorkOrderNo; "Order No.")
            {
            }
            column(CustomerPONo; "Your Reference")
            {
            }
            trigger OnPreDataItem()
            begin
                // Sort by county (state) first, then by posting date and invoice number for consistent grouping
                SetCurrentKey("Bill-to County", "Posting Date", "No.");
                SetRange("Posting Date", StartDate, EndDate);
                // Initialize grouping variables
                CurrentCounty := '';
                PreviousCounty := '';
                CountyTotalAmount := 0;
                CountyTotalAmountIncludingVAT := 0;
                CountyTotalTaxAmount := 0;
            end;

            trigger OnAfterGetRecord()
            begin
                GetTaxExemptInfo();
                // SSRS handles all grouping - AL just provides the data
                CurrentCounty := "Bill-to County";
                // Keep these for compatibility but not used in current RDL structure
                ShowCountyHeader := false;
                ShowCountyFooter := false;
                CountyTotalAmount := 0;
                CountyTotalAmountIncludingVAT := 0;
                CountyTotalTaxAmount := 0;
            end;

            trigger OnPostDataItem()
            begin
                // SSRS grouping handles all the footer logic now
                // No additional processing needed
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
                    Caption = 'Options';

                    field(StartDateField; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the start date for the revenue period.';
                    }
                    field(EndDateField; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for the revenue period.';
                    }
                    field(TaxExemptFilterField; TaxExemptFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Tax Exempt Filter';
                        ToolTip = 'Filter by tax exempt status: All records, Tax Exempt Only, Taxable Only, or With Tax Exempt Certificates.';
                    }
                    field(IncludeExpiredCertsField; IncludeExpiredCerts)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Certificates';
                        ToolTip = 'Include customers with expired tax exempt certificates.';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            if StartDate = 0D then StartDate := CalcDate('-1Y', Today);
            if EndDate = 0D then EndDate := Today;
        end;
    }
    var
        StartDate: Date;
        EndDate: Date;
        TaxExemptFilter: Enum "Tax Exempt Filter Option";
        IncludeExpiredCerts: Boolean;
        FilterDescription: Text[250];
        HasTaxExemptCert: Boolean;
        TaxExemptCertNo: Code[30];
        TaxExemptStatus: Text[20];
        TaxExemptExpiration: Date;
        TaxExemptType: Text[30];
        TaxExemptAuthority: Text[100];
        CountyTotalAmount: Decimal;
        CountyTotalAmountIncludingVAT: Decimal;
        CountyTotalTaxAmount: Decimal;
        ShowCountyHeader: Boolean;
        ShowCountyFooter: Boolean;
        CurrentCounty: Text[30];
        PreviousCounty: Text[30];

    trigger OnPreReport()
    begin
        FilterDescription := "Sales Invoice Header".GetFilters;
        if FilterDescription = '' then FilterDescription := 'No filters applied';
    end;

    local procedure GetTaxExemptInfo()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        Customer: Record Customer;
    begin
        Clear(HasTaxExemptCert);
        Clear(TaxExemptCertNo);
        Clear(TaxExemptStatus);
        Clear(TaxExemptExpiration);
        Clear(TaxExemptType);
        Clear(TaxExemptAuthority);
        // Check customer-level certificates first
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Customer No.", "Sales Invoice Header"."Bill-to Customer No.");
        TaxExemptCert.SetFilter(Status, '<>%1', TaxExemptCert.Status::Rejected);
        if not IncludeExpiredCerts then TaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        if TaxExemptCert.FindFirst() then begin
            HasTaxExemptCert := true;
            TaxExemptCertNo := TaxExemptCert."Certificate No.";
            TaxExemptStatus := Format(TaxExemptCert.Status);
            TaxExemptExpiration := TaxExemptCert."Expiration Date";
            TaxExemptType := Format(TaxExemptCert."Exemption Type");
            TaxExemptAuthority := TaxExemptCert."Authority State";
            exit;
        end;
        // Check ship-to level certificates
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetRange("Customer No.", "Sales Invoice Header"."Bill-to Customer No.");
        ShipToTaxExemptCert.SetRange("Ship-to Code", "Sales Invoice Header"."Ship-to Code");
        ShipToTaxExemptCert.SetFilter(Status, '<>%1', ShipToTaxExemptCert.Status::Rejected);
        if not IncludeExpiredCerts then ShipToTaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        if ShipToTaxExemptCert.FindFirst() then begin
            HasTaxExemptCert := true;
            TaxExemptCertNo := ShipToTaxExemptCert."Certificate No.";
            TaxExemptStatus := Format(ShipToTaxExemptCert.Status);
            TaxExemptExpiration := ShipToTaxExemptCert."Expiration Date";
            TaxExemptType := Format(ShipToTaxExemptCert."Exemption Type");
            TaxExemptAuthority := ShipToTaxExemptCert."Authority State";
        end;
    end;
}
