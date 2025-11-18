pageextension 62006 ItemCardExt extends "Item Card"
{
    layout
    {
        // Add  changes to page layout 
        addbefore(Blocked)
        {
            field("UPS Shipping Surcharge"; Rec."UPS Shipping Surcharge")
            {
                ApplicationArea = all;
            }
        }
        modify("Search Description")
        {
            ShowMandatory = true;
            QuickEntry = true;
        }
        addafter(Description)
        {
            field("Model Type Display"; Rec."Model Type")
            {
                ApplicationArea = All;
                Caption = 'Model Type';
                Importance = Promoted;
            }
            field("Class Display"; Rec.Class)
            {
                ApplicationArea = All;
                Caption = 'Class';
                Importance = Promoted;
            }
        }
        addafter(Blocked)
        {
            field(Class; Rec.Class)
            {
                ApplicationArea = All;
            }
            field("Model Type"; Rec."Model Type")
            {
                ApplicationArea = All;
            }
        }
        addafter("Vendor Item No.")
        {
            field("RIA Reference Display"; Rec."RIA Reference")
            {
                ApplicationArea = All;
                Caption = 'RIA Reference';
                Importance = Additional;
            }
        }
        //ICE RSK 2/3/21 add qtyavailable
        addbefore("Qty. on Purch. Order")
        {
            field(QtyAvailable; QtyAvailable)
            {
                Caption = 'Qty. Available';
                ApplicationArea = All;
                Editable = false;
            }
            // ver. 1.0.0.71 20230808
            //field("Qty. on Blanket Purch. Order"; Rec."Qty. on Blanket Purch. Order")
            field("Qty. on Blanket Purch. Order"; Rec."Qty. Left on Blanket P. Order")
            {
                // ver. 1.0.0.71 20230808
                //Caption = 'Qty. on Blanket Orders';
                Caption = 'Qty. left on Blanket Orders';
                ApplicationArea = All;
            }
        }
        addafter("Purch. Unit of Measure")
        {
            field("Receiving Inspection"; Rec."Receiving Inspection")
            {
                ApplicationArea = All;
            }
            field("RIA Reference"; Rec."RIA Reference")
            {
                ApplicationArea = All;
                Enabled = lRecInspect;
            }
        }
        addbefore(ReorderPointParameters)
        {
            group(Advaco)
            {
                field("Manual Reorder Point"; Rec."Manual Reorder Point")
                {
                    ApplicationArea = All;
                    Caption = 'Manual Reorder Entry';
                    //Enabled = ReorderPointEnable;
                }
                field("Blanket Reorder Point"; Rec."Blanket Reorder Point")
                {
                    ApplicationArea = All;
                }
                field("Blanket Reorder Quantity"; Rec."Blanket Reorder Quantity")
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        addafter(AdjustInventory)
        {
            action(ReturnCommitted)
            {
                Caption = 'Return Committed';
                ApplicationArea = All;
                Image = Reuse;
                Promoted = true;
                PromotedCategory = Category4;
                ToolTip = 'Move Inventory Items from COMMITTED back to MAIN to be re-used.';
                PromotedOnly = true;

                trigger OnAction()
                begin
                    IF Rec.Class = 'ITEM' THEN
                        Page.RunModal(50055, Rec)
                    ELSE
                        Message('Return Commited is available for items only');
                end;
            }
            action(CorrectItemMethod)
            {
                Caption = 'Correct Item Cost Method';
                ApplicationArea = All;
                Image = Refresh;
                Promoted = true;
                PromotedCategory = Category4;
                Visible = lCorrectMethod;

                trigger OnAction()
                var
                    ItemMethodCorrect: codeunit ModifyItemCostMethod;
                begin
                    ItemMethodCorrect.Run();
                end;
            }
        }
        addlast(processing)
        {
            action("Search Similar Items")
            {
                ApplicationArea = All;
                Caption = 'Search Similar Items';
                Image = Find;

                trigger OnAction()
                var
                    ItemSearch: Record Item;
                    ItemList: Page "Item List";
                begin
                    ItemSearch.SetFilter("Model Type", '%1', Rec."Model Type");
                    ItemList.SetTableView(ItemSearch);
                    ItemList.Run();
                end;
            }
            action("Search by Vendor")
            {
                ApplicationArea = All;
                Caption = 'Search by Vendor';
                Image = Vendor;

                trigger OnAction()
                var
                    ItemSearch: Record Item;
                    ItemList: Page "Item List";
                begin
                    if Rec."Vendor No." <> '' then begin
                        ItemSearch.SetFilter("Vendor No.", '%1', Rec."Vendor No.");
                        ItemList.SetTableView(ItemSearch);
                        ItemList.Run();
                    end
                    else
                        Message('No vendor specified for this item.');
                end;
            }
        }
    }
    var
        Location: Record Location;
        ContractType: Option Sales,Purchase;
        DisplayMessage: Boolean;
        Exist: Boolean;
        QtyAvailable: Decimal;
        Item: Record Item;
        OldLocation: Record Location;
        Ok: Boolean;
        msgShowed: Boolean;
        ADVMSG001: Label 'Receiving Inspection required for Item %1, but no RIA Reference document path set.';
        RIAReferenceEnabled: Boolean;
        lRecInspect: Boolean;
        lCorrectMethod: Boolean;
        User: Record User;
        AcctCode: Label 'ADVACO ACCOUNTING';
        txtAnswer: Text[120];
        SysFunctions: Codeunit systemFunctionalLibrary;

    trigger OnOpenPage()
    var
        CostMethodOn: Boolean;
    begin
    end;

    trigger OnAfterGetRecord()
    begin
        Rec.SetRange("No.");
        QtyAvailable := 0;
        IF Item.GET(Rec."No.") THEN BEGIN
            Item.SETFILTER("Location Filter", '%1|%2', 'MAIN', 'COMMITTED');
            Item.CALCFIELDS(Inventory, "Qty. on Purch. Order", "Reserved Qty. on Inventory");
            QtyAvailable := (Item.Inventory - Item."Reserved Qty. on Inventory");
        END;
        // 05/24/12 Start
        msgShowed := FALSE;
        IF Rec."Receiving Inspection" THEN
            lRecInspect := TRUE
        ELSE
            lRecInspect := FALSE;
        // 05/24/12 End
        // initialize group flag
        lCorrectMethod := false;
        //lSalesGroup := false;
        //lShipGroup := false;
        ///--! Permission level check code. 
        User.Get(UserSecurityId);
        Ok := true;
        User.SetRange("User Security ID", User."User Security ID");
        //Member.SetRange("User Security ID", User."User Security ID");
        lCorrectMethod := SysFunctions.getIfSingleGroupId(AcctCode, txtAnswer);
        // ver 1.0.0.45 
        // only accounting group can run it
        // ver 1.0.0.44
        // Allow John to address all items 
        //lCorrectMethod := true;
    end;
}
