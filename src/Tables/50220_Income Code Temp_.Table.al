table 50220 "Income Code Temp"
{
    TableType = Temporary;
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Code"; Text[20])
        {
            DataClassification = ToBeClassified;
        }
        field(2; "Description"; Text[50])
        {
            DataClassification = ToBeClassified;
        }
        field(10; Selected; Boolean)
        {
            DataClassification = ToBeClassified;
        }
    }
    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }
    procedure PopulateIncomeCodes()
    begin
        Reset();
        DeleteAll();
        // Insert all IncomeCode enum values using enum identifiers
        InsertIncomeCode(' ', 'None');
        InsertIncomeCode('Service', 'Service');
        InsertIncomeCode('Sales', 'Sales');
        InsertIncomeCode('Turbo', 'Turbo');
        InsertIncomeCode('Electronic', 'Electronic');
        InsertIncomeCode('Dry', 'Dry');
        InsertIncomeCode('Cryo', 'Cryo');
    end;
    local procedure InsertIncomeCode(CodeValue: Text[20]; DescriptionValue: Text[50])
    begin
        Init();
        Code:=CodeValue;
        Description:=DescriptionValue;
        Selected:=false;
        Insert();
    end;
}
