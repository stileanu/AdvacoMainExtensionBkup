table 50019 "Open File"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(10; "Key"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(20; "File Path"; Text[250])
        {
            DataClassification = ToBeClassified;
        }
        field(30; "User ID"; Code[50])
        {
            DataClassification = ToBeClassified;
        }
    }
    keys
    {
        key(PK; "Key")
        {
            Clustered = true;
        }
    }
}
