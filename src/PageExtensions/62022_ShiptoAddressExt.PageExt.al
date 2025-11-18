pageextension 62022 ShiptoAddressExt extends "Ship-to Address"
{
    layout
    {
        // Add changes to page layout here
        addafter("Last Date Modified")
        {
            field("Inside Sales"; Rec."Inside Sales")
            {
                ApplicationArea = all;
            }
            field(Rep; Rec.Rep)
            {
                ApplicationArea = all;
            }
            field("Shipment Approved"; Rec."Shipment Approved")
            {
                ApplicationArea = all;
            }
            field("Freight include in Price"; Rec."Freight include in Price")
            {
                ApplicationArea = all;
            }
        }
        addafter("Tax Liable")
        {
            field("Has Tax Exempt Certificate"; Rec."Has Tax Exempt Certificate")
            {
                ApplicationArea = All;
                StyleExpr = TaxExemptStyleExpr;

                trigger OnDrillDown()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                    ShipToTaxExemptCert.SetRange("Ship-to Code", Rec.Code);
                    ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
                    ShipToTaxExemptCert.SetRange("Is Expired", false);
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            }
            field("Tax Exempt Cert. Count"; Rec."Tax Exempt Cert. Count")
            {
                ApplicationArea = All;

                trigger OnDrillDown()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.Reset();
                    ShipToTaxExemptCert.SetCurrentKey("Customer No.", "Ship-to Code");
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                    ShipToTaxExemptCert.SetRange("Ship-to Code", Rec.Code);
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            }
            field("Valid Tax Exempt Cert. Count"; Rec."Valid Tax Exempt Cert. Count")
            {
                ApplicationArea = All;
                StyleExpr = ValidCertStyleExpr;

                trigger OnDrillDown()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                    ShipToTaxExemptCert.SetRange("Ship-to Code", Rec.Code);
                    ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
                    ShipToTaxExemptCert.SetRange("Is Expired", false);
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            }
            group("State-Based Tax Exemption")
            {
                Caption = 'State-Based Tax Exemption';

                field("Has State Tax Exempt Cert."; Rec."Has State Tax Exempt Cert.")
                {
                    ApplicationArea = All;
                    StyleExpr = StateTaxExemptStyleExpr;

                    trigger OnDrillDown()
                    var
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                        ShipToAddress: Record "Ship-to Address";
                    begin
                        ShipToTaxExemptCert.Reset();
                        ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                        ShipToTaxExemptCert.SetRange("Ship-to State", Rec.County);
                        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
                        ShipToTaxExemptCert.SetRange("Is Expired", false);
                        Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                    end;
                }
                field("State Tax Exempt Cert. Count"; Rec."State Tax Exempt Cert. Count")
                {
                    ApplicationArea = All;

                    trigger OnDrillDown()
                    var
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                    begin
                        ShipToTaxExemptCert.Reset();
                        ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                        ShipToTaxExemptCert.SetRange("Ship-to State", Rec.County);
                        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
                        ShipToTaxExemptCert.SetRange("Is Expired", false);
                        Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                    end;
                }
            }
        }
    }
    actions
    {
        addafter("&Address")
        {
            group("Tax Exempt Certificates")
            {
                Caption = 'Tax Exempt Certificates';
                Image = Certificate;
                Visible = false;

                action("Ship-to Tax Exempt Cert. List")
                {
                    ApplicationArea = All;
                    Caption = 'View Tax Exempt Certificates';
                    Image = List;
                    Promoted = true;
                    PromotedCategory = Process;

                    trigger OnAction()
                    var
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                    begin
                        ShipToTaxExemptCert.Reset();
                        ShipToTaxExemptCert.SetCurrentKey("Customer No.", "Ship-to Code");
                        ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                        ShipToTaxExemptCert.SetRange("Ship-to Code", Rec.Code);
                        Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                    end;
                }
                action("New Ship-to Tax Exempt Cert.")
                {
                    ApplicationArea = All;
                    Caption = 'New Tax Exempt Certificate';
                    Image = New;
                    Promoted = true;
                    PromotedCategory = New;

                    trigger OnAction()
                    var
                        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
                        EntryNo: Integer;
                    begin
                        EntryNo := ShipToTaxExemptMgt.CreateCertificateFromShipTo(Rec."Customer No.", Rec.Code);
                        Commit();
                        ShipToTaxExemptCert.Get(EntryNo);
                        Page.Run(Page::"Ship-to Tax Exempt Cert. Card", ShipToTaxExemptCert);
                        CurrPage.Update();
                    end;
                }
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        SetStyleExpressions();
    end;

    var
        myInt: Integer;
        TaxExemptStyleExpr: Text;
        ValidCertStyleExpr: Text;
        StateTaxExemptStyleExpr: Text;

    local procedure SetStyleExpressions()
    begin
        Rec.CalcFields("Has Tax Exempt Certificate", "Valid Tax Exempt Cert. Count", "Has State Tax Exempt Cert.", "State Tax Exempt Cert. Count");
        if Rec."Has Tax Exempt Certificate" then
            TaxExemptStyleExpr := 'Favorable'
        else
            TaxExemptStyleExpr := '';
        if Rec."Valid Tax Exempt Cert. Count" > 0 then
            ValidCertStyleExpr := 'Favorable'
        else
            ValidCertStyleExpr := 'Unfavorable';
        if Rec."Has State Tax Exempt Cert." then
            StateTaxExemptStyleExpr := 'Favorable'
        else
            StateTaxExemptStyleExpr := '';
    end;
}
