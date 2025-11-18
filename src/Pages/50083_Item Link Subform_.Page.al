page 50083 "Item Link Subform"
{
    //AutoSplitKey = true;
    Caption = 'Children';
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;
    PageType = ListPart;
    SourceTable = "Item Link";

    //SourceTableView = WHERE("Parent Item" = FILTER("Parent Item"));
    //SourceTableView = WHERE("Document Type" = FILTER(Order));
    /*
    AutoSplitKey = true;
    Caption = 'Lines';
    DelayedInsert = true;
    LinksAllowed = false;
    MultipleNewLines = true;
    PageType = ListPart;
    SourceTable = "Sales Line";
    SourceTableView = WHERE("Document Type" = FILTER(Order));

    */
    layout
    {
        area(Content)
        {
            repeater(GroupName)
            {
                field("Child Item"; Rec."Child Item")
                {
                    ApplicationArea = All;
                    TableRelation = Item."No.";
                }
                field("Child Name"; Rec."Child Name")
                {
                    ApplicationArea = All;
                }
                field(Blocked; Rec.Blocked)
                {
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ActionName)
            {
                ApplicationArea = All;

                trigger OnAction();
                begin
                end;
            }
        }
    }
}
