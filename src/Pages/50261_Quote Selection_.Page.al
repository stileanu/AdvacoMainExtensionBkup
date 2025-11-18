page 50261 "Quote Selection"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Quote Options Temp";
    Caption = 'Quote Selection';
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(QuoteOptions)
            {
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    Caption = 'Selected';
                    ToolTip = 'Select to include this quote option in the filter.';
                }
                field("Option Name"; Rec."Option Name")
                {
                    ApplicationArea = All;
                    Caption = 'Quote Option';
                    ToolTip = 'The quote option name.';
                    Editable = false;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Select All")
            {
                ApplicationArea = All;
                Caption = 'Select All';
                Image = SelectEntries;
                ToolTip = 'Select all quote options.';

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.ModifyAll(Selected, true);
                    CurrPage.Update(false);
                end;
            }
            action("Clear All")
            {
                ApplicationArea = All;
                Caption = 'Clear All';
                Image = ClearFilter;
                ToolTip = 'Clear all selections.';

                trigger OnAction()
                begin
                    Rec.Reset();
                    Rec.ModifyAll(Selected, false);
                    CurrPage.Update(false);
                end;
            }
        }
    }
    var
        SelectionRec: Record "Quote Options Temp";

    procedure SetSourceTable(var SourceTable: Record "Quote Options Temp")
    begin
        // Copy all records from source table to current table
        Rec.Reset();
        Rec.DeleteAll();
        SourceTable.Reset();
        if SourceTable.FindSet() then
            repeat
                Rec := SourceTable;
                Rec.Insert();
            until SourceTable.Next() = 0;
        CurrPage.Update(false);
    end;

    procedure SetPageSelectionFromFilter(FilterValue: Text)
    begin
        Rec.SetSelectionFromFilter(FilterValue);
        CurrPage.Update(false);
    end;

    procedure GetPageSelectionFilter(): Text
    begin
        exit(Rec.GetSelectionFilter());
    end;
}
