pageextension 62016 PostedSalesCreditMemoExt extends "Posted Sales Credit Memo"
{
    layout
    {
        // Add changes to page layout here
        addafter("Salesperson Code")
        {
            field(Rep; Rec.Rep)
            {
                ApplicationArea = all;
            }
        }
    }
    var myInt: Integer;
}
