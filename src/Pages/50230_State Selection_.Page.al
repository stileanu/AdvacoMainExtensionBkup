page 50230 "State Selection"
{
    Caption = 'State Selection';
    PageType = List;
    SourceTable = "State Code";
    MultipleNewLines = false;
    ShowFilter = false;
    Editable = true;

    layout
    {
        area(Content)
        {
            repeater(Control1)
            {
                field(Selected; Rec.Selected)
                {
                    ApplicationArea = All;
                    Caption = 'Selected';
                    Editable = true;
                }
                field("Code"; Rec."Code")
                {
                    ApplicationArea = All;
                    Caption = 'State Code';
                    Editable = false;
                }
                field("Name"; Rec."Name")
                {
                    ApplicationArea = All;
                    Caption = 'State Name';
                    Editable = false;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(SelectAll)
            {
                ApplicationArea = All;
                Caption = 'Select All';
                Image = SelectEntries;

                trigger OnAction()
                begin
                    Rec.ModifyAll(Selected, true);
                end;
            }
            action(ClearAll)
            {
                ApplicationArea = All;
                Caption = 'Clear All';
                Image = ClearLog;

                trigger OnAction()
                begin
                    Rec.ModifyAll(Selected, false);
                end;
            }
        }
    }
    trigger OnOpenPage()
    begin
        Rec.PopulateStates();
    end;
    procedure GetSelectionFilter(): Text var
        SelectedCodes: Text;
        FirstSelection: Boolean;
    begin
        SelectedCodes:='';
        FirstSelection:=true;
        Rec.Reset();
        Rec.SetRange(Selected, true);
        if Rec.FindSet()then repeat if not FirstSelection then SelectedCodes+='|'
                else
                    FirstSelection:=false;
                SelectedCodes+=Rec.Code;
            until Rec.Next() = 0;
        exit(SelectedCodes);
    end;
    procedure SetSelectionFromFilter(FilterText: Text)
    var
        StateCodes: List of[Text];
        RangeParts: List of[Text];
        CodeText: Text;
        StartCode: Text;
        EndCode: Text;
    begin
        // Clear all selections first
        Rec.ModifyAll(Selected, false);
        if FilterText = '' then exit;
        // Split by | for individual values or ranges
        StateCodes:=FilterText.Split('|');
        foreach CodeText in StateCodes do begin
            if CodeText.Contains('..')then begin
                // Handle range (e.g., "CA..FL")
                RangeParts:=CodeText.Split('..');
                if RangeParts.Count = 2 then begin
                    StartCode:=RangeParts.Get(1);
                    EndCode:=RangeParts.Get(2);
                    SelectRange(StartCode, EndCode);
                end;
            end
            else
            begin
                // Handle individual code
                Rec.Reset();
                Rec.SetRange(Code, CodeText);
                if Rec.FindFirst()then begin
                    Rec.Selected:=true;
                    Rec.Modify();
                end;
            end;
        end;
    end;
    local procedure SelectRange(StartCode: Text; EndCode: Text)
    var
        InRange: Boolean;
    begin
        Rec.Reset();
        InRange:=false;
        if Rec.FindSet()then repeat // Start selection when we reach the start code
                if Rec.Code = StartCode then InRange:=true;
                // Select if we're in range
                if InRange then begin
                    Rec.Selected:=true;
                    Rec.Modify();
                end;
                // Stop selection after the end code
                if Rec.Code = EndCode then InRange:=false;
            until Rec.Next() = 0;
    end;
}
