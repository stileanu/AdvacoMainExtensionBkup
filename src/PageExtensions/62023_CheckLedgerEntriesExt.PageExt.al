pageextension 62023 CheckLedgerEntriesExt extends "Check Ledger Entries"
{
    layout
    {
        // Add changes to page layout here
        addafter("Document No.")
        {
            field("Statement Status"; Rec."Statement Status")
            {
                ApplicationArea = all;
            }
        }
    }
    var myInt: Integer;
}
