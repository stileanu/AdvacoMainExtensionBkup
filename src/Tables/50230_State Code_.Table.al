table 50230 "State Code"
{
    DataClassification = SystemMetadata;
    TableType = Temporary;

    fields
    {
        field(1; "Code"; Code[2])
        {
            Caption = 'State Code';
            DataClassification = SystemMetadata;
        }
        field(2; "Name"; Text[50])
        {
            Caption = 'State Name';
            DataClassification = SystemMetadata;
        }
        field(10; Selected; Boolean)
        {
            Caption = 'Selected';
            DataClassification = SystemMetadata;
        }
    }
    keys
    {
        key(PK; "Code")
        {
            Clustered = true;
        }
    }
    procedure PopulateStates()
    begin
        // Clear existing records
        DeleteAll();
        // Populate US States
        InsertState('AL', 'Alabama');
        InsertState('AK', 'Alaska');
        InsertState('AZ', 'Arizona');
        InsertState('AR', 'Arkansas');
        InsertState('CA', 'California');
        InsertState('CO', 'Colorado');
        InsertState('CT', 'Connecticut');
        InsertState('DE', 'Delaware');
        InsertState('FL', 'Florida');
        InsertState('GA', 'Georgia');
        InsertState('HI', 'Hawaii');
        InsertState('ID', 'Idaho');
        InsertState('IL', 'Illinois');
        InsertState('IN', 'Indiana');
        InsertState('IA', 'Iowa');
        InsertState('KS', 'Kansas');
        InsertState('KY', 'Kentucky');
        InsertState('LA', 'Louisiana');
        InsertState('ME', 'Maine');
        InsertState('MD', 'Maryland');
        InsertState('MA', 'Massachusetts');
        InsertState('MI', 'Michigan');
        InsertState('MN', 'Minnesota');
        InsertState('MS', 'Mississippi');
        InsertState('MO', 'Missouri');
        InsertState('MT', 'Montana');
        InsertState('NE', 'Nebraska');
        InsertState('NV', 'Nevada');
        InsertState('NH', 'New Hampshire');
        InsertState('NJ', 'New Jersey');
        InsertState('NM', 'New Mexico');
        InsertState('NY', 'New York');
        InsertState('NC', 'North Carolina');
        InsertState('ND', 'North Dakota');
        InsertState('OH', 'Ohio');
        InsertState('OK', 'Oklahoma');
        InsertState('OR', 'Oregon');
        InsertState('PA', 'Pennsylvania');
        InsertState('RI', 'Rhode Island');
        InsertState('SC', 'South Carolina');
        InsertState('SD', 'South Dakota');
        InsertState('TN', 'Tennessee');
        InsertState('TX', 'Texas');
        InsertState('UT', 'Utah');
        InsertState('VT', 'Vermont');
        InsertState('VA', 'Virginia');
        InsertState('WA', 'Washington');
        InsertState('WV', 'West Virginia');
        InsertState('WI', 'Wisconsin');
        InsertState('WY', 'Wyoming');
        InsertState('DC', 'District of Columbia');
    end;
    local procedure InsertState(StateCode: Code[2]; StateName: Text[50])
    begin
        Init();
        Code:=StateCode;
        Name:=StateName;
        Insert();
    end;
}
