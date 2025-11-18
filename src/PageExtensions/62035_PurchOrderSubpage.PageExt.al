pageextension 62035 PurchOrderSubpage extends "Purchase Order Subform"
{
    layout
    {
        addafter("No.")
        {
            field("iceDescription 2"; Rec."Description 2")
            {
                ApplicationArea = All;
                Visible = true;
                Caption = 'Vendor P/#';
            }
        }
        addafter("Line Amount")
        {
            field("Work Order No."; Rec."Work Order No.")
            {
                Caption = 'SO / WO#';
                ApplicationArea = all;
            }
        //ICE RSK 1/30/21 added
        // ver. 1.0.0.67
        /*
            field("Gen. Prod. Posting Group"; Rec."Gen. Prod. Posting Group")   ///v22err
            {
                ApplicationArea = all;
            }
            */
        }
    }
}
