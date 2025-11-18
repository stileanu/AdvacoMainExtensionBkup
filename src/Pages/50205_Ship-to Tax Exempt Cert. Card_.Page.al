page 50205 "Ship-to Tax Exempt Cert. Card"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Documents;
    SourceTable = "Ship-to Tax Exempt Certificate";
    Caption = 'Ship-to Tax Exempt Certificate';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'General';

                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number of the tax exempt certificate.';
                    Editable = false;
                }
                field("Certificate No."; Rec."Certificate No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the certificate number.';
                    ShowMandatory = true;

                    trigger OnValidate()
                    begin
                        Rec.CheckForDuplicateCertificate();
                    end;
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer number.';
                    ShowMandatory = true;
                }
                field("Customer Name"; Rec."Customer Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer name.';
                    Editable = false;
                }
                field("Ship-to Code"; Rec."Ship-to Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to address code. Select Customer No. first.';
                    ShowMandatory = true;
                    Editable = Rec."Customer No." <> '';
                }
                field("Ship-to Name"; Rec."Ship-to Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to address name.';
                    Editable = false;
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
            }
            group(Dates)
            {
                Caption = 'Dates';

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
                    Editable = false;
                    StyleExpr = ExpirationStyleExpr;
                }
            }
            group(Authority)
            {
                Caption = 'Issuing Authority';

                field("Issuing Authority"; Rec."Issuing Authority")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the issuing authority of the certificate.';
                }
                field("Authority State"; Rec."Authority State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the state of the issuing authority.';
                }
            }
            group(TaxInfo)
            {
                Caption = 'Tax Information';

                field("Tax Area Code"; Rec."Tax Area Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the tax area code.';
                }
                field("Tax Jurisdiction Code"; Rec."Tax Jurisdiction Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the tax jurisdiction code.';
                }
            }
            group(CertificateStatus)
            {
                Caption = 'Status';

                field(CertificateStatusField; Rec."Status")
                {
                    ApplicationArea = All;
                    Caption = 'Status';
                    ToolTip = 'Specifies the status of the certificate.';
                    StyleExpr = StatusStyleExpr;
                }
                field("Verification Date"; Rec."Verification Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the certificate was verified.';
                    Editable = false;
                }
                field("Verified By"; Rec."Verified By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who verified the certificate.';
                    Editable = false;
                }
            }
            group(Document)
            {
                Caption = 'Document';

                field("Document File Name"; Rec."Document File Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the name of the uploaded certificate document.';
                    Editable = false;
                }
                field(DocumentStatus; DocumentStatusText)
                {
                    ApplicationArea = All;
                    Caption = 'Document Status';
                    ToolTip = 'Shows whether a document is attached.';
                    Editable = false;
                    StyleExpr = DocumentStatusStyleExpr;
                }
                field("Certificate Document"; Rec."Certificate Document")
                {
                    ApplicationArea = All;
                    Caption = 'Certificate Document';
                    ToolTip = 'The attached certificate document. Click to view or drag and drop to upload.';

                    trigger OnValidate()
                    begin
                        if Rec."Certificate Document".HasValue and (Rec."Document File Name" = '') then Rec."Document File Name" := 'Uploaded Document';
                        SetDocumentStatus();
                        UpdatePage();
                    end;
                }
            }
            group(ShipToAddressGroup)
            {
                Caption = 'Ship-to Address';

                field("Ship-to Address"; Rec."Ship-to Address")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to address.';
                    Editable = false;
                }
                field("Ship-to Address 2"; Rec."Ship-to Address 2")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to address 2.';
                    Editable = false;
                }
                field("Ship-to City"; Rec."Ship-to City")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to city.';
                    Editable = false;
                }
                field("Ship-to State"; Rec."Ship-to State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to state.';
                    Editable = false;
                }
                field("Ship-to ZIP Code"; Rec."Ship-to ZIP Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to ZIP code.';
                    Editable = false;
                }
                field("Ship-to Country"; Rec."Ship-to Country")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to country.';
                    Editable = false;
                }
            }
            group(CertificateNotes)
            {
                Caption = 'Notes';

                field(CertificateNotesField; Rec."Notes")
                {
                    ApplicationArea = All;
                    Caption = 'Notes';
                    ToolTip = 'Specifies additional notes about the certificate.';
                    MultiLine = true;
                }
            }
            group(Tracking)
            {
                Caption = 'Tracking';

                field("Created Date"; Rec."Created Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the certificate was created.';
                    Editable = false;
                }
                field("Created By"; Rec."Created By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who created the certificate.';
                    Editable = false;
                }
                field("Last Modified Date"; Rec."Last Modified Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies when the certificate was last modified.';
                    Editable = false;
                }
                field("Last Modified By"; Rec."Last Modified By")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies who last modified the certificate.';
                    Editable = false;
                }
            }
        }
        area(FactBoxes)
        {
            part(CustomerFactBox; "Customer Statistics FactBox")
            {
                ApplicationArea = All;
                SubPageLink = "No." = field("Customer No.");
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
                    UpdatePage();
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
                    if Confirm('Do you want to verify this certificate?') then begin
                        Rec.VerifyCertificate();
                        UpdatePage();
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
                    if Confirm('Do you want to mark this certificate as expired?') then begin
                        Rec.ExpireCertificate();
                        UpdatePage();
                    end;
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
                RunPageLink = "No." = field("Customer No.");
            }
            action(ShipToAddress)
            {
                ApplicationArea = All;
                Caption = 'Ship-to Address';
                Image = Shipment;
                ToolTip = 'View the ship-to address.';
                RunObject = Page "Ship-to Address";
                RunPageLink = "Customer No." = field("Customer No."), Code = field("Ship-to Code");
            }
            action(OtherCertificates)
            {
                ApplicationArea = All;
                Caption = 'Other Certificates';
                Image = List;
                ToolTip = 'View other certificates for this ship-to address.';

                trigger OnAction()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                    ShipToTaxExemptCert.SetRange("Ship-to Code", Rec."Ship-to Code");
                    ShipToTaxExemptCert.SetFilter("Entry No.", '<>%1', Rec."Entry No.");
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        UpdatePage();
        // Update page caption to include Certificate No.
        if Rec."Certificate No." <> '' then
            CurrPage.Caption := 'Ship-to Tax Exempt Certificate - ' + Rec."Certificate No."
        else
            CurrPage.Caption := 'Ship-to Tax Exempt Certificate';
    end;

    trigger OnNewRecord(BelowxRec: Boolean)
    var
        Customer: Record Customer;
    begin
        // If the record is opened with customer/ship-to context, auto-fill the fields
        if Rec.GetFilter("Customer No.") <> '' then begin
            if Customer.Get(Rec.GetRangeMin("Customer No.")) then begin
                Rec."Customer No." := Customer."No.";
                Rec.Validate("Customer No.");
            end;
        end;
        if Rec.GetFilter("Ship-to Code") <> '' then begin
            Rec."Ship-to Code" := Rec.GetRangeMin("Ship-to Code");
            Rec.Validate("Ship-to Code");
        end;
        UpdatePage();
    end;

    var
        ExpirationStyleExpr: Text;
        StatusStyleExpr: Text;
        DocumentStatusStyleExpr: Text;
        DocumentStatusText: Text;
        DocumentExists: Boolean;
        CanVerify: Boolean;
        CanExpire: Boolean;

    local procedure UpdatePage()
    begin
        SetStyleExpressions();
        SetDocumentStatus();
        DocumentExists := Rec."Certificate Document".HasValue;
        CanVerify := Rec."Status" <> Rec."Status"::Verified;
        CanExpire := (Rec."Status" = Rec."Status"::Verified) and not Rec."Is Expired";
        CurrPage.Update(false);
    end;

    local procedure SetStyleExpressions()
    begin
        // Style for expiration date
        ExpirationStyleExpr := '';
        if Rec."Is Expired" then
            ExpirationStyleExpr := 'Unfavorable'
        else if Rec.ShowExpirationWarning() then ExpirationStyleExpr := 'Ambiguous';
        // Style for status
        StatusStyleExpr := '';
        case Rec."Status" of
            Rec."Status"::Verified:
                StatusStyleExpr := 'Favorable';
            Rec."Status"::Expired, Rec."Status"::Rejected, Rec."Status"::Suspended:
                StatusStyleExpr := 'Unfavorable';
            Rec."Status"::"Under Review":
                StatusStyleExpr := 'Ambiguous';
        end;
    end;

    local procedure SetDocumentStatus()
    begin
        if Rec."Certificate Document".HasValue then begin
            DocumentStatusText := 'Document Attached';
            DocumentStatusStyleExpr := 'Favorable';
        end
        else begin
            DocumentStatusText := 'No Document Attached';
            DocumentStatusStyleExpr := 'Unfavorable';
        end;
    end;
}
