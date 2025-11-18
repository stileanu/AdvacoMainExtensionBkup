pageextension 50208 "Ship-to Addr List Tax Exempt" extends "Ship-to Address List"
{
    layout
    {
        addafter("Country/Region Code")
        {
            field("Has Tax Exempt Certificate"; Rec."Has Tax Exempt Certificate")
            {
                ApplicationArea = All;
                ToolTip = 'Indicates if the ship-to address has a valid tax exempt certificate.';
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
            field("Valid Tax Exempt Cert. Count"; Rec."Valid Tax Exempt Cert. Count")
            {
                ApplicationArea = All;
                ToolTip = 'Shows the number of valid tax exempt certificates.';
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
        }
    }
    actions
    {
        addafter("&Address")
        {
            action("Ship-to Tax Exempt Cert.")
            {
                ApplicationArea = All;
                Caption = 'Tax Exempt Certificates';
                //--!!!
                Visible = false;
                Image = Certificate;
                ToolTip = 'View tax exempt certificates for this ship-to address.';

                trigger OnAction()
                var
                    ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
                begin
                    ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
                    ShipToTaxExemptCert.SetRange("Ship-to Code", Rec.Code);
                    Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
                end;
            }
        }
    }
    trigger OnAfterGetRecord()
    begin
        SetStyleExpressions();
    end;
    var TaxExemptStyleExpr: Text;
    ValidCertStyleExpr: Text;
    local procedure SetStyleExpressions()
    begin
        Rec.CalcFields("Has Tax Exempt Certificate", "Valid Tax Exempt Cert. Count");
        if Rec."Has Tax Exempt Certificate" then TaxExemptStyleExpr:='Favorable'
        else
            TaxExemptStyleExpr:='';
        if Rec."Valid Tax Exempt Cert. Count" > 0 then ValidCertStyleExpr:='Favorable'
        else
            ValidCertStyleExpr:='Unfavorable';
    end;
}
