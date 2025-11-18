pageextension 62017 PostedPurchaseRcptSubformExt extends "Posted Purchase Rcpt. Subform"
{
    layout
    {
        // Add changes to page layout here
        addafter("Expected Receipt Date")
        {
            field("Orig. Expected Receipt Date"; Rec."Orig. Expected Receipt Date")
            {
                ApplicationArea = all;
            }
        }
    }
    var myInt: Integer;
}
