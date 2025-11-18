table 50240 "Unified Tax Exempt Cert Buffer"
{
    TableType = Temporary;
    Caption = 'Unified Tax Exempt Certificate Buffer';

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            DataClassification = SystemMetadata;
        }
        field(2; "Certificate Type"; Text[30])
        {
            Caption = 'Certificate Type';
            DataClassification = SystemMetadata;
        }
        field(3; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            DataClassification = CustomerContent;
        }
        field(4; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            DataClassification = CustomerContent;
        }
        field(5; "Ship-to Code"; Code[10])
        {
            Caption = 'Ship-to Code';
            DataClassification = CustomerContent;
        }
        field(6; "Ship-to Name"; Text[100])
        {
            Caption = 'Ship-to Name';
            DataClassification = CustomerContent;
        }
        field(7; "Certificate No."; Code[30])
        {
            Caption = 'Certificate No.';
            DataClassification = CustomerContent;
        }
        field(8; "Issue Date"; Date)
        {
            Caption = 'Issue Date';
            DataClassification = CustomerContent;
        }
        field(9; "Expiration Date"; Date)
        {
            Caption = 'Expiration Date';
            DataClassification = CustomerContent;
        }
        field(10; "Authority State"; Text[100])
        {
            Caption = 'Authority State';
            DataClassification = CustomerContent;
        }
        field(11; Status; Text[20])
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }
        field(12; "Is Expired"; Boolean)
        {
            Caption = 'Is Expired';
            DataClassification = CustomerContent;
        }
        field(13; "Document File Name"; Text[250])
        {
            Caption = 'Document File Name';
            DataClassification = CustomerContent;
        }
        field(14; "Has Document"; Boolean)
        {
            Caption = 'Has Document';
            DataClassification = CustomerContent;
        }
        field(15; "Source Entry No."; Integer)
        {
            Caption = 'Source Entry No.';
            DataClassification = SystemMetadata;
        }
        field(16; "Source Table"; Integer)
        {
            Caption = 'Source Table';
            DataClassification = SystemMetadata;
        }
        field(17; Notes; Text[250])
        {
            Caption = 'Notes';
            DataClassification = CustomerContent;
        }
        field(18; "Exemption Type"; Text[30])
        {
            Caption = 'Exemption Type';
            DataClassification = CustomerContent;
        }
        field(19; "Source Type"; Text[20])
        {
            Caption = 'Source Type';
            DataClassification = SystemMetadata;
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
    }
}
