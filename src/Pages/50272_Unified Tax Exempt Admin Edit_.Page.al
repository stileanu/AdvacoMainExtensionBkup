page 50272 "Unified Tax Exempt Admin Edit"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Unified Tax Exempt Cert Buffer";
    SourceTableTemporary = true;
    Caption = 'Unified Tax Exempt Admin Edit (SUPER Users)';
    Editable = true;
    Permissions = tabledata "Tax Exempt Certificate"=RIMD,
        tabledata "Ship-to Tax Exempt Certificate"=RIMD;

    layout
    {
        area(Content)
        {
            repeater(UnifiedTaxExemptCertificates)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the entry number for this certificate.';
                }
                field("Source Table"; Rec."Source Table")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the source table for this certificate record.';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the customer number for this certificate.';
                }
                field("Ship-to Code"; Rec."Ship-to Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the ship-to code for this certificate.';
                }
                field("Certificate No."; Rec."Certificate No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the certificate number.';
                }
                field("Issue Date"; Rec."Issue Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the issue date for this certificate.';
                }
                field("Expiration Date"; Rec."Expiration Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the expiration date for this certificate.';
                }
                field("Authority State"; Rec."Authority State")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the authority state for this certificate.';
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the status of this certificate.';
                }
                field("Is Expired"; Rec."Is Expired")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if this certificate is expired.';
                }
                field("Document File Name"; Rec."Document File Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies the filename of the uploaded certificate document.';
                }
                field("Has Document"; Rec."Has Document")
                {
                    ApplicationArea = All;
                    ToolTip = 'Specifies if this certificate has a document uploaded.';
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            group(FilterActions)
            {
                Caption = 'Filtering';

                action(ShowAll)
                {
                    ApplicationArea = All;
                    Caption = 'Show All Certificates';
                    ToolTip = 'Show certificates from both tables.';
                    Image = ShowList;

                    trigger OnAction()
                    begin
                        LoadAllData();
                    end;
                }
                action(ShowExpired)
                {
                    ApplicationArea = All;
                    Caption = 'Show Expired Only';
                    ToolTip = 'Show only expired certificates.';
                    Image = Cancel;

                    trigger OnAction()
                    begin
                        LoadExpiredData();
                    end;
                }
                action(ShowByCustomer)
                {
                    ApplicationArea = All;
                    Caption = 'Filter by Customer';
                    ToolTip = 'Filter certificates by customer number.';
                    Image = Customer;

                    trigger OnAction()
                    var
                        Customer: Record Customer;
                    begin
                        if Page.RunModal(Page::"Customer List", Customer) = Action::LookupOK then LoadDataByCustomer(Customer."No.");
                    end;
                }
            }
            group(BulkActions)
            {
                Caption = 'Bulk Operations';

                action(BulkCleanup)
                {
                    ApplicationArea = All;
                    Caption = 'Bulk Cleanup Expired';
                    ToolTip = 'Delete all expired certificates from both tables. Use with extreme caution.';
                    Image = Delete;

                    trigger OnAction()
                    var
                        TaxExemptCert: Record "Tax Exempt Certificate";
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                        DeleteCount: Integer;
                    begin
                        if not Confirm('This will permanently delete ALL expired certificates from both tables. This action cannot be undone. Continue?')then exit;
                        if not Confirm('Are you absolutely sure? This will delete expired certificates from the entire system.')then exit;
                        // Delete expired from Tax Exempt Certificate table
                        TaxExemptCert.SetRange(Status, TaxExemptCert.Status::Expired);
                        DeleteCount:=TaxExemptCert.Count();
                        TaxExemptCert.DeleteAll(true);
                        // Delete expired from Ship-to Tax Exempt Certificate table
                        ShipToTaxExemptCert.SetRange(Status, ShipToTaxExemptCert.Status::Expired);
                        DeleteCount+=ShipToTaxExemptCert.Count();
                        ShipToTaxExemptCert.DeleteAll(true);
                        Message('%1 expired certificates have been deleted from the system.', DeleteCount);
                        LoadAllData();
                    end;
                }
            }
            group(NavigationActions)
            {
                Caption = 'Navigation';

                action(OpenSourceRecord)
                {
                    ApplicationArea = All;
                    Caption = 'Open Source Record';
                    ToolTip = 'Open the original certificate record for editing.';
                    Image = Navigate;

                    trigger OnAction()
                    begin
                        OpenOriginalRecord();
                    end;
                }
                action(OpenCustomerCard)
                {
                    ApplicationArea = All;
                    Caption = 'Open Customer Card';
                    ToolTip = 'Open the customer card for this certificate.';
                    Image = Customer;

                    trigger OnAction()
                    var
                        Customer: Record Customer;
                    begin
                        if Customer.Get(Rec."Customer No.")then Page.Run(Page::"Customer Card", Customer);
                    end;
                }
            }
        }
    }
    trigger OnOpenPage()
    begin
        LoadAllData();
    end;
    local procedure LoadAllData()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        Rec.DeleteAll();
        // Load from Tax Exempt Certificate table
        if TaxExemptCert.FindSet()then repeat Clear(Rec);
                Rec."Entry No.":=TaxExemptCert."Entry No.";
                Rec."Source Table":=50200; // Tax Exempt Certificate table ID
                Rec."Customer No.":=TaxExemptCert."Customer No.";
                Rec."Ship-to Code":=TaxExemptCert."Ship-to Code";
                Rec."Certificate No.":=TaxExemptCert."Certificate No.";
                Rec."Issue Date":=TaxExemptCert."Issue Date";
                Rec."Expiration Date":=TaxExemptCert."Expiration Date";
                Rec."Authority State":=TaxExemptCert."Authority State";
                Rec."Status":=Format(TaxExemptCert."Status");
                Rec."Is Expired":=TaxExemptCert."Is Expired";
                Rec."Document File Name":=TaxExemptCert."Document File Name";
                Rec."Has Document":=(TaxExemptCert."Document File Name" <> '');
                Rec.Insert();
            until TaxExemptCert.Next() = 0;
        // Load from Ship-to Tax Exempt Certificate table
        if ShipToTaxExemptCert.FindSet()then repeat Clear(Rec);
                Rec."Entry No.":=ShipToTaxExemptCert."Entry No.";
                Rec."Source Table":=50203; // Ship-to Tax Exempt Certificate table ID
                Rec."Customer No.":=ShipToTaxExemptCert."Customer No.";
                Rec."Ship-to Code":=ShipToTaxExemptCert."Ship-to Code";
                Rec."Certificate No.":=ShipToTaxExemptCert."Certificate No.";
                Rec."Issue Date":=ShipToTaxExemptCert."Issue Date";
                Rec."Expiration Date":=ShipToTaxExemptCert."Expiration Date";
                Rec."Authority State":=ShipToTaxExemptCert."Authority State";
                Rec."Status":=Format(ShipToTaxExemptCert."Status");
                Rec."Is Expired":=ShipToTaxExemptCert."Is Expired";
                Rec."Document File Name":=ShipToTaxExemptCert."Document File Name";
                Rec."Has Document":=(ShipToTaxExemptCert."Document File Name" <> '');
                Rec.Insert();
            until ShipToTaxExemptCert.Next() = 0;
        CurrPage.Update(false);
    end;
    local procedure LoadExpiredData()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        Rec.DeleteAll();
        // Load expired from Tax Exempt Certificate table
        TaxExemptCert.SetRange(Status, TaxExemptCert.Status::Expired);
        if TaxExemptCert.FindSet()then repeat Clear(Rec);
                Rec."Entry No.":=TaxExemptCert."Entry No.";
                Rec."Source Table":=50200;
                Rec."Customer No.":=TaxExemptCert."Customer No.";
                Rec."Ship-to Code":=TaxExemptCert."Ship-to Code";
                Rec."Certificate No.":=TaxExemptCert."Certificate No.";
                Rec."Issue Date":=TaxExemptCert."Issue Date";
                Rec."Expiration Date":=TaxExemptCert."Expiration Date";
                Rec."Authority State":=TaxExemptCert."Authority State";
                Rec."Status":=Format(TaxExemptCert."Status");
                Rec."Is Expired":=TaxExemptCert."Is Expired";
                Rec."Document File Name":=TaxExemptCert."Document File Name";
                Rec."Has Document":=(TaxExemptCert."Document File Name" <> '');
                Rec.Insert();
            until TaxExemptCert.Next() = 0;
        // Load expired from Ship-to Tax Exempt Certificate table
        ShipToTaxExemptCert.SetRange(Status, ShipToTaxExemptCert.Status::Expired);
        if ShipToTaxExemptCert.FindSet()then repeat Clear(Rec);
                Rec."Entry No.":=ShipToTaxExemptCert."Entry No.";
                Rec."Source Table":=50203;
                Rec."Customer No.":=ShipToTaxExemptCert."Customer No.";
                Rec."Ship-to Code":=ShipToTaxExemptCert."Ship-to Code";
                Rec."Certificate No.":=ShipToTaxExemptCert."Certificate No.";
                Rec."Issue Date":=ShipToTaxExemptCert."Issue Date";
                Rec."Expiration Date":=ShipToTaxExemptCert."Expiration Date";
                Rec."Authority State":=ShipToTaxExemptCert."Authority State";
                Rec."Status":=Format(ShipToTaxExemptCert."Status");
                Rec."Is Expired":=ShipToTaxExemptCert."Is Expired";
                Rec."Document File Name":=ShipToTaxExemptCert."Document File Name";
                Rec."Has Document":=(ShipToTaxExemptCert."Document File Name" <> '');
                Rec.Insert();
            until ShipToTaxExemptCert.Next() = 0;
        CurrPage.Update(false);
    end;
    local procedure LoadDataByCustomer(CustomerNo: Code[20])
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        Rec.DeleteAll();
        // Load from Tax Exempt Certificate table for specific customer
        TaxExemptCert.SetRange("Customer No.", CustomerNo);
        if TaxExemptCert.FindSet()then repeat Clear(Rec);
                Rec."Entry No.":=TaxExemptCert."Entry No.";
                Rec."Source Table":=50200;
                Rec."Customer No.":=TaxExemptCert."Customer No.";
                Rec."Ship-to Code":=TaxExemptCert."Ship-to Code";
                Rec."Certificate No.":=TaxExemptCert."Certificate No.";
                Rec."Issue Date":=TaxExemptCert."Issue Date";
                Rec."Expiration Date":=TaxExemptCert."Expiration Date";
                Rec."Authority State":=TaxExemptCert."Authority State";
                Rec."Status":=Format(TaxExemptCert."Status");
                Rec."Is Expired":=TaxExemptCert."Is Expired";
                Rec."Document File Name":=TaxExemptCert."Document File Name";
                Rec."Has Document":=(TaxExemptCert."Document File Name" <> '');
                Rec.Insert();
            until TaxExemptCert.Next() = 0;
        // Load from Ship-to Tax Exempt Certificate table for specific customer
        ShipToTaxExemptCert.SetRange("Customer No.", CustomerNo);
        if ShipToTaxExemptCert.FindSet()then repeat Clear(Rec);
                Rec."Entry No.":=ShipToTaxExemptCert."Entry No.";
                Rec."Source Table":=50203;
                Rec."Customer No.":=ShipToTaxExemptCert."Customer No.";
                Rec."Ship-to Code":=ShipToTaxExemptCert."Ship-to Code";
                Rec."Certificate No.":=ShipToTaxExemptCert."Certificate No.";
                Rec."Issue Date":=ShipToTaxExemptCert."Issue Date";
                Rec."Expiration Date":=ShipToTaxExemptCert."Expiration Date";
                Rec."Authority State":=ShipToTaxExemptCert."Authority State";
                Rec."Status":=Format(ShipToTaxExemptCert."Status");
                Rec."Is Expired":=ShipToTaxExemptCert."Is Expired";
                Rec."Document File Name":=ShipToTaxExemptCert."Document File Name";
                Rec."Has Document":=(ShipToTaxExemptCert."Document File Name" <> '');
                Rec.Insert();
            until ShipToTaxExemptCert.Next() = 0;
        CurrPage.Update(false);
    end;
    local procedure OpenOriginalRecord()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        case Rec."Source Table" of 50200: // Tax Exempt Certificate
 begin
            if TaxExemptCert.Get(Rec."Entry No.")then Page.Run(Page::"Tax Exempt Certificate Card", TaxExemptCert);
        end;
        50203: // Ship-to Tax Exempt Certificate
 begin
            if ShipToTaxExemptCert.Get(Rec."Entry No.")then Page.Run(Page::"Ship-to Tax Exempt Cert. Card", ShipToTaxExemptCert);
        end;
        end;
    end;
}
