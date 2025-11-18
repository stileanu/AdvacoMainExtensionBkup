pageextension 62001 CustomerCardExt2 extends "Customer Card"
{
    layout
    {
        // Add changes to page layout here
        //ICE RSK 12/15/20
        Modify("Credit Limit (LCY)")
        {
            Editable = lAccGroup;
        }
        addafter("Name")
        {
            field(Comment; Rec.Comment)
            {
                ApplicationArea = All;
            }
        }
        addafter("Salesperson Code")
        {
            field(Rep; Rec.Rep)
            {
                ApplicationArea = All;
                Editable = lAccGroup;
                ToolTip = 'Specifies the External Rep for this Customer.';
            }
            field("Payment Terms Code_1"; Rec."Payment Terms Code")
            {
                ApplicationArea = All;
                Caption = 'Payment Terms Code';
                Editable = lAccGroup;
                ToolTip = 'Specifies the Payment Terms set for this Customer.';
            }
            field("Payment Method Code_1"; Rec."Payment Method Code")
            {
                ApplicationArea = All;
                Caption = 'Payment Method Code';
                Editable = lAccGroup;
                ToolTip = 'Specifies the Payment Method set for this Customer.';
            }
        }
        modify(Blocked)
        {
            Editable = lAccGroup;
        }
        modify(Payments)
        {
            Visible = lAccGroup;
        }
        addbefore("Last Date Modified")
        {
            field("Customer Since"; Rec."Customer Since")
            {
                ApplicationArea = All;
                Visible = lAccGroup;
                ToolTip = 'Specifies the date of first Order.';
            }
        }
        addafter("Last Date Modified")
        {
            field("CC Fee Waived"; Rec."CC Fee Waived")
            {
                ApplicationArea = All;
                Editable = lAccGroup;
                ToolTip = 'Specifies if Credit Card Fee is waived.';
            }
        }
        addbefore(Blocked)
        {
            field("Credit Issues"; Rec."Credit Issues")
            {
                ApplicationArea = All;
                Editable = lAccGroup;
                ToolTip = 'Specifies if Customer has problems with Credit.';
            }
        }
        addafter("E-Mail")
        {
            field("Email Invoice"; Rec."Email Invoice")
            {
                ApplicationArea = all;
                ToolTip = 'Specifies if Invoices will be be sent by Email only.';
                Visible = lAccGroup;
            }
        }
        addafter("Email Invoice")
        {
            field("Invoicing Email"; Rec."Invoicing Email")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the Email address where to send Invoice.';
                Visible = lAccGroup;
            }
        }
        addafter("Bill-to Customer No.")
        {
            field("Internet Invoicing"; Rec."Internet Invoicing")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies if Invoices sent over Internet only';
            }
        }
        addafter("Internet Invoicing")
        {
            field("No Internet/Paper Invoice"; Rec."No Internet/Paper Invoice")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies if Invoice sent by Email only';
                Visible = lAccGroup;
            }
        }
        addafter("VAT Registration No.")
        {
            field("Federal ID No."; Rec."Federal ID No.")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the federal identification number for this customer.';
            }
        }
        addafter("Shipping Advice")
        {
            field("Ship on Sales Order"; Rec."Ship on Sales Order")
            {
                ApplicationArea = All;
                ToolTip = 'Specify if Work Orders should use Sales Order document for shipping.';
            }
        }
        addafter("Tax Liable")
        {
            group("Tax Exempt Certificate Details")
            {
                Caption = 'Tax Exempt Certificate Details';
                Visible = ShowTaxExemptFields;

                field("Has Tax Exempt Certificate"; GetHasAnyTaxExemptCertificate())
                {
                    ApplicationArea = All;
                    StyleExpr = TaxExemptStyleExpr;
                    Caption = 'Has Tax Exempt Certificate';
                    Editable = false;

                    trigger OnDrillDown()
                    begin
                        ShowAllCertificates();
                    end;
                }
                field("Tax Exempt Cert. Count"; Rec."Tax Exempt Cert. Count")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        TaxExemptCert: Record "Tax Exempt Certificate";
                    begin
                        TaxExemptCert.SetRange("Customer No.", Rec."No.");
                        TaxExemptCert.SetRange("Ship-to Code", '');
                        Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
                    end;
                }
                field("Total Tax Exempt Cert. Count"; Rec."Total Tax Exempt Cert. Count")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        TaxExemptCert: Record "Tax Exempt Certificate";
                    begin
                        TaxExemptCert.SetRange("Customer No.", Rec."No.");
                        Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
                    end;
                }
                field("Total Valid Tax Exempt Count"; Rec."Total Valid Tax Exempt Count")
                {
                    ApplicationArea = All;
                    StyleExpr = ValidCertStyleExpr;

                    trigger OnDrillDown()
                    var
                        TaxExemptCert: Record "Tax Exempt Certificate";
                    begin
                        TaxExemptCert.SetRange("Customer No.", Rec."No.");
                        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
                        TaxExemptCert.SetRange("Is Expired", false);
                        Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
                    end;
                }
                field("Ship-to Certificate Count"; GetShipToCertificateCount())
                {
                    ApplicationArea = All;
                    Caption = 'Ship-to Certificate Count';
                    Editable = false;

                    trigger OnDrillDown()
                    var
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                    begin
                        ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
                        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
                        ShipToTaxExemptCert.SetRange("Is Expired", false);
                        Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                    end;
                }
                field("Combined Certificate Count"; GetCombinedCertificateCount())
                {
                    ApplicationArea = All;
                    Caption = 'Combined Certificate Count';
                    Editable = false;
                    StyleExpr = CombinedCertStyleExpr;
                }
            }
        }
    }
    actions
    {
        modify(NewSalesInvoice)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewSalesCreditMemo)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewSalesOrderAddin)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewSalesQuoteAddin)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewSalesInvoiceAddin)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewSalesCreditMemoAddin)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewServiceQuote)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewServiceInvoice)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewServiceOrder)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewSalesReturnOrder)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewServiceCreditMemo)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewReminder)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(NewFinanceChargeMemo)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Direct Debit Mandates")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Ledger E&ntries")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(Action76)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("S&ales")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Entry Statistics")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Statistics by C&urrencies")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Item &Tracking Entries")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        /*
        //ver. 25.3 SII 02222025
        modify(Prices)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        */
        modify(Invoices)
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Return Orders")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify("Issued Documents")
        {
            //ApplicationArea = All; 
            Visible = lAccGroup;
        }
        modify("Sales Journal")
        {
            Visible = lAccGroup;
        }
        modify("Post Cash Receipts")
        {
            Visible = lAccGroup;
        }
        modify(PaymentRegistration)
        {
            Visible = lAccGroup;
        }
        modify("Bank Accounts")
        {
            Visible = lAccGroup;
        }
        modify("&Jobs")
        {
            ApplicationArea = All;
            Visible = lAccGroup;
        }
        modify(Service)
        {
            //ApplicationArea = All;
            Visible = false;
        }
        modify(NewBlanketSalesOrder)
        {
            Promoted = true;
            PromotedCategory = Category4;
        }
        modify("Aged Accounts Receivable")
        {
            Visible = lAccGroup;
        }
        modify("Account Detail")
        {
            Visible = lAccGroup;
        }
        modify("Cash Applied")
        {
            Visible = lAccGroup;
            ApplicationArea = All;
        }
        modify("Customer Jobs (Price)")
        {
            Visible = lAccGroup;
        }
        modify("Customer/Item Statistics")
        {
            Visible = lAccGroup;
        }
        modify("Customer Jobs (Cost)")
        {
            Visible = lAccGroup;
        }
        modify("Report Statement")
        {
            Visible = lAccGroup;
        }
        modify(BackgroundStatement)
        {
            Visible = lAccGroup;
        }
        // Add changes to page actions here
        addafter("Entry Statistics")
        {
            action(Services)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                    //DistIntegration.IMShowCustServList(Rec);  //RSK Missing Page
                end;
            }
        }
        addafter("&Customer")
        {
            group("Tax Exempt Certificates")
            {
                Caption = 'Tax Exempt Certificates';
                Image = Certificate;
                Visible = false;

                action("Tax Exempt Certificate List")
                {
                    ApplicationArea = All;
                    Caption = 'All Tax Exempt Certificates';
                    Image = List;

                    trigger OnAction()
                    begin
                        ShowAllCertificates();
                    end;
                }
                action("Default Address Certificates")
                {
                    ApplicationArea = All;
                    Caption = 'Default Address Certificates';
                    Image = List;

                    trigger OnAction()
                    var
                        TaxExemptCert: Record "Tax Exempt Certificate";
                    begin
                        TaxExemptCert.SetRange("Customer No.", Rec."No.");
                        TaxExemptCert.SetRange("Ship-to Code", '');
                        Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
                    end;
                }
                action("New Tax Exempt Certificate")
                {
                    ApplicationArea = All;
                    Caption = 'New Tax Exempt Certificate';
                    Image = New;

                    trigger OnAction()
                    var
                        TaxExemptCert: Record "Tax Exempt Certificate";
                        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
                        EntryNo: Integer;
                    begin
                        EntryNo := TaxExemptCertMgt.CreateCertificateFromCustomer(Rec."No.");
                        Commit();
                        TaxExemptCert.Get(EntryNo);
                        Page.Run(Page::"Tax Exempt Certificate Card", TaxExemptCert);
                        CurrPage.Update();
                    end;
                }
                action("Check Certificate Validity")
                {
                    ApplicationArea = All;
                    Caption = 'Check Certificate Validity';
                    Image = Approve;

                    trigger OnAction()
                    var
                        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
                        CustomerLevelCertCount: Integer;
                        ShipToLegacyCertCount: Integer;
                        ShipToDedicatedCertCount: Integer;
                        TotalMainTableCertCount: Integer;
                        MessageText: Text;
                        TaxExemptCert: Record "Tax Exempt Certificate";
                    begin
                        CustomerLevelCertCount := TaxExemptCertMgt.GetValidCertificatesForCustomerShipTo(Rec."No.", '');
                        TaxExemptCert.SetRange("Customer No.", Rec."No.");
                        TaxExemptCert.SetFilter("Ship-to Code", '<>%1', '');
                        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
                        TaxExemptCert.SetRange("Is Expired", false);
                        ShipToLegacyCertCount := TaxExemptCert.Count();
                        ShipToDedicatedCertCount := GetShipToCertificateCount();
                        TotalMainTableCertCount := CustomerLevelCertCount + ShipToLegacyCertCount;
                        MessageText := StrSubstNo('Certificate Summary for Customer %1:\', Rec."No.");
                        MessageText += StrSubstNo('- %1 customer-level certificate(s) (applies to all addresses)\', CustomerLevelCertCount);
                        MessageText += StrSubstNo('- %1 ship-to specific certificate(s) (legacy entries in main table)\', ShipToLegacyCertCount);
                        MessageText += StrSubstNo('- %1 ship-to certificate(s) (dedicated ship-to table)\', ShipToDedicatedCertCount);
                        MessageText += StrSubstNo('- %1 total valid certificate(s) from main table\', TotalMainTableCertCount);
                        MessageText += StrSubstNo('- %1 total valid certificate(s) across all sources', TotalMainTableCertCount + ShipToDedicatedCertCount);
                        Message(MessageText);
                    end;
                }
                action("Ship-to Address Certificates")
                {
                    ApplicationArea = All;
                    Caption = 'Ship-to Address Certificates';
                    Image = List;

                    trigger OnAction()
                    var
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                    begin
                        ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
                        Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                    end;
                }
                action("View All Certificates")
                {
                    ApplicationArea = All;
                    Caption = 'View All Certificates';
                    Image = Certificate;
                    Promoted = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    begin
                        ShowAllCertificates();
                    end;
                }
                action("Toggle Tax Exempt Fields")
                {
                    ApplicationArea = All;
                    Caption = 'Show/Hide Tax Exempt Fields';
                    Image = View;
                    Promoted = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    begin
                        ShowTaxExemptFields := not ShowTaxExemptFields;
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }
    var
        myInt: Integer;
        DistIntegration: Codeunit "Dist. Integration";
        txtAnswer: Text[120];
        AcctCode: Label 'ADVACO ACCOUNTING';
        SalesCode: Label 'ADVACO SALES';
        SysFunctions: Codeunit systemFunctionalLibrary;
        Permiss: Label 'SUPER';
        lAccGroup: Boolean;
        lSalesGroup: Boolean;
        TaxExemptStyleExpr: Text;
        ValidCertStyleExpr: Text;
        ShowTaxExemptFields: Boolean;
        CombinedCertStyleExpr: Text;

    trigger OnAfterGetRecord()
    begin
        SetStyleExpressions();
    end;

    trigger OnOpenPage()
    var
        AccessControl: Record "Access Control";
        Ok: Boolean;
        User: Record User;
    begin
        ShowTaxExemptFields := false;
        /*
            ///--! Permission level check code.
            User.Get(UserSecurityId);
            //User.CalcFields("User Name");
            Ok := true;
            User.SetRange("User Security ID", User."User Security ID");

            //See if user is SUPER
            //user.setrange(user."User Name", userid);
            ///--!
            // Add the role for Accounting!
            IF User.FindFirst() THEN begin

                AccessControl.setrange("User Security ID", User."User Security ID");
                IF AccessControl.find('-') THEN begin
                    repeat
                        ///--! To add what role is for accounting?? 
                        //if (AccessControl."Role ID" = 'SUPER') or (AccessControl."Role ID" = 'ADV-ACCT') THEN                
                        if AccessControl."Role ID" = 'SUPER' THEN
                            OK := FALSE;
                    until AccessControl.next = 0;

                end;
            END;
            IF Ok THEN
                ERROR('This Customer Card is for Accounting Only')
            else
                lAccGroup := true;

            //lAccGroup := false;
        end;
    */
        // initialize group flag
        lAccGroup := false;
        //lSalesGroup := false;
        //lShipGroup := false;
        ///--! Permission level check code. 
        User.Get(UserSecurityId);
        Ok := true;
        User.SetRange("User Security ID", User."User Security ID");
        //Member.SetRange("User Security ID", User."User Security ID");
        lAccGroup := SysFunctions.getIfSingleGroupId(AcctCode, txtAnswer);
        if not lAccGroup then lAccGroup := SysFunctions.getIfSingleRoleId(Permiss, txtAnswer);
        if not lSalesGroup then lSalesGroup := SysFunctions.getIfSingleGroupId(SalesCode, txtAnswer);
        //if not (lAccGroup or lSalesGroup) then
        //   lShipGroup := SysFunctions.getIfSingleGroupId(ShipCode, txtAnswer);
        if not (lAccGroup or lSalesGroup) then begin
            Error('You must be member of Accounting or Sales group to open this page.');
        end;
        //See if user is SUPER
        //user.setrange(user."User Name", userid);  
        ///--! 
        // Add the role for Accounting! 
        /*IF User.FindFirst() THEN begin 

                AccessControl.setrange("User Security ID",  User."User Security ID");
                IF AccessControl.find('-') THEN begin
                    repeat
                        ///--! To add what role is for accounting?? 
                        //if (AccessControl."Role ID" = 'SUPER') or (AccessControl."Role ID" = 'ADV-ACCT') THEN                
                        if AccessControl."Role ID" = 'SUPER' THEN
                            OK := FALSE;
                    until AccessControl.next = 0;

                end;
            END;

            if Ok then
                ERROR('This Customer Card is for Accounting Only')
            else
               lAccGroup := true;
            */
    end;

    local procedure SetStyleExpressions()
    begin
        Rec.CalcFields("Has Tax Exempt Certificate", "Total Valid Tax Exempt Count");
        if GetHasAnyTaxExemptCertificate() then
            TaxExemptStyleExpr := 'Favorable'
        else
            TaxExemptStyleExpr := '';
        if Rec."Total Valid Tax Exempt Count" > 0 then
            ValidCertStyleExpr := 'Favorable'
        else
            ValidCertStyleExpr := 'Unfavorable';
        if (Rec."Total Valid Tax Exempt Count" > 0) or (GetShipToCertificateCount() > 0) then
            CombinedCertStyleExpr := 'Favorable'
        else
            CombinedCertStyleExpr := 'Unfavorable';
    end;

    local procedure GetShipToCertificateCount(): Integer
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
        ShipToTaxExemptCert.SetRange("Is Expired", false);
        exit(ShipToTaxExemptCert.Count());
    end;

    local procedure GetCombinedCertificateCount(): Integer
    var
        CustomerCertCount: Integer;
        ShipToCertCount: Integer;
    begin
        Rec.CalcFields("Total Valid Tax Exempt Count");
        CustomerCertCount := Rec."Total Valid Tax Exempt Count";
        ShipToCertCount := GetShipToCertificateCount();
        exit(CustomerCertCount + ShipToCertCount);
    end;

    local procedure GetHasAnyTaxExemptCertificate(): Boolean
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        TaxExemptCert.SetRange("Customer No.", Rec."No.");
        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
        TaxExemptCert.SetRange("Is Expired", false);
        if not TaxExemptCert.IsEmpty() then exit(true);
        ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
        ShipToTaxExemptCert.SetRange("Is Expired", false);
        if not ShipToTaxExemptCert.IsEmpty() then exit(true);
        exit(false);
    end;

    local procedure ShowAllCertificates()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        CustomerCertCount: Integer;
        ShipToCertCount: Integer;
        TotalCount: Integer;
        MessageText: Text;
        MenuChoice: Integer;
    begin
        TaxExemptCert.SetRange("Customer No.", Rec."No.");
        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
        TaxExemptCert.SetRange("Is Expired", false);
        CustomerCertCount := TaxExemptCert.Count();
        ShipToCertCount := GetShipToCertificateCount();
        TotalCount := CustomerCertCount + ShipToCertCount;
        if TotalCount = 0 then begin
            Message('No valid tax exempt certificates found for this customer.');
            exit;
        end;
        if (CustomerCertCount > 0) and (ShipToCertCount = 0) then begin
            TaxExemptCert.Reset();
            TaxExemptCert.SetRange("Customer No.", Rec."No.");
            Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
            exit;
        end;
        if (CustomerCertCount = 0) and (ShipToCertCount > 0) then begin
            ShipToTaxExemptCert.Reset();
            ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
            Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
            exit;
        end;
        MessageText := StrSubstNo('Customer has %1 total valid certificate(s):\', TotalCount);
        MessageText += StrSubstNo('- %1 for default address (Customer-level)\', CustomerCertCount);
        MessageText += StrSubstNo('- %1 for ship-to addresses (Ship-to level)\', ShipToCertCount);
        MessageText += '\Choose how to view certificates:';
        MenuChoice := StrMenu('Customer Certificates Only,Ship-to Certificates Only,View Both (Sequential),Unified View (All in One List),Cancel', 4, MessageText);
        case MenuChoice of
            1:
                begin
                    TaxExemptCert.Reset();
                    TaxExemptCert.SetRange("Customer No.", Rec."No.");
                    Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
                end;
            2:
                begin
                    ShipToTaxExemptCert.Reset();
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            3:
                begin
                    Message('First viewing Customer Certificates (Default Address)...');
                    TaxExemptCert.Reset();
                    TaxExemptCert.SetRange("Customer No.", Rec."No.");
                    Page.RunModal(Page::"Tax Exempt Certificate List", TaxExemptCert);
                    Message('Now viewing Ship-to Certificates...');
                    ShipToTaxExemptCert.Reset();
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            4:
                begin
                    ShowUnifiedCertificateView();
                end;
        end;
    end;

    local procedure ShowUnifiedCertificateView()
    var
        UnifiedTaxExemptCertList: Page "Unified Tax Exempt Cert. List";
    begin
        UnifiedTaxExemptCertList.SetCustomerFilter(Rec."No.");
        UnifiedTaxExemptCertList.RunModal();
    end;

    var
}
