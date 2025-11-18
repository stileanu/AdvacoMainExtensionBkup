page 50204 "Ship-to Tax Exempt Cert. List"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Ship-to Tax Exempt Certificate";
    Caption = 'Ship-to Tax Exempt Certificates';
    CardPageID = "Ship-to Tax Exempt Cert. Card";
    Editable = false;

    layout
    {
        area(Content)
        {
            repeater(Certificates)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number of the tax exempt certificate.';
                }
                field("Certificate No."; Rec."Certificate No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the certificate number.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer number.';
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer name.';
                }
                field("Ship-to Code"; Rec."Ship-to Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to address code.';
                }
                field("Ship-to Name"; Rec."Ship-to Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to address name.';
                }
                field("Ship-to City"; Rec."Ship-to City")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to city.';
                }
                field("Ship-to State"; Rec."Ship-to State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to state.';
                }
                field("Certificate Type"; Rec."Certificate Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of tax exempt certificate.';
                }
                field("Exemption Type"; Rec."Exemption Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the type of tax exemption.';
                }
                field("Issue Date"; Rec."Issue Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the issue date of the certificate.';
                }
                field("Expiration Date"; Rec."Expiration Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the expiration date of the certificate.';
                    StyleExpr = ExpirationStyleExpr;
                }
                field("Is Expired"; Rec."Is Expired")
                {
                    ApplicationArea = All;
                    ToolTip = 'Indicates if the certificate has expired.';
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of the certificate.';
                    StyleExpr = StatusStyleExpr;
                }
                field("Verification Date"; Rec."Verification Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the certificate was verified.';
                }
                field("Verified By"; Rec."Verified By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who verified the certificate.';
                }
                field("Tax Area Code"; Rec."Tax Area Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the tax area code.';
                }
                field("Authority State"; Rec."Authority State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the state of the issuing authority.';
                }
                field("Document File Name"; Rec."Document File Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the uploaded certificate document.';
                }
            }
        }
        area(FactBoxes)
        {
            part(CustomerFactBox; "Customer Statistics FactBox")
            {
                ApplicationArea = All;
                SubPageLink = "No."=field("Customer No.");
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(UploadDocument)
            {
                ApplicationArea = All;
                Caption = 'Upload Document';
                Image = Import;
                ToolTip = 'Upload a certificate document.';

                trigger OnAction()
                begin
                    Rec.UploadCertificateDocument();
                    CurrPage.Update();
                end;
            }
            action(DownloadDocument)
            {
                ApplicationArea = All;
                Caption = 'Download Document';
                Image = Export;
                ToolTip = 'Download the certificate document.';
                Enabled = DocumentExists;

                trigger OnAction()
                begin
                    Rec.DownloadCertificateDocument();
                end;
            }
            action(ViewDocument)
            {
                ApplicationArea = All;
                Caption = 'View Document';
                Image = View;
                ToolTip = 'View the certificate document in browser.';
                Enabled = DocumentExists;

                trigger OnAction()
                begin
                    Rec.ViewCertificateDocument();
                end;
            }
            action(VerifyCertificate)
            {
                ApplicationArea = All;
                Caption = 'Verify Certificate';
                Image = Approve;
                ToolTip = 'Mark the certificate as verified.';
                Enabled = CanVerify;

                trigger OnAction()
                begin
                    if Confirm('Do you want to verify this certificate?')then begin
                        Rec.VerifyCertificate();
                        CurrPage.Update();
                    end;
                end;
            }
            action(ExpireCertificate)
            {
                ApplicationArea = All;
                Caption = 'Expire Certificate';
                Image = Cancel;
                ToolTip = 'Mark the certificate as expired.';
                Enabled = CanExpire;

                trigger OnAction()
                begin
                    if Confirm('Do you want to mark this certificate as expired?')then begin
                        Rec.ExpireCertificate();
                        CurrPage.Update();
                    end;
                end;
            }
            action(CheckExpirations)
            {
                ApplicationArea = All;
                Caption = 'Check Expirations';
                Image = DateRange;
                ToolTip = 'Check for certificates that are expired or expiring soon.';

                trigger OnAction()
                var
                    ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
                begin
                    ShipToTaxExemptMgt.CheckExpiringCertificates();
                end;
            }
        }
        area(Navigation)
        {
            action(Customer)
            {
                ApplicationArea = All;
                Caption = 'Customer';
                Image = Customer;
                ToolTip = 'View the customer card.';
                RunObject = Page "Customer Card";
                RunPageLink = "No."=field("Customer No.");
            }
            action(ShipToAddress)
            {
                ApplicationArea = All;
                Caption = 'Ship-to Address';
                Image = Shipment;
                ToolTip = 'View the ship-to address.';
                RunObject = Page "Ship-to Address";
                RunPageLink = "Customer No."=field("Customer No."), Code=field("Ship-to Code");
            }
        }
        area(Reporting)
        {
            action(PrintList)
            {
                ApplicationArea = All;
                Caption = 'Print List';
                Image = Print;
                ToolTip = 'Print the complete list of ship-to tax exempt certificates (all records shown on the page).';

                trigger OnAction()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.Copy(Rec);
                    ShipToTaxExemptCert.Reset();
                    // Copy any filters that are applied to the page
                    ShipToTaxExemptCert.CopyFilters(Rec);
                    Report.RunModal(Report::"Ship-to Tax Exempt Cert. List", true, true, ShipToTaxExemptCert);
                end;
            }
            action(PrintSelected)
            {
                ApplicationArea = All;
                Caption = 'Print Selected';
                Image = PrintReport;
                ToolTip = 'Print only the selected ship-to tax exempt certificates.';

                trigger OnAction()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.Copy(Rec);
                    CurrPage.SetSelectionFilter(ShipToTaxExemptCert);
                    Report.RunModal(Report::"Ship-to Tax Exempt Cert. List", true, true, ShipToTaxExemptCert);
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        SetStyleExpressions();
        DocumentExists:=Rec."Certificate Document".HasValue;
        CanVerify:=Rec."Status" <> Rec."Status"::Verified;
        CanExpire:=(Rec."Status" = Rec."Status"::Verified) and not Rec."Is Expired";
    end;
    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Customer: Record Customer;
    begin
        // If the list is filtered by a specific customer, auto-fill the Customer No. for new records
        if Rec.GetFilter("Customer No.") <> '' then begin
            // Get the customer filter value
            if Customer.Get(Rec.GetRangeMin("Customer No."))then begin
                Rec."Customer No.":=Customer."No.";
                Rec.Validate("Customer No.");
            end;
        end;
        // If the list is also filtered by a specific ship-to code, auto-fill it too
        if Rec.GetFilter("Ship-to Code") <> '' then begin
            Rec."Ship-to Code":=Rec.GetRangeMin("Ship-to Code");
            Rec.Validate("Ship-to Code");
        end;
    end;
    var ExpirationStyleExpr: Text;
    StatusStyleExpr: Text;
    DocumentExists: Boolean;
    CanVerify: Boolean;
    CanExpire: Boolean;
    local procedure SetStyleExpressions()
    begin
        // Style for expiration date
        ExpirationStyleExpr:='';
        if Rec."Is Expired" then ExpirationStyleExpr:='Unfavorable'
        else if Rec.ShowExpirationWarning()then ExpirationStyleExpr:='Ambiguous';
        // Style for status
        StatusStyleExpr:='';
        case Rec."Status" of Rec."Status"::Verified: StatusStyleExpr:='Favorable';
        Rec."Status"::Expired, Rec."Status"::Rejected, Rec."Status"::Suspended: StatusStyleExpr:='Unfavorable';
        Rec."Status"::"Under Review": StatusStyleExpr:='Ambiguous';
        end;
    end;
}
