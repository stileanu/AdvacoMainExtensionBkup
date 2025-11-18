report 50213 "Tax Exempt Cert. List"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Tax Exempt Certificate List';
    DefaultLayout = RDLC;
    RDLCLayout = './Reports/TaxExemptCertList.rdl';

    dataset
    {
        dataitem("Tax Exempt Certificate"; "Tax Exempt Certificate")
        {
            RequestFilterFields = "Customer No.", "Ship-to Code", "Certificate Type", Status, "Expiration Date", "Authority State";

            trigger OnPreDataItem()
            begin
                // This dataitem is used only for SetTableView compatibility when run from list pages
                // The actual data processing is done in the Unified buffer
                CurrReport.Break();
            end;
        }
        dataitem("Unified Tax Exempt Cert Buffer"; "Unified Tax Exempt Cert Buffer")
        {
            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle; ReportTitle)
            {
            }
            column(PrintDate; Format(Today, 0, '<Month,2>/<Day,2>/<Year4>'))
            {
            }
            column(EntryNo; "Source Entry No.")
            {
            }
            column(CertificateType_Source; "Certificate Type")
            {
            }
            column(CustomerNo; "Customer No.")
            {
            }
            column(CustomerName; "Customer Name")
            {
            }
            column(ShipToCode; "Ship-to Code")
            {
            }
            column(ShipToName; "Ship-to Name")
            {
            }
            column(CertificateNo; "Certificate No.")
            {
            }
            column(CertificateType; "Certificate Type")
            {
            }
            column(IssueDate; Format("Issue Date", 0, '<Month,2>/<Day,2>/<Year4>'))
            {
            }
            column(ExpirationDate; Format("Expiration Date", 0, '<Month,2>/<Day,2>/<Year4>'))
            {
            }
            column(AuthorityState; "Authority State")
            {
            }
            column(Status; Status)
            {
            }
            column(IsExpired; "Is Expired")
            {
            }
            column(DocumentFileName; "Document File Name")
            {
            }
            column(Notes; Notes)
            {
            }
            trigger OnPreDataItem()
            begin
                ReportTitle:='Tax Exempt Certificate List';
                if GetFilters <> '' then ReportTitle:=ReportTitle + ' - ' + GetFilters;
                LoadCertificates();
            end;
        }
    }
    requestpage
    {
        AboutTitle = 'Tax Exempt Certificate List';
        AboutText = 'This report shows a list of tax exempt certificates with their details and status.';

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(IncludeExpired; IncludeExpired)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Certificates';
                        ToolTip = 'Specifies whether to include expired certificates in the report.';
                    }
                    field(ShowOnlyValid; ShowOnlyValid)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Only Valid Certificates';
                        ToolTip = 'Specifies whether to show only valid (verified and not expired) certificates.';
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
                    Caption = 'Preview';
                    Image = View;
                    ToolTip = 'Preview the report.';

                    trigger OnAction()
                    begin
                        CurrReport.RunModal();
                    end;
                }
            }
        }
        trigger OnOpenPage()
        begin
            IncludeExpired:=false;
            ShowOnlyValid:=false;
        end;
    }
    trigger OnPreReport()
    begin
    // Filters will be applied in LoadCertificates procedure
    end;
    var ReportTitle: Text;
    IncludeExpired: Boolean;
    ShowOnlyValid: Boolean;
    local procedure LoadCertificates()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        LineNo: Integer;
    begin
        "Unified Tax Exempt Cert Buffer".Reset();
        "Unified Tax Exempt Cert Buffer".DeleteAll();
        LineNo:=0;
        // Load Customer-Level Certificates (Ship-to Code must be empty)
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Ship-to Code", ''); // Only customer-level certificates
        // Copy filters from the main dataitem if they exist (for SetTableView compatibility)
        // but preserve our Ship-to Code filter
        CopyFiltersExceptShipToCode(TaxExemptCert);
        ApplyFiltersToTaxExemptCert(TaxExemptCert);
        if TaxExemptCert.FindSet()then repeat LineNo+=1;
                "Unified Tax Exempt Cert Buffer".Init();
                "Unified Tax Exempt Cert Buffer"."Entry No.":=LineNo;
                "Unified Tax Exempt Cert Buffer"."Certificate Type":='Customer';
                "Unified Tax Exempt Cert Buffer"."Source Entry No.":=TaxExemptCert."Entry No.";
                "Unified Tax Exempt Cert Buffer"."Customer No.":=TaxExemptCert."Customer No.";
                "Unified Tax Exempt Cert Buffer"."Customer Name":=TaxExemptCert."Customer Name";
                "Unified Tax Exempt Cert Buffer"."Ship-to Code":=''; // Always empty for customer-level certificates
                "Unified Tax Exempt Cert Buffer"."Ship-to Name":='';
                "Unified Tax Exempt Cert Buffer"."Certificate No.":=TaxExemptCert."Certificate No.";
                "Unified Tax Exempt Cert Buffer"."Issue Date":=TaxExemptCert."Issue Date";
                "Unified Tax Exempt Cert Buffer"."Expiration Date":=TaxExemptCert."Expiration Date";
                "Unified Tax Exempt Cert Buffer"."Authority State":=TaxExemptCert."Authority State";
                "Unified Tax Exempt Cert Buffer".Status:=Format(TaxExemptCert.Status);
                "Unified Tax Exempt Cert Buffer"."Is Expired":=TaxExemptCert."Is Expired";
                "Unified Tax Exempt Cert Buffer"."Document File Name":=TaxExemptCert."Document File Name";
                "Unified Tax Exempt Cert Buffer"."Has Document":=TaxExemptCert."Certificate Document".HasValue;
                "Unified Tax Exempt Cert Buffer"."Source Table":=Database::"Tax Exempt Certificate";
                "Unified Tax Exempt Cert Buffer".Notes:=TaxExemptCert.Notes;
                "Unified Tax Exempt Cert Buffer".Insert();
            until TaxExemptCert.Next() = 0;
        // Load Ship-to specific certificates from Tax Exempt Certificate table
        TaxExemptCert.Reset();
        TaxExemptCert.SetFilter("Ship-to Code", '<>%1', ''); // Only ship-to specific certificates
        // Copy filters from the main dataitem if they exist (for SetTableView compatibility)
        // but preserve our Ship-to Code filter
        CopyFiltersExceptShipToCode(TaxExemptCert);
        ApplyFiltersToTaxExemptCert(TaxExemptCert);
        if TaxExemptCert.FindSet()then repeat LineNo+=1;
                "Unified Tax Exempt Cert Buffer".Init();
                "Unified Tax Exempt Cert Buffer"."Entry No.":=LineNo;
                "Unified Tax Exempt Cert Buffer"."Certificate Type":='Ship-to (Legacy)';
                "Unified Tax Exempt Cert Buffer"."Source Entry No.":=TaxExemptCert."Entry No.";
                "Unified Tax Exempt Cert Buffer"."Customer No.":=TaxExemptCert."Customer No.";
                "Unified Tax Exempt Cert Buffer"."Customer Name":=TaxExemptCert."Customer Name";
                "Unified Tax Exempt Cert Buffer"."Ship-to Code":=TaxExemptCert."Ship-to Code";
                "Unified Tax Exempt Cert Buffer"."Ship-to Name":=TaxExemptCert."Ship-to Name";
                "Unified Tax Exempt Cert Buffer"."Certificate No.":=TaxExemptCert."Certificate No.";
                "Unified Tax Exempt Cert Buffer"."Issue Date":=TaxExemptCert."Issue Date";
                "Unified Tax Exempt Cert Buffer"."Expiration Date":=TaxExemptCert."Expiration Date";
                "Unified Tax Exempt Cert Buffer"."Authority State":=TaxExemptCert."Authority State";
                "Unified Tax Exempt Cert Buffer".Status:=Format(TaxExemptCert.Status);
                "Unified Tax Exempt Cert Buffer"."Is Expired":=TaxExemptCert."Is Expired";
                "Unified Tax Exempt Cert Buffer"."Document File Name":=TaxExemptCert."Document File Name";
                "Unified Tax Exempt Cert Buffer"."Has Document":=TaxExemptCert."Certificate Document".HasValue;
                "Unified Tax Exempt Cert Buffer"."Source Table":=Database::"Tax Exempt Certificate";
                "Unified Tax Exempt Cert Buffer".Notes:=TaxExemptCert.Notes;
                "Unified Tax Exempt Cert Buffer".Insert();
            until TaxExemptCert.Next() = 0;
        // Load Ship-to Certificates from dedicated Ship-to table
        ShipToTaxExemptCert.Reset();
        // Copy filters from the main dataitem if they exist (for SetTableView compatibility)
        CopyFiltersToShipToTable(ShipToTaxExemptCert);
        ApplyFiltersToShipToTaxExemptCert(ShipToTaxExemptCert);
        if ShipToTaxExemptCert.FindSet()then repeat LineNo+=1;
                "Unified Tax Exempt Cert Buffer".Init();
                "Unified Tax Exempt Cert Buffer"."Entry No.":=LineNo;
                "Unified Tax Exempt Cert Buffer"."Certificate Type":='Ship-to';
                "Unified Tax Exempt Cert Buffer"."Source Entry No.":=ShipToTaxExemptCert."Entry No.";
                "Unified Tax Exempt Cert Buffer"."Customer No.":=ShipToTaxExemptCert."Customer No.";
                "Unified Tax Exempt Cert Buffer"."Customer Name":=ShipToTaxExemptCert."Customer Name";
                "Unified Tax Exempt Cert Buffer"."Ship-to Code":=ShipToTaxExemptCert."Ship-to Code";
                "Unified Tax Exempt Cert Buffer"."Ship-to Name":=ShipToTaxExemptCert."Ship-to Name";
                "Unified Tax Exempt Cert Buffer"."Certificate No.":=ShipToTaxExemptCert."Certificate No.";
                "Unified Tax Exempt Cert Buffer"."Issue Date":=ShipToTaxExemptCert."Issue Date";
                "Unified Tax Exempt Cert Buffer"."Expiration Date":=ShipToTaxExemptCert."Expiration Date";
                "Unified Tax Exempt Cert Buffer"."Authority State":=ShipToTaxExemptCert."Authority State";
                "Unified Tax Exempt Cert Buffer".Status:=Format(ShipToTaxExemptCert.Status);
                "Unified Tax Exempt Cert Buffer"."Is Expired":=ShipToTaxExemptCert."Is Expired";
                "Unified Tax Exempt Cert Buffer"."Document File Name":=ShipToTaxExemptCert."Document File Name";
                "Unified Tax Exempt Cert Buffer"."Has Document":=ShipToTaxExemptCert."Certificate Document".HasValue;
                "Unified Tax Exempt Cert Buffer"."Source Table":=Database::"Ship-to Tax Exempt Certificate";
                "Unified Tax Exempt Cert Buffer".Notes:=ShipToTaxExemptCert.Notes;
                "Unified Tax Exempt Cert Buffer".Insert();
            until ShipToTaxExemptCert.Next() = 0;
        if "Unified Tax Exempt Cert Buffer".FindFirst()then;
    end;
    local procedure ApplyFiltersToTaxExemptCert(var TaxExemptCert: Record "Tax Exempt Certificate")
    begin
        if not IncludeExpired then TaxExemptCert.SetRange("Is Expired", false);
        if ShowOnlyValid then begin
            TaxExemptCert.SetRange(Status, TaxExemptCert.Status::Verified);
            TaxExemptCert.SetRange("Is Expired", false);
        end;
    end;
    local procedure ApplyFiltersToShipToTaxExemptCert(var ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate")
    begin
        if not IncludeExpired then ShipToTaxExemptCert.SetRange("Is Expired", false);
        if ShowOnlyValid then begin
            ShipToTaxExemptCert.SetRange(Status, ShipToTaxExemptCert.Status::Verified);
            ShipToTaxExemptCert.SetRange("Is Expired", false);
        end;
    end;
    local procedure CopyFiltersExceptShipToCode(var TaxExemptCert: Record "Tax Exempt Certificate")
    begin
        // Copy all filters from the main dataitem except Ship-to Code to preserve our specific filters
        // Copy individual field filters while preserving Ship-to Code filter
        if "Tax Exempt Certificate".GetFilter("Customer No.") <> '' then TaxExemptCert.SetFilter("Customer No.", "Tax Exempt Certificate".GetFilter("Customer No."));
        if "Tax Exempt Certificate".GetFilter("Certificate Type") <> '' then TaxExemptCert.SetFilter("Certificate Type", "Tax Exempt Certificate".GetFilter("Certificate Type"));
        if "Tax Exempt Certificate".GetFilter(Status) <> '' then TaxExemptCert.SetFilter(Status, "Tax Exempt Certificate".GetFilter(Status));
        if "Tax Exempt Certificate".GetFilter("Expiration Date") <> '' then TaxExemptCert.SetFilter("Expiration Date", "Tax Exempt Certificate".GetFilter("Expiration Date"));
        if "Tax Exempt Certificate".GetFilter("Authority State") <> '' then TaxExemptCert.SetFilter("Authority State", "Tax Exempt Certificate".GetFilter("Authority State"));
    end;
    local procedure CopyFiltersToShipToTable(var ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate")
    begin
        // Copy filters from the main dataitem to Ship-to table (field names should match)
        // Copy individual field filters to Ship-to table
        if "Tax Exempt Certificate".GetFilter("Customer No.") <> '' then ShipToTaxExemptCert.SetFilter("Customer No.", "Tax Exempt Certificate".GetFilter("Customer No."));
        if "Tax Exempt Certificate".GetFilter("Ship-to Code") <> '' then ShipToTaxExemptCert.SetFilter("Ship-to Code", "Tax Exempt Certificate".GetFilter("Ship-to Code"));
        if "Tax Exempt Certificate".GetFilter("Certificate Type") <> '' then ShipToTaxExemptCert.SetFilter("Certificate Type", "Tax Exempt Certificate".GetFilter("Certificate Type"));
        if "Tax Exempt Certificate".GetFilter(Status) <> '' then ShipToTaxExemptCert.SetFilter(Status, "Tax Exempt Certificate".GetFilter(Status));
        if "Tax Exempt Certificate".GetFilter("Expiration Date") <> '' then ShipToTaxExemptCert.SetFilter("Expiration Date", "Tax Exempt Certificate".GetFilter("Expiration Date"));
        if "Tax Exempt Certificate".GetFilter("Authority State") <> '' then ShipToTaxExemptCert.SetFilter("Authority State", "Tax Exempt Certificate".GetFilter("Authority State"));
    end;
}
