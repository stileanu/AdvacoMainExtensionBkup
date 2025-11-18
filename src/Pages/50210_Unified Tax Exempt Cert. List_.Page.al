page 50210 "Unified Tax Exempt Cert. List"
{
    Caption = 'All Tax Exempt Certificates';
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Unified Tax Exempt Cert Buffer";
    SourceTableTemporary = true;
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                field("Certificate Type"; Rec."Certificate Type")
                {
                    Caption = 'Certificate Type';
                    Width = 15;
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether this is a Customer-level or Ship-to level certificate.';
                }
                field("Entry No."; Rec."Source Entry No.")
                {
                    Caption = 'Entry No.';
                    Width = 8;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number of the certificate.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    Caption = 'Customer No.';
                    Width = 12;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer number.';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    Caption = 'Customer Name';
                    Width = 20;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer name.';
                }
                field("Ship-to Code"; Rec."Ship-to Code")
                {
                    Caption = 'Ship-to Code';
                    Width = 10;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to code. Empty for customer-level certificates.';
                }
                field("Ship-to Name"; Rec."Ship-to Name")
                {
                    Caption = 'Ship-to Name';
                    Width = 20;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to name.';
                }
                field("Certificate No."; Rec."Certificate No.")
                {
                    Caption = 'Certificate No.';
                    Width = 15;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the certificate number.';
                }
                field("Issue Date"; Rec."Issue Date")
                {
                    Caption = 'Issue Date';
                    Width = 10;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the issue date of the certificate.';
                }
                field("Expiration Date"; Rec."Expiration Date")
                {
                    Caption = 'Expiration Date';
                    Width = 10;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the expiration date of the certificate.';
                }
                field("Authority State"; Rec."Authority State")
                {
                    Caption = 'Authority State';
                    Width = 10;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the state that issued the certificate.';
                }
                field("Status"; Rec.Status)
                {
                    Caption = 'Status';
                    Width = 10;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the certificate.';
                }
                field("Is Expired"; Rec."Is Expired")
                {
                    Caption = 'Is Expired';
                    Width = 8;
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether the certificate is expired.';
                }
                field("Document File Name"; Rec."Document File Name")
                {
                    Caption = 'Document File Name';
                    Width = 20;
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the uploaded certificate document. Empty if no document is attached.';
                }
                field("Has Document"; Rec."Has Document")
                {
                    Caption = 'Has Document';
                    Width = 8;
                    ApplicationArea = All;
                    ToolTip = 'Specifies whether a certificate document is attached.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Filter by Customer")
            {
                Caption = 'Filter by Customer';
                Image = FilterLines;
                ApplicationArea = All;
                ToolTip = 'Filter certificates to show only those for a specific customer.';

                trigger OnAction()
                var
                    Customer: Record Customer;
                begin
                    if Page.RunModal(Page::"Customer List", Customer) = Action::LookupOK then begin
                        CustomerFilter:=Customer."No.";
                        LoadCertificates('ALL');
                    end;
                end;
            }
            action("Clear Filter")
            {
                Caption = 'Clear Filter';
                Image = ClearFilter;
                ApplicationArea = All;
                ToolTip = 'Clear the customer filter to show all certificates.';

                trigger OnAction()
                begin
                    CustomerFilter:='';
                    LoadCertificates('ALL');
                end;
            }
            action("View Customer Certificates")
            {
                Caption = 'View Customer Certificates';
                Image = Certificate;
                ApplicationArea = All;
                ToolTip = 'View customer-level certificates only.';

                trigger OnAction()
                begin
                    LoadCertificates('CUSTOMER');
                end;
            }
            action("View Ship-to Certificates")
            {
                Caption = 'View Ship-to Certificates';
                Image = Shipment;
                ApplicationArea = All;
                ToolTip = 'View ship-to level certificates only.';

                trigger OnAction()
                begin
                    LoadCertificates('SHIPTO');
                end;
            }
            action("View All Certificates")
            {
                Caption = 'View All Certificates';
                Image = ShowList;
                ApplicationArea = All;
                ToolTip = 'View all certificates (both customer-level and ship-to level).';

                trigger OnAction()
                begin
                    LoadCertificates('ALL');
                end;
            }
            action("Refresh")
            {
                Caption = 'Refresh';
                Image = Refresh;
                ApplicationArea = All;
                ToolTip = 'Refresh the certificate list.';

                trigger OnAction()
                begin
                    LoadCertificates(CurrentFilter);
                end;
            }
        }
        area(Navigation)
        {
            action("Open Customer Certificate")
            {
                Caption = 'Open Customer Certificate';
                Image = Edit;
                ApplicationArea = All;
                ToolTip = 'Open the selected customer certificate for editing.';
                Enabled = IsCustomerCertificate;

                trigger OnAction()
                var
                    TaxExemptCert: Record "Tax Exempt Certificate";
                begin
                    if not IsCustomerCertificate then exit;
                    if TaxExemptCert.Get(Rec."Source Entry No.")then Page.RunModal(Page::"Tax Exempt Certificate Card", TaxExemptCert);
                end;
            }
            action("Open Ship-to Certificate")
            {
                Caption = 'Open Ship-to Certificate';
                Image = Edit;
                ApplicationArea = All;
                ToolTip = 'Open the selected ship-to certificate for editing.';
                Enabled = IsShipToCertificate;

                trigger OnAction()
                var
                    TaxExemptCert: Record "Tax Exempt Certificate";
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    if not IsShipToCertificate then exit;
                    if Rec."Certificate Type" = 'Ship-to (Legacy)' then begin
                        if TaxExemptCert.Get(Rec."Source Entry No.")then Page.RunModal(Page::"Tax Exempt Certificate Card", TaxExemptCert);
                    end
                    else if Rec."Certificate Type" = 'Ship-to' then begin
                            if ShipToTaxExemptCert.Get(Rec."Source Entry No.")then Page.RunModal(Page::"Ship-to Tax Exempt Cert. Card", ShipToTaxExemptCert);
                        end;
                end;
            }
            action("View Certificate Document")
            {
                Caption = 'View Document';
                Image = View;
                ApplicationArea = All;
                ToolTip = 'View the certificate document in browser.';
                Enabled = Rec."Has Document";

                trigger OnAction()
                var
                    TaxExemptCert: Record "Tax Exempt Certificate";
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    if not Rec."Has Document" then exit;
                    if IsCustomerCertificate or (Rec."Certificate Type" = 'Ship-to (Legacy)')then begin
                        if TaxExemptCert.Get(Rec."Source Entry No.")then TaxExemptCert.ViewCertificateDocument();
                    end
                    else if Rec."Certificate Type" = 'Ship-to' then begin
                            if ShipToTaxExemptCert.Get(Rec."Source Entry No.")then ShipToTaxExemptCert.ViewCertificateDocument();
                        end;
                end;
            }
            action("Download Certificate Document")
            {
                Caption = 'Download Document';
                Image = Export;
                ApplicationArea = All;
                ToolTip = 'Download the certificate document.';
                Enabled = Rec."Has Document";

                trigger OnAction()
                var
                    TaxExemptCert: Record "Tax Exempt Certificate";
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    if not Rec."Has Document" then exit;
                    if IsCustomerCertificate or (Rec."Certificate Type" = 'Ship-to (Legacy)')then begin
                        if TaxExemptCert.Get(Rec."Source Entry No.")then TaxExemptCert.DownloadCertificateDocument();
                    end
                    else if Rec."Certificate Type" = 'Ship-to' then begin
                            if ShipToTaxExemptCert.Get(Rec."Source Entry No.")then ShipToTaxExemptCert.DownloadCertificateDocument();
                        end;
                end;
            }
        }
        area(Reporting)
        {
            action("Print Customer Certificates")
            {
                Caption = 'Print Customer Certificates';
                Image = Print;
                ApplicationArea = All;
                ToolTip = 'Print a report of customer-level certificates.';

                trigger OnAction()
                var
                    TaxExemptCert: Record "Tax Exempt Certificate";
                begin
                    // Apply the same filters as displayed on the page
                    TaxExemptCert.Reset();
                    TaxExemptCert.SetRange("Ship-to Code", ''); // Only customer-level certificates
                    if CustomerFilter <> '' then TaxExemptCert.SetRange("Customer No.", CustomerFilter);
                    Report.RunModal(Report::"Tax Exempt Cert. List", true, true, TaxExemptCert);
                end;
            }
            action("Print Ship-to Certificates")
            {
                Caption = 'Print Ship-to Certificates';
                Image = Print;
                ApplicationArea = All;
                ToolTip = 'Print a report of ship-to level certificates.';

                trigger OnAction()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    // Apply the same filters as displayed on the page
                    ShipToTaxExemptCert.Reset();
                    if CustomerFilter <> '' then ShipToTaxExemptCert.SetRange("Customer No.", CustomerFilter);
                    Report.RunModal(Report::"Ship-to Tax Exempt Cert. List", true, true, ShipToTaxExemptCert);
                end;
            }
        }
    }
    var IsCustomerCertificate: Boolean;
    IsShipToCertificate: Boolean;
    CurrentFilter: Text[10];
    CustomerFilter: Code[20];
    trigger OnOpenPage()
    begin
        LoadCertificates('ALL');
    end;
    trigger OnAfterGetRecord()
    begin
        IsCustomerCertificate:=Rec."Certificate Type" = 'Customer';
        IsShipToCertificate:=(Rec."Certificate Type" = 'Ship-to') or (Rec."Certificate Type" = 'Ship-to (Legacy)');
    end;
    procedure SetCustomerFilter(CustomerNo: Code[20])
    begin
        CustomerFilter:=CustomerNo;
        LoadCertificates('ALL');
    end;
    local procedure LoadCertificates(FilterType: Text[10])
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        LineNo: Integer;
    begin
        CurrentFilter:=FilterType;
        Rec.Reset();
        Rec.DeleteAll();
        LineNo:=0;
        // Load Customer-Level Certificates (Ship-to Code must be empty)
        if FilterType in['ALL', 'CUSTOMER']then begin
            TaxExemptCert.Reset();
            TaxExemptCert.SetRange("Ship-to Code", ''); // Only customer-level certificates
            if CustomerFilter <> '' then TaxExemptCert.SetRange("Customer No.", CustomerFilter);
            if TaxExemptCert.FindSet()then repeat LineNo+=1;
                    Rec.Init();
                    Rec."Entry No.":=LineNo;
                    Rec."Certificate Type":='Customer';
                    Rec."Source Entry No.":=TaxExemptCert."Entry No.";
                    Rec."Customer No.":=TaxExemptCert."Customer No.";
                    Rec."Customer Name":=TaxExemptCert."Customer Name";
                    Rec."Ship-to Code":=''; // Always empty for customer-level certificates
                    Rec."Ship-to Name":='';
                    Rec."Certificate No.":=TaxExemptCert."Certificate No.";
                    Rec."Issue Date":=TaxExemptCert."Issue Date";
                    Rec."Expiration Date":=TaxExemptCert."Expiration Date";
                    Rec."Authority State":=TaxExemptCert."Authority State";
                    Rec.Status:=Format(TaxExemptCert.Status);
                    Rec."Is Expired":=TaxExemptCert."Is Expired";
                    Rec."Document File Name":=TaxExemptCert."Document File Name";
                    Rec."Has Document":=TaxExemptCert."Certificate Document".HasValue;
                    Rec."Source Table":=Database::"Tax Exempt Certificate";
                    Rec.Insert();
                until TaxExemptCert.Next() = 0;
        end;
        // Load Ship-to specific certificates from Tax Exempt Certificate table
        if FilterType in['ALL', 'SHIPTO']then begin
            TaxExemptCert.Reset();
            TaxExemptCert.SetFilter("Ship-to Code", '<>%1', ''); // Only ship-to specific certificates
            if CustomerFilter <> '' then TaxExemptCert.SetRange("Customer No.", CustomerFilter);
            if TaxExemptCert.FindSet()then repeat LineNo+=1;
                    Rec.Init();
                    Rec."Entry No.":=LineNo;
                    Rec."Certificate Type":='Ship-to (Legacy)';
                    Rec."Source Entry No.":=TaxExemptCert."Entry No.";
                    Rec."Customer No.":=TaxExemptCert."Customer No.";
                    Rec."Customer Name":=TaxExemptCert."Customer Name";
                    Rec."Ship-to Code":=TaxExemptCert."Ship-to Code";
                    Rec."Ship-to Name":=TaxExemptCert."Ship-to Name";
                    Rec."Certificate No.":=TaxExemptCert."Certificate No.";
                    Rec."Issue Date":=TaxExemptCert."Issue Date";
                    Rec."Expiration Date":=TaxExemptCert."Expiration Date";
                    Rec."Authority State":=TaxExemptCert."Authority State";
                    Rec.Status:=Format(TaxExemptCert.Status);
                    Rec."Is Expired":=TaxExemptCert."Is Expired";
                    Rec."Document File Name":=TaxExemptCert."Document File Name";
                    Rec."Has Document":=TaxExemptCert."Certificate Document".HasValue;
                    Rec."Source Table":=Database::"Tax Exempt Certificate";
                    Rec.Insert();
                until TaxExemptCert.Next() = 0;
        end;
        // Load Ship-to Certificates from dedicated Ship-to table
        if FilterType in['ALL', 'SHIPTO']then begin
            ShipToTaxExemptCert.Reset();
            if CustomerFilter <> '' then ShipToTaxExemptCert.SetRange("Customer No.", CustomerFilter);
            if ShipToTaxExemptCert.FindSet()then repeat LineNo+=1;
                    Rec.Init();
                    Rec."Entry No.":=LineNo;
                    Rec."Certificate Type":='Ship-to';
                    Rec."Source Entry No.":=ShipToTaxExemptCert."Entry No.";
                    Rec."Customer No.":=ShipToTaxExemptCert."Customer No.";
                    Rec."Customer Name":=ShipToTaxExemptCert."Customer Name";
                    Rec."Ship-to Code":=ShipToTaxExemptCert."Ship-to Code";
                    Rec."Ship-to Name":=ShipToTaxExemptCert."Ship-to Name";
                    Rec."Certificate No.":=ShipToTaxExemptCert."Certificate No.";
                    Rec."Issue Date":=ShipToTaxExemptCert."Issue Date";
                    Rec."Expiration Date":=ShipToTaxExemptCert."Expiration Date";
                    Rec."Authority State":=ShipToTaxExemptCert."Authority State";
                    Rec.Status:=Format(ShipToTaxExemptCert.Status);
                    Rec."Is Expired":=ShipToTaxExemptCert."Is Expired";
                    Rec."Document File Name":=ShipToTaxExemptCert."Document File Name";
                    Rec."Has Document":=ShipToTaxExemptCert."Certificate Document".HasValue;
                    Rec."Source Table":=Database::"Ship-to Tax Exempt Certificate";
                    Rec.Insert();
                until ShipToTaxExemptCert.Next() = 0;
        end;
        if Rec.FindFirst()then;
        CurrPage.Update(false);
    end;
}
