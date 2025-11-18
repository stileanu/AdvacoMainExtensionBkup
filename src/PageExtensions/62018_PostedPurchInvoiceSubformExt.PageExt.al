pageextension 62018 PostedPurchInvoiceSubformExt extends "Posted Purch. Invoice Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter("No.")
        {
            field("iceDescription 2"; Rec."Description 2")
            {
                ApplicationArea = All;
                Visible = true;
                Caption = 'Vendor P/#';
            }
        }
        addafter(Description)
        {
            field("Work Order No."; Rec."Work Order No.")
            {
                ApplicationArea = all;
            }
        }
    }
    var myInt: Integer;
}
