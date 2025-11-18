codeunit 50201 "Tax Exempt Integration"
{
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Sell-to Customer No.', false, false)]
    local procedure OnSalesHeaderValidateCustomer(var Rec: Record "Sales Header")
    var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        TaxExemptCert: Record "Tax Exempt Certificate";
        IsExempt: Boolean;
        ExemptionReason: Text[100];
    begin
        if Rec."Sell-to Customer No." = '' then exit;
        // Check for valid tax exemption for ship-to address
        TaxExemptCertMgt.ValidateTaxExemptionForSale(Rec."Sell-to Customer No.", Rec."Ship-to Code", IsExempt, ExemptionReason);
        if IsExempt then begin
            // Set tax exempt status
            if TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(Rec."Sell-to Customer No.", Rec."Ship-to Code", TaxExemptCert)then begin
                Rec."Tax Area Code":=TaxExemptCert."Tax Area Code";
            // You might want to set other tax-related fields here
            end;
        end;
    end;
    [EventSubscriber(ObjectType::Table, Database::"Sales Header", 'OnAfterValidateEvent', 'Ship-to Code', false, false)]
    local procedure OnSalesHeaderValidateShipToCode(var Rec: Record "Sales Header")
    var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        TaxExemptCert: Record "Tax Exempt Certificate";
        IsExempt: Boolean;
        ExemptionReason: Text[100];
    begin
        if Rec."Sell-to Customer No." = '' then exit;
        // Re-check tax exemption when ship-to code changes
        TaxExemptCertMgt.ValidateTaxExemptionForSale(Rec."Sell-to Customer No.", Rec."Ship-to Code", IsExempt, ExemptionReason);
        if IsExempt then begin
            // Set tax exempt status
            if TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(Rec."Sell-to Customer No.", Rec."Ship-to Code", TaxExemptCert)then begin
                Rec."Tax Area Code":=TaxExemptCert."Tax Area Code";
            // You might want to set other tax-related fields here
            end;
        end;
    end;
    [EventSubscriber(ObjectType::Page, Page::"Sales Order", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnSalesOrderAfterGetRecord(var Rec: Record "Sales Header")
    begin
        ShowTaxExemptWarnings(Rec);
    end;
    [EventSubscriber(ObjectType::Page, Page::"Sales Invoice", 'OnAfterGetRecordEvent', '', false, false)]
    local procedure OnSalesInvoiceAfterGetRecord(var Rec: Record "Sales Header")
    begin
        ShowTaxExemptWarnings(Rec);
    end;
    local procedure ShowTaxExemptWarnings(var SalesHeader: Record "Sales Header")
    var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        TaxExemptCert: Record "Tax Exempt Certificate";
        Customer: Record Customer;
        ShipToInfo: Text;
    begin
        if SalesHeader."Sell-to Customer No." = '' then exit;
        if not Customer.Get(SalesHeader."Sell-to Customer No.")then exit;
        // Check if customer has valid exemption for the ship-to address
        if TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code", TaxExemptCert)then begin
            // Check for expiring certificates
            if TaxExemptCert.ShowExpirationWarning()then begin
                if TaxExemptCert."Ship-to Code" <> '' then ShipToInfo:=StrSubstNo(' for ship-to %1 (%2)', TaxExemptCert."Ship-to Code", TaxExemptCert."Ship-to Name")
                else
                    ShipToInfo:='';
                Message('Warning: Customer %1 has a tax exempt certificate%2 that expires on %3. Certificate: %4', Customer.Name, ShipToInfo, TaxExemptCert."Expiration Date", TaxExemptCert."Certificate No.");
            end;
        end;
    end;
    procedure ApplyTaxExemptionToSalesLine(var SalesLine: Record "Sales Line")
    var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        SalesHeader: Record "Sales Header";
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        if not SalesHeader.Get(SalesLine."Document Type", SalesLine."Document No.")then exit;
        if TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code", TaxExemptCert)then begin
            // Apply tax exemption logic to the sales line
            case TaxExemptCert."Exemption Type" of TaxExemptCert."Exemption Type"::"Full Exemption": begin
                // Set line to be fully tax exempt
                SalesLine."Tax Area Code":=TaxExemptCert."Tax Area Code";
            end;
            TaxExemptCert."Exemption Type"::"Partial Exemption": begin
                // Apply partial exemption logic
                SalesLine."Tax Area Code":=TaxExemptCert."Tax Area Code";
            end;
            // Add other exemption type handling as needed
            end;
        end;
    end;
    procedure ValidateCustomerShipToTaxExemptStatus(CustomerNo: Code[20]; ShipToCode: Code[10]): Text var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        TaxExemptCert: Record "Tax Exempt Certificate";
        ValidationMsg: Text;
        ShipToInfo: Text;
    begin
        if CustomerNo = '' then exit('No customer specified.');
        if not TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(CustomerNo, ShipToCode, TaxExemptCert)then begin
            if ShipToCode <> '' then exit('Customer does not have a valid tax exempt certificate for this ship-to address.')
            else
                exit('Customer does not have a valid tax exempt certificate.');
        end;
        if TaxExemptCert."Ship-to Code" <> '' then ShipToInfo:=StrSubstNo(' (Ship-to: %1)', TaxExemptCert."Ship-to Code")
        else
            ShipToInfo:='';
        ValidationMsg:=StrSubstNo('Valid certificate: %1%2', TaxExemptCert."Certificate No.", ShipToInfo);
        if TaxExemptCert.ShowExpirationWarning()then ValidationMsg+=StrSubstNo(' (Expires: %1)', TaxExemptCert."Expiration Date");
        exit(ValidationMsg);
    end;
    // Legacy method for backward compatibility
    procedure ValidateCustomerTaxExemptStatus(CustomerNo: Code[20]): Text begin
        exit(ValidateCustomerShipToTaxExemptStatus(CustomerNo, ''));
    end;
    procedure GetTaxExemptionDetails(CustomerNo: Code[20]; ShipToCode: Code[10]; var CertificateNo: Code[50]; var ExpirationDate: Date; var IsValid: Boolean)
    var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        Clear(CertificateNo);
        Clear(ExpirationDate);
        IsValid:=false;
        if TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(CustomerNo, ShipToCode, TaxExemptCert)then begin
            CertificateNo:=TaxExemptCert."Certificate No.";
            ExpirationDate:=TaxExemptCert."Expiration Date";
            IsValid:=TaxExemptCert.IsValidForTax();
        end;
    end;
    procedure CheckTaxExemptionForSalesDocument(var SalesHeader: Record "Sales Header"): Text var
        TaxExemptCertMgt: Codeunit "Tax Exempt Cert. Management";
        TaxExemptCert: Record "Tax Exempt Certificate";
        StatusMessage: Text;
    begin
        StatusMessage:='';
        if SalesHeader."Sell-to Customer No." = '' then exit('No customer specified.');
        if TaxExemptCertMgt.GetValidCertificateForCustomerShipTo(SalesHeader."Sell-to Customer No.", SalesHeader."Ship-to Code", TaxExemptCert)then begin
            StatusMessage:=StrSubstNo('Tax exempt certificate: %1', TaxExemptCert."Certificate No.");
            if TaxExemptCert."Ship-to Code" <> '' then StatusMessage+=StrSubstNo(' (Ship-to: %1)', TaxExemptCert."Ship-to Code");
            if TaxExemptCert.ShowExpirationWarning()then StatusMessage+=StrSubstNo(' - WARNING: Expires %1', TaxExemptCert."Expiration Date");
        end
        else
        begin
            if SalesHeader."Ship-to Code" <> '' then StatusMessage:='No valid tax exempt certificate for this ship-to address'
            else
                StatusMessage:='No valid tax exempt certificate';
        end;
        exit(StatusMessage);
    end;
}
