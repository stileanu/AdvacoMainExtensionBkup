pageextension 62040 ItemLedgerEntriesExt extends "Item Ledger Entries"
{
    layout
    {
        modify("Serial No.")
        {
            ApplicationArea = All;
            Visible = true;
        }
        addafter("Lot No.")
        {
        // ver. 1.0.0.67
        /*
            field("Source Type"; Rec."Source Type") ///v22err
            {
                ApplicationArea = All;
                Visible = false;
            }
            field("Source No."; Rec."Source No.")   ///v22err
            {
                ApplicationArea = All;
                Visible = true;
            }
            */
        }
    }
}
