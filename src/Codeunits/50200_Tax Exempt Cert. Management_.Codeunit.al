codeunit 50200 "Tax Exempt Cert. Management"
{
    procedure CheckExpiringCertificates()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ExpiringCertificates: Page "Tax Exempt Certificate List";
        WarningDays: Integer;
        ExpiringCount: Integer;
        ExpiredCount: Integer;
    begin
        WarningDays:=30; // Check for certificates expiring within 30 days
        // Update expiration status for all certificates
        UpdateAllExpirationStatuses();
        // Count expired certificates
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Is Expired", true);
        TaxExemptCert.SetFilter("Status", '<>%1', TaxExemptCert."Status"::Expired);
        ExpiredCount:=TaxExemptCert.Count;
        // Count certificates expiring soon
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Is Expired", false);
        TaxExemptCert.SetFilter("Expiration Date", '%1..%2', Today, CalcDate(StrSubstNo('+%1D', WarningDays), Today));
        ExpiringCount:=TaxExemptCert.Count;
        if(ExpiredCount > 0) or (ExpiringCount > 0)then begin
            // Show results
            TaxExemptCert.Reset();
            TaxExemptCert.SetFilter("Expiration Date", '<=%1', CalcDate(StrSubstNo('+%1D', WarningDays), Today));
            TaxExemptCert.SetFilter("Status", '<>%1', TaxExemptCert."Status"::Expired);
            if TaxExemptCert.FindSet()then begin
                ExpiringCertificates.SetTableView(TaxExemptCert);
                ExpiringCertificates.Caption:=StrSubstNo('Certificates Requiring Attention - %1 Expired, %2 Expiring Soon', ExpiredCount, ExpiringCount);
                ExpiringCertificates.RunModal();
            end;
        end
        else
            Message('No certificates are expired or expiring within %1 days.', WarningDays);
    end;
    procedure UpdateAllExpirationStatuses()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        TaxExemptCert.Reset();
        TaxExemptCert.SetFilter("Expiration Date", '<>%1', 0D);
        if TaxExemptCert.FindSet()then repeat TaxExemptCert.UpdateExpirationStatus();
                if TaxExemptCert."Is Expired" and (TaxExemptCert."Status" <> TaxExemptCert."Status"::Expired)then begin
                    TaxExemptCert."Status":=TaxExemptCert."Status"::Expired;
                    TaxExemptCert.Modify();
                end
                else
                    TaxExemptCert.Modify();
            until TaxExemptCert.Next() = 0;
    end;
    procedure GetValidCertificatesForCustomerShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]): Integer var
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        TaxExemptCert.SetRange("Customer No.", CustomerNo);
        TaxExemptCert.SetRange("Ship-to Code", ShipToCode);
        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
        TaxExemptCert.SetRange("Is Expired", false);
        exit(TaxExemptCert.Count);
    end;
    procedure HasValidTaxExemptionForShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]): Boolean begin
        // First check for specific ship-to address
        if GetValidCertificatesForCustomerShipTo(CustomerNo, ShipToCode) > 0 then exit(true);
        // If no specific ship-to certificate, check for customer default (blank ship-to code)
        if ShipToCode <> '' then exit(GetValidCertificatesForCustomerShipTo(CustomerNo, '') > 0);
        exit(false);
    end;
    procedure GetValidCertificateForCustomerShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]; var TaxExemptCert: Record "Tax Exempt Certificate"): Boolean begin
        // First try to find certificate for specific ship-to address
        TaxExemptCert.SetRange("Customer No.", CustomerNo);
        TaxExemptCert.SetRange("Ship-to Code", ShipToCode);
        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
        TaxExemptCert.SetRange("Is Expired", false);
        TaxExemptCert.SetCurrentKey("Expiration Date");
        TaxExemptCert.Ascending(false); // Get the certificate with the latest expiration date
        if TaxExemptCert.FindFirst()then exit(true);
        // If no specific ship-to certificate found and we're looking for a specific ship-to,
        // try to find a customer default certificate (blank ship-to code)
        if ShipToCode <> '' then begin
            TaxExemptCert.SetRange("Ship-to Code", '');
            if TaxExemptCert.FindFirst()then exit(true);
        end;
        exit(false);
    end;
    // Legacy methods for backward compatibility
    procedure GetValidCertificatesForCustomer(CustomerNo: Code[20]): Integer begin
        exit(GetValidCertificatesForCustomerShipTo(CustomerNo, ''));
    end;
    procedure HasValidTaxExemption(CustomerNo: Code[20]): Boolean begin
        exit(HasValidTaxExemptionForShipTo(CustomerNo, ''));
    end;
    procedure GetValidCertificateForCustomer(CustomerNo: Code[20]; var TaxExemptCert: Record "Tax Exempt Certificate"): Boolean begin
        exit(GetValidCertificateForCustomerShipTo(CustomerNo, '', TaxExemptCert));
    end;
    procedure ValidateTaxExemptionForSale(CustomerNo: Code[20]; ShipToCode: Code[10]; var IsExempt: Boolean; var ExemptionReason: Text[100])
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        IsExempt:=false;
        ExemptionReason:='';
        if GetValidCertificateForCustomerShipTo(CustomerNo, ShipToCode, TaxExemptCert)then begin
            IsExempt:=true;
            if TaxExemptCert."Ship-to Code" <> '' then ExemptionReason:=StrSubstNo('Tax Exempt - Certificate: %1 (Ship-to: %2)', TaxExemptCert."Certificate No.", TaxExemptCert."Ship-to Code")
            else
                ExemptionReason:=StrSubstNo('Tax Exempt - Certificate: %1', TaxExemptCert."Certificate No.");
        end;
    end;
    procedure CreateCertificateFromCustomerShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]): Integer var
        Customer: Record Customer;
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        if not Customer.Get(CustomerNo)then Error('Customer %1 does not exist.', CustomerNo);
        TaxExemptCert.Init();
        TaxExemptCert."Customer No.":=CustomerNo;
        TaxExemptCert."Ship-to Code":=ShipToCode;
        TaxExemptCert.Validate("Customer No.");
        if ShipToCode <> '' then TaxExemptCert.Validate("Ship-to Code");
        TaxExemptCert."Status":=TaxExemptCert."Status"::Pending;
        TaxExemptCert.Insert(true);
        exit(TaxExemptCert."Entry No.");
    end;
    procedure CreateCertificateFromCustomer(CustomerNo: Code[20]): Integer begin
        exit(CreateCertificateFromCustomerShipTo(CustomerNo, ''));
    end;
    procedure SendExpirationNotifications()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        Customer: Record Customer;
        EmailMessage: Codeunit "Email Message";
        Email: Codeunit Email;
        Subject: Text;
        Body: Text;
        Recipients: List of[Text];
        ShipToInfo: Text;
    begin
        // Find certificates expiring within 30 days
        TaxExemptCert.SetRange("Is Expired", false);
        TaxExemptCert.SetFilter("Expiration Date", '%1..%2', Today, CalcDate('+30D', Today));
        TaxExemptCert.SetRange("Status", TaxExemptCert."Status"::Verified);
        if TaxExemptCert.FindSet()then repeat if Customer.Get(TaxExemptCert."Customer No.") and (Customer."E-Mail" <> '')then begin
                    Clear(Recipients);
                    Recipients.Add(Customer."E-Mail");
                    if TaxExemptCert."Ship-to Code" <> '' then ShipToInfo:=StrSubstNo(' for ship-to address %1 (%2)', TaxExemptCert."Ship-to Code", TaxExemptCert."Ship-to Name")
                    else
                        ShipToInfo:='';
                    Subject:=StrSubstNo('Tax Exempt Certificate Expiring Soon - Certificate %1', TaxExemptCert."Certificate No.");
                    Body:=StrSubstNo('Dear %1,\n\nYour tax exempt certificate %2%3 is expiring on %4.\n\nPlease provide an updated certificate to continue receiving tax exempt status.\n\nThank you.', Customer.Name, TaxExemptCert."Certificate No.", ShipToInfo, TaxExemptCert."Expiration Date");
                    EmailMessage.Create(Recipients, Subject, Body, false);
                    if Email.Send(EmailMessage)then Message('Expiration notification sent to %1 for certificate %2', Customer."E-Mail", TaxExemptCert."Certificate No.")
                    else
                        Message('Failed to send notification to %1 for certificate %2', Customer."E-Mail", TaxExemptCert."Certificate No.");
                end;
            until TaxExemptCert.Next() = 0;
    end;
    procedure BulkUploadCertificates()
    var
        TempCSVBuffer: Record "CSV Buffer" temporary;
        TaxExemptCert: Record "Tax Exempt Certificate";
        FileManagement: Codeunit "File Management";
        InStream: InStream;
        FileName: Text;
        LineNo: Integer;
        ProcessedCount: Integer;
        ErrorCount: Integer;
        ErrorText: Text;
    begin
        if not UploadIntoStream('Upload CSV File', '', 'CSV Files (*.csv)|*.csv', FileName, InStream)then exit;
        TempCSVBuffer.LoadDataFromStream(InStream, ',');
        // Expected CSV format: Customer No., Ship-to Code, Certificate No., Certificate Type, Issue Date, Expiration Date, Issuing Authority, Status
        if TempCSVBuffer.FindSet()then repeat LineNo+=1;
                if LineNo > 1 then begin // Skip header
                    Clear(TaxExemptCert);
                    ErrorText:='';
                    if TryCreateCertificateFromCSV(TempCSVBuffer, TaxExemptCert, ErrorText)then ProcessedCount+=1
                    else
                    begin
                        ErrorCount+=1;
                        Message('Error on line %1: %2', LineNo, ErrorText);
                    end;
                end;
            until TempCSVBuffer.Next() = 0;
        Message('Bulk upload completed. %1 certificates processed successfully, %2 errors.', ProcessedCount, ErrorCount);
    end;
    [TryFunction]
    local procedure TryCreateCertificateFromCSV(var TempCSVBuffer: Record "CSV Buffer" temporary; var TaxExemptCert: Record "Tax Exempt Certificate"; var ErrorText: Text)
    var
        Customer: Record Customer;
        ShipToAddress: Record "Ship-to Address";
        CustomerNo: Code[20];
        ShipToCode: Code[10];
        CertificateNo: Code[50];
        IssueDate: Date;
        ExpirationDate: Date;
    begin
        // Parse CSV data (assuming specific column order)
        TempCSVBuffer.SetRange("Line No.", TempCSVBuffer."Line No.");
        TempCSVBuffer.SetRange("Field No.", 1);
        if TempCSVBuffer.FindFirst()then CustomerNo:=CopyStr(TempCSVBuffer.Value, 1, 20);
        TempCSVBuffer.SetRange("Field No.", 2);
        if TempCSVBuffer.FindFirst()then ShipToCode:=CopyStr(TempCSVBuffer.Value, 1, 10);
        TempCSVBuffer.SetRange("Field No.", 3);
        if TempCSVBuffer.FindFirst()then CertificateNo:=CopyStr(TempCSVBuffer.Value, 1, 50);
        if not Customer.Get(CustomerNo)then begin
            ErrorText:=StrSubstNo('Customer %1 does not exist', CustomerNo);
            Error(ErrorText);
        end;
        if(ShipToCode <> '') and not ShipToAddress.Get(CustomerNo, ShipToCode)then begin
            ErrorText:=StrSubstNo('Ship-to address %1 does not exist for customer %2', ShipToCode, CustomerNo);
            Error(ErrorText);
        end;
        if CertificateNo = '' then begin
            ErrorText:='Certificate number is required';
            Error(ErrorText);
        end;
        TaxExemptCert.Init();
        TaxExemptCert."Customer No.":=CustomerNo;
        TaxExemptCert."Ship-to Code":=ShipToCode;
        TaxExemptCert."Certificate No.":=CertificateNo;
        TaxExemptCert.Validate("Customer No.");
        if ShipToCode <> '' then TaxExemptCert.Validate("Ship-to Code");
        // Parse additional fields...
        TempCSVBuffer.SetRange("Field No.", 5);
        if TempCSVBuffer.FindFirst() and (TempCSVBuffer.Value <> '')then if Evaluate(IssueDate, TempCSVBuffer.Value)then TaxExemptCert."Issue Date":=IssueDate;
        TempCSVBuffer.SetRange("Field No.", 6);
        if TempCSVBuffer.FindFirst() and (TempCSVBuffer.Value <> '')then if Evaluate(ExpirationDate, TempCSVBuffer.Value)then TaxExemptCert."Expiration Date":=ExpirationDate;
        TaxExemptCert."Status":=TaxExemptCert."Status"::Pending;
        TaxExemptCert.Insert(true);
    end;
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnCustomerDelete(var Rec: Record Customer)
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        TaxExemptCert.SetRange("Customer No.", Rec."No.");
        if not TaxExemptCert.IsEmpty then TaxExemptCert.DeleteAll(true);
    end;
    [EventSubscriber(ObjectType::Table, Database::"Ship-to Address", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnShipToAddressDelete(var Rec: Record "Ship-to Address")
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        TaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
        TaxExemptCert.SetRange("Ship-to Code", Rec.Code);
        if not TaxExemptCert.IsEmpty then begin
            if Confirm('Delete tax exempt certificates for ship-to address %1?', false, Rec.Code)then TaxExemptCert.DeleteAll(true);
        end;
    end;
}
