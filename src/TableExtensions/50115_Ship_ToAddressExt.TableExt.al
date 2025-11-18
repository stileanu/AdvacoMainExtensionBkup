tableextension 50115 Ship_ToAddressExt extends "Ship-to Address"
{
    fields
    {
        field(50000; "Inside Sales"; Code[3])
        {
            Caption = 'Inside Sales';
        }
        field(50001; Rep; Code[3])
        {
            Caption = 'Rep';
        }
        field(50004; "Shipment Approved"; Boolean)
        {
            Caption = 'Shipment Approved';
        }
        field(50005; "Freight include in Price"; Boolean)
        {
            Caption = 'Freight include in Price';
        }
        field(50200; "Has Tax Exempt Certificate"; Boolean)
        {
            Caption = 'Has Tax Exempt Certificate';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = exist("Ship-to Tax Exempt Certificate" where("Customer No." = field("Customer No."), "Ship-to Code" = field(Code), "Status" = const(Verified), "Is Expired" = const(false)));
        }
        field(50201; "Tax Exempt Cert. Count"; Integer)
        {
            Caption = 'Tax Exempt Certificate Count';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = count("Ship-to Tax Exempt Certificate" where("Customer No." = field("Customer No."), "Ship-to Code" = field(Code)));
        }
        field(50202; "Valid Tax Exempt Cert. Count"; Integer)
        {
            Caption = 'Valid Tax Exempt Certificate Count';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = count("Ship-to Tax Exempt Certificate" where("Customer No." = field("Customer No."), "Ship-to Code" = field(Code), "Status" = const(Verified), "Is Expired" = const(false)));
        }
        field(50203; "Has State Tax Exempt Cert."; Boolean)
        {
            Caption = 'Has State Tax Exempt Certificate';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = exist("Ship-to Tax Exempt Certificate" where("Customer No." = field("Customer No."), "Ship-to State" = field(County), "Status" = const(Verified), "Is Expired" = const(false)));
        }
        field(50204; "State Tax Exempt Cert. Count"; Integer)
        {
            Caption = 'State Tax Exempt Certificate Count';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = count("Ship-to Tax Exempt Certificate" where("Customer No." = field("Customer No."), "Ship-to State" = field(County), "Status" = const(Verified), "Is Expired" = const(false)));
        }
        field(50205; "Combined Tax Exempt Status"; Boolean)
        {
            Caption = 'Combined Tax Exempt Status';
            Editable = false;
            FieldClass = FlowField;
            CalcFormula = exist("Ship-to Tax Exempt Certificate" where("Customer No." = field("Customer No."), "Ship-to State" = field(County), "Status" = const(Verified), "Is Expired" = const(false)));
        }
    }
    trigger OnAfterInsert()
    var
        Cust: Record Customer;
    begin
        Cust.GET("Customer No.");
        //>> HEF 01/18/01  02/01/01
        "Location Code" := 'MAIN';
        Rep := Cust.Rep;
        "Inside Sales" := Cust."Salesperson Code";
        "Tax Area Code" := 'MD';
        "Tax Liable" := Cust."Tax Liable";
        "Shipment Method Code" := Cust."Shipment Method Code";
        "Shipping Agent Code" := Cust."Shipping Agent Code";
    end;
}
