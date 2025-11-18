tableextension 50119 SalesLineExt extends "Sales Line"
{
    fields
    {
        modify("No.")
        {
        trigger OnAfterValidate()
        var
            SalesHeader: Record "Sales Header";
            Item: Record Item;
        begin
            if not SalesHeader.Get("Document Type", "Document No.")then;
            ///--! Added Get item rec
            if not Item.Get(Rec."No.")then;
            //>> HEF INSERT FOR SALES ORDER REPORT
            "Vendor No.":=Item."Vendor No.";
            "Vendor Item No.":=Item."Vendor Item No.";
            //<< HEF END INSERT
            //>> insert by HEF                              
            //ICE RSK 12/12/20 skip document type credit memo
            IF(SalesHeader."Ship-to County" = 'MD') and (salesheader."Document Type" <> salesheader."Document Type"::"Credit Memo")THEN BEGIN
                IF(SalesHeader."Tax Liable" = FALSE)THEN BEGIN
                    IF(SalesHeader."Tax Exemption No." = '') AND (SalesHeader."Exempt Organization" = '')THEN ERROR('Please complete the tax liability information on\' + 'the Sales Header before entering the Sales Lines.');
                END;
                IF(SalesHeader."Tax Liable" = TRUE)THEN BEGIN
                    IF(SalesHeader."Tax Area Code" = '')THEN ERROR('Tax Area Must be filled in');
                END;
            END;
        //<< end HEF insert
        end;
        }
        modify(Quantity)
        {
        trigger OnAfterValidate()
        begin
            // HEF ADVACO Auto Fill Commission Field for Type ITEM
            IF Rec.Type = Rec.Type::Item then begin
                Rec."Commission Calculated":=true;
            end;
        end;
        }
        field(50000; "Commission Calculated"; Boolean)
        {
            Caption = 'Commission Calculated';
        }
        field(50004; User; code[50])
        {
            Caption = 'User';
        }
        field(50100; "Vendor No."; Code[20])
        {
            Caption = 'Vendor No.';
        }
        field(50110; "Vendor Item No."; Text[20])
        {
            Caption = 'Vendor Item No.';
        }
        field(50120; Leadtime; Code[20])
        {
            Caption = 'Leadtime';
        }
        field(50130; "Shipped Qty."; Decimal)
        {
            Caption = 'Shipped Qty.';
        }
        field(50140; "Credit Card Fee"; Boolean)
        {
            Caption = 'Credit Card Fee';
        }
        field(50150; "Cross Reference Item"; Code[20])
        {
            Caption = 'Cross Reference Item';
        }
    }
    trigger OnAfterInsert()
    begin
        //>> HEF Add User Who Created File
        User:=USERID;
    //>> End Insert  
    end;
    trigger OnAfterModify()
    begin
        //>> Insert by HTCS RJK 01/23/01
        IF Type <> xRec.Type THEN BEGIN
            IF NOT CONFIRM('Are you sure you want to change the Sales Line Type?')THEN BEGIN
                ERROR('Sales Line reverted to original Type.');
            END;
        END;
    //>> End Insert
    end;
    var myInt: Integer;
}
