codeunit 50206 "Ship-to Tax Exempt Integration"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Ship-to Code', false, false)]
    local procedure OnSalesHeaderValidateShipToCode(var Rec: Record "Sales Header")
    var
        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        IsExempt: Boolean;
        ExemptionReason: Text[100];
    begin
        if(Rec."Sell-to Customer No." = '') or (Rec."Ship-to Code" = '')then exit;
        // Check for valid tax exemption for ship-to address
        ShipToTaxExemptMgt.ValidateTaxExemptionForSale(Rec."Sell-to Customer No.", Rec."Ship-to Code", IsExempt, ExemptionReason);
        if IsExempt then begin
            // Set tax exempt status
            if ShipToTaxExemptMgt.GetValidCertificateForShipTo(Rec."Sell-to Customer No.", Rec."Ship-to Code", ShipToTaxExemptCert)then begin
                Rec."Tax Area Code":=ShipToTaxExemptCert."Tax Area Code";
                // You might want to set other tax-related fields here
                Message('Tax exemption applied for ship-to address based on certificate: %1', ShipToTaxExemptCert."Certificate No.");
            end;
        end;
    end;
    [EventSubscriber(ObjectType::Page, Page::"Sales Order", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnSalesOrderAfterGetRecord(var Rec: Record "Sales Header")
    begin
        ShowShipToTaxExemptWarnings(Rec);
    end;
    [EventSubscriber(ObjectType::Page, Page::"Sales Invoice", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnSalesInvoiceAfterGetRecord(var Rec: Record "Sales Header")
    begin
        ShowShipToTaxExemptWarnings(Rec);
    end;
    local procedure ShowShipToTaxExemptWarnings(var SalesHeader: Record "Sales Header")
    var
        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        ShipToAddress: Record "Ship-to Address";
    begin
        if(SalesHeader."Sell-to Customer No." = '') or (SalesHeader."Ship-to Code" = '')then exit;
        if not ShipToAddress.Get(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code")then exit;
        // Check if ship-to address has valid exemption
        if ShipToTaxExemptMgt.GetValidCertificateForShipTo(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code", ShipToTaxExemptCert)then begin
            // Check for expiring certificates
            if ShipToTaxExemptCert.ShowExpirationWarning()then Message('Warning: Ship-to address %1 (%2) has a tax exempt certificate that expires on %3. Certificate: %4', ShipToAddress.Code, ShipToAddress.Name, ShipToTaxExemptCert."Expiration Date", ShipToTaxExemptCert."Certificate No.");
        end;
    end;
    procedure ApplyTaxExemptionToSalesLine(var SalesLine: Record "Sales Line")
    var
        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
        SalesHeader: Record "Sales Header";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        if not SalesHeader.Get(SalesLine."Document Type", SalesLine."Document No.")then exit;
        if(SalesHeader."Ship-to Code" = '')then exit;
        if ShipToTaxExemptMgt.GetValidCertificateForShipTo(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code", ShipToTaxExemptCert)then begin
            // Apply tax exemption logic to the sales line
            case ShipToTaxExemptCert."Exemption Type" of ShipToTaxExemptCert."Exemption Type"::"Full Exemption": begin
                // Set line to be fully tax exempt
                SalesLine."Tax Area Code":=ShipToTaxExemptCert."Tax Area Code";
            end;
            ShipToTaxExemptCert."Exemption Type"::"Partial Exemption": begin
                // Apply partial exemption logic
                SalesLine."Tax Area Code":=ShipToTaxExemptCert."Tax Area Code";
            end;
            // Add other exemption type handling as needed
            end;
        end;
    end;
    procedure ValidateShipToTaxExemptStatus(CustomerNo: Code[20]; ShipToCode: Code[10]): Text var
        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        ValidationMsg: Text;
    begin
        if(CustomerNo = '') or (ShipToCode = '')then exit('No customer or ship-to address specified.');
        if not ShipToTaxExemptMgt.GetValidCertificateForShipTo(CustomerNo, ShipToCode, ShipToTaxExemptCert)then exit('Ship-to address does not have a valid tax exempt certificate.');
        ValidationMsg:=StrSubstNo('Valid certificate: %1', ShipToTaxExemptCert."Certificate No.");
        if ShipToTaxExemptCert.ShowExpirationWarning()then ValidationMsg+=StrSubstNo(' (Expires: %1)', ShipToTaxExemptCert."Expiration Date");
        exit(ValidationMsg);
    end;
    procedure GetShipToTaxExemptionDetails(CustomerNo: Code[20]; ShipToCode: Code[10]; var CertificateNo: Code[50]; var ExpirationDate: Date; var IsValid: Boolean)
    var
        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        Clear(CertificateNo);
        Clear(ExpirationDate);
        IsValid:=false;
        if ShipToTaxExemptMgt.GetValidCertificateForShipTo(CustomerNo, ShipToCode, ShipToTaxExemptCert)then begin
            CertificateNo:=ShipToTaxExemptCert."Certificate No.";
            ExpirationDate:=ShipToTaxExemptCert."Expiration Date";
            IsValid:=ShipToTaxExemptCert.IsValidForTax();
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnAfterValidateEvent', 'Type', false, false)]
    local procedure OnSalesLineValidateType(var Rec: Record "Sales Line")
    begin
        if Rec.Type <> Rec.Type::" " then ApplyTaxExemptionToSalesLine(Rec);
    end;
    [EventSubscriber(ObjectType::Table, Database::"Sales Line", 'OnAfterValidateEvent', 'No.', false, false)]
    local procedure OnSalesLineValidateNo(var Rec: Record "Sales Line")
    begin
        if Rec."No." <> '' then ApplyTaxExemptionToSalesLine(Rec);
    end;
    procedure ShowTaxExemptCertificatesForShipTo(CustomerNo: Code[20]; ShipToCode: Code[10])
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.SetRange("Customer No.", CustomerNo);
        ShipToTaxExemptCert.SetRange("Ship-to Code", ShipToCode);
        Page.RunModal(Page::"Ship-to Tax Exempt Cert. List", ShipToTaxExemptCert);
    end;
    procedure CreateTaxExemptCertForShipTo(CustomerNo: Code[20]; ShipToCode: Code[10])
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        ShipToTaxExemptMgt: Codeunit "Ship-to Tax Exempt Mgt.";
        EntryNo: Integer;
    begin
        EntryNo:=ShipToTaxExemptMgt.CreateCertificateFromShipTo(CustomerNo, ShipToCode);
        Commit(); // Commit the transaction before opening the page
        ShipToTaxExemptCert.Get(EntryNo);
        Page.Run(Page::"Ship-to Tax Exempt Cert. Card", ShipToTaxExemptCert);
    end;
}
