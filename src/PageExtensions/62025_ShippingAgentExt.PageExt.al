pageextension 62025 ShippingAgentExt extends "Shipping Agents"
{
    layout
    {
        // Add changes to page layout here
        addafter("Internet Address")
        {
            field("Account No. Required"; Rec."Account No. Required")
            {
                ApplicationArea = all;
            }
        }
    }
    var myInt: Integer;
}
