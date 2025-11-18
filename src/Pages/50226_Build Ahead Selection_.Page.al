page 50226 "Build Ahead Selection"
{
    PageType = List;
    ApplicationArea = All;
    UsageCategory = Lists;
    SourceTable = "Build Ahead Options Temp";
    Caption = 'Build Ahead Selection';
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(BuildAheadOptions)
            {
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    Caption = 'Selected';
                    ToolTip = 'Select to include this build ahead option in the filter.';
                }
                field("Option Name"; Rec."Option Name")
                {
                    ApplicationArea = All;
                    Caption = 'Build Ahead Option';
                    ToolTip = 'The build ahead option name.';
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
                ToolTip = 'Select all build ahead options.';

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
        SelectionRec: Record "Build Ahead Options Temp";

    procedure SetSourceTable(var SourceTable: Record "Build Ahead Options Temp")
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
