tableextension 50132 RequisitionLineExt extends "Requisition Line"
{
    fields
    {
        field(50000; "Work Order No."; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Work Order No.';
        }
    }
}
