table 50225 "Quote Options Temp"
{
    TableType = Temporary;
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Option ID"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(2; "Option Name"; Text[30])
        {
            DataClassification = ToBeClassified;
        }
        field(3; "Option Value";Enum QuoteOptions)
        {
            DataClassification = ToBeClassified;
        }
        field(4; Selected; Boolean)
        {
            DataClassification = ToBeClassified;
        }
    }
    keys
    {
        key(PK; "Option ID")
        {
            Clustered = true;
        }
    }
    procedure PopulateQuoteOptions()
    begin
        Reset();
        DeleteAll();
        // Add None option
        Init();
        "Option ID":=1;
        "Option Name":='None';
        "Option Value":="Option Value"::" ";
        Selected:=false;
        Insert();
        // Add Accepted option  
        Init();
        "Option ID":=2;
        "Option Name":='Accepted';
        "Option Value":="Option Value"::Accepted;
        Selected:=false;
        Insert();
    end;
    procedure GetSelectionFilter(): Text var
        FilterText: Text;
        FirstItem: Boolean;
    begin
        FilterText:='';
        FirstItem:=true;
        Reset();
        SetRange(Selected, true);
        if FindSet()then repeat if not FirstItem then FilterText+='|';
                FilterText+="Option Name";
                FirstItem:=false;
            until Next() = 0;
        exit(FilterText);
    end;
    procedure SetSelectionFromFilter(FilterValue: Text)
    var
        SelectedOptions: List of[Text];
        OptionText: Text;
        i: Integer;
    begin
        // Parse filter value (supports format like "None|Accepted")
        SelectedOptions:=FilterValue.Split('|');
        Reset();
        if FindSet()then repeat Selected:=false;
                for i:=1 to SelectedOptions.Count()do begin
                    SelectedOptions.Get(i, OptionText);
                    if "Option Name" = OptionText.Trim()then begin
                        Selected:=true;
                        break;
                    end;
                end;
                Modify();
            until Next() = 0;
    end;
}
