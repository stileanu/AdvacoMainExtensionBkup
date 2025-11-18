pageextension 62020 SalesJournalExt extends "Sales Journal"
{
    layout
    {
        // Add changes to page layout here
        addafter("Shortcut Dimension 2 Code")
        {
            field(Rep; Rec.Rep)
            {
                ApplicationArea = all;
            }
        }
        modify("External Document No.")
        {
            Visible = true;
        }
    }
    var myInt: Integer;
}
