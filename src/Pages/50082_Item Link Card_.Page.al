page 50082 "Item Link Card"
{
    /*
    PageType = Worksheet;
    Caption = 'Item Links';
    ApplicationArea = All;
    UsageCategory = Administration;
    SourceTable = "Item Link";
    Editable = true;
    */
    ApplicationArea = Basic, Suite;
    AutoSplitKey = true;
    Caption = 'Item Links';
    //DataCaptionExpression = DataCaption;
    DelayedInsert = true;
    PageType = Worksheet;
    PromotedActionCategories = 'New,Process,Report,Page,Post/Print,Line,Account';
    SaveValues = true;
    SourceTable = "Item Link";
    UsageCategory = Tasks;

    layout
    {
        area(Content)
        {
            field("Parent Item"; Rec."Parent Item")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Parent Item Code';
                //Lookup = true;
                TableRelation = Item."No.";
                ToolTip = 'Specifies the Item Code for which you want to see/edit the children.';

                /*
                trigger OnLookup(var Text: Text): Boolean
                var
                    ItemNo: Record Item;
                begin
                    CurrPage.SaveRecord;
                    GenJnlManagement.LookupName(CurrentJnlBatchName, Rec);
                    GenJnlManagement.SetLastViewedJournalBatchName(PAGE::"Sales Journal", CurrentJnlBatchName);
                    SetControlAppearanceFromBatch();
                    CurrPage.Update(false);

                end;
                */
                trigger OnValidate()
                begin
                    /*GenJnlManagement.CheckName(CurrentJnlBatchName, Rec);
                    CurrentJnlBatchNameOnAfterVali;
                    GenJnlManagement.SetLastViewedJournalBatchName(PAGE::"Sales Journal", CurrentJnlBatchName);
                    */
                    Rec.SetRange("Parent Item", Rec."Parent Item");
                    CurrPage.Update(false);
                end;
            }
            repeater(ChildItem)
            {
                Caption = 'Child Items';

                field("Child Item"; Rec."Child Item")
                {
                    ApplicationArea = All;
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
        /*
            group(General)
            {
                ShowCaption = false;
                field(Parent; Rec."No.")
                {
                    ApplicationArea = All;
                    TableRelation = Item."No.";

                }
                part(ItemLink; "Item Link Subform")
                {
                    ApplicationArea = Basic, Suite;
                    Editable = DynamicEditable;
                    //Enabled = Rec."Parent Item" <> '';
                    SubPageLink = "Parent Item" = FIELD("No.");
                    UpdatePropagation = Both;
                    /*
                    part(SalesLines; "Sales Order Subform")
                    {
                        ApplicationArea = Basic, Suite;
                        Editable = DynamicEditable;
                        Enabled = "Sell-to Customer No." <> '';
                        SubPageLink = "Document No." = FIELD("No.");
                        UpdatePropagation = Both;
                    }*/
        }
    }
    actions
    {
        area(Processing)
        {
            action(ActionName)
            {
                ApplicationArea = All;

                trigger OnAction()
                begin
                end;
            }
        }
    }
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean begin
        if ParentItem <> '' then begin
            Rec."Parent Item":=ParentItem;
        end;
    end;
    trigger OnAfterGetCurrRecord()
    begin
        DynamicEditable:=CurrPage.Editable;
    end;
    var DynamicEditable: Boolean;
    ParentItem: Code[20];
}
