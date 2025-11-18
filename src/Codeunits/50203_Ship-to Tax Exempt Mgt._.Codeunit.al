codeunit 50203 "Ship-to Tax Exempt Mgt."
{
    procedure CheckExpiringCertificates()
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        ExpiringCertificates: Page "Ship-to Tax Exempt Cert. List";
        WarningDays: Integer;
        ExpiringCount: Integer;
        ExpiredCount: Integer;
    begin
        WarningDays:=30; // Check for certificates expiring within 30 days
        // Update expiration status for all certificates
        UpdateAllExpirationStatuses();
        // Count expired certificates
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetRange("Is Expired", true);
        ShipToTaxExemptCert.SetFilter("Status", '<>%1', ShipToTaxExemptCert."Status"::Expired);
        ExpiredCount:=ShipToTaxExemptCert.Count;
        // Count certificates expiring soon
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetRange("Is Expired", false);
        ShipToTaxExemptCert.SetFilter("Expiration Date", '%1..%2', Today, CalcDate(StrSubstNo('+%1D', WarningDays), Today));
        ExpiringCount:=ShipToTaxExemptCert.Count;
        if(ExpiredCount > 0) or (ExpiringCount > 0)then begin
            // Show results
            ShipToTaxExemptCert.Reset();
            ShipToTaxExemptCert.SetFilter("Expiration Date", '<=%1', CalcDate(StrSubstNo('+%1D', WarningDays), Today));
            ShipToTaxExemptCert.SetFilter("Status", '<>%1', ShipToTaxExemptCert."Status"::Expired);
            if ShipToTaxExemptCert.FindSet()then begin
                ExpiringCertificates.SetTableView(ShipToTaxExemptCert);
                ExpiringCertificates.Caption:=StrSubstNo('Ship-to Certificates Requiring Attention - %1 Expired, %2 Expiring Soon', ExpiredCount, ExpiringCount);
                ExpiringCertificates.RunModal();
            end;
        end
        else
            Message('No ship-to certificates are expired or expiring within %1 days.', WarningDays);
    end;
    procedure UpdateAllExpirationStatuses()
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetFilter("Expiration Date", '<>%1', 0D);
        if ShipToTaxExemptCert.FindSet()then repeat ShipToTaxExemptCert.UpdateExpirationStatus();
                if ShipToTaxExemptCert."Is Expired" and (ShipToTaxExemptCert."Status" <> ShipToTaxExemptCert."Status"::Expired)then begin
                    ShipToTaxExemptCert."Status":=ShipToTaxExemptCert."Status"::Expired;
                    ShipToTaxExemptCert.Modify();
                end
                else
                    ShipToTaxExemptCert.Modify();
            until ShipToTaxExemptCert.Next() = 0;
    end;
    procedure GetValidCertificatesForShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]): Integer var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.SetRange("Customer No.", CustomerNo);
        ShipToTaxExemptCert.SetRange("Ship-to Code", ShipToCode);
        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
        ShipToTaxExemptCert.SetRange("Is Expired", false);
        exit(ShipToTaxExemptCert.Count);
    end;
    procedure HasValidTaxExemption(CustomerNo: Code[20]; ShipToCode: Code[10]): Boolean begin
        exit(GetValidCertificatesForShipTo(CustomerNo, ShipToCode) > 0);
    end;
    procedure GetValidCertificateForShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]; var ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate"): Boolean begin
        ShipToTaxExemptCert.SetRange("Customer No.", CustomerNo);
        ShipToTaxExemptCert.SetRange("Ship-to Code", ShipToCode);
        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
        ShipToTaxExemptCert.SetRange("Is Expired", false);
        ShipToTaxExemptCert.SetCurrentKey("Expiration Date");
        ShipToTaxExemptCert.Ascending(false); // Get the certificate with the latest expiration date
        exit(ShipToTaxExemptCert.FindFirst());
    end;
    procedure ValidateTaxExemptionForSale(CustomerNo: Code[20]; ShipToCode: Code[10]; var IsExempt: Boolean; var ExemptionReason: Text[100])
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        IsExempt:=false;
        ExemptionReason:='';
        if GetValidCertificateForShipTo(CustomerNo, ShipToCode, ShipToTaxExemptCert)then begin
            IsExempt:=true;
            ExemptionReason:=StrSubstNo('Tax Exempt - Ship-to Certificate: %1', ShipToTaxExemptCert."Certificate No.");
        end;
    end;
    procedure CreateCertificateFromShipTo(CustomerNo: Code[20]; ShipToCode: Code[10]): Integer var
        Customer: Record Customer;
        ShipToAddress: Record "Ship-to Address";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        if not Customer.Get(CustomerNo)then Error('Customer %1 does not exist.', CustomerNo);
        if not ShipToAddress.Get(CustomerNo, ShipToCode)then Error('Ship-to address %1 does not exist for customer %2.', ShipToCode, CustomerNo);
        ShipToTaxExemptCert.Init();
        ShipToTaxExemptCert."Customer No.":=CustomerNo;
        ShipToTaxExemptCert."Ship-to Code":=ShipToCode;
        ShipToTaxExemptCert.Validate("Customer No.");
        ShipToTaxExemptCert.Validate("Ship-to Code");
        ShipToTaxExemptCert."Status":=ShipToTaxExemptCert."Status"::Pending;
        ShipToTaxExemptCert.Insert(true);
        exit(ShipToTaxExemptCert."Entry No.");
    end;
    procedure SendExpirationNotifications()
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        Customer: Record Customer;
        ShipToAddress: Record "Ship-to Address";
        EmailMessage: Codeunit "Email Message";
        Email: Codeunit Email;
        Subject: Text;
        Body: Text;
        Recipients: List of[Text];
        ContactEmail: Text[80];
    begin
        // Find certificates expiring within 30 days
        ShipToTaxExemptCert.SetRange("Is Expired", false);
        ShipToTaxExemptCert.SetFilter("Expiration Date", '%1..%2', Today, CalcDate('+30D', Today));
        ShipToTaxExemptCert.SetRange("Status", ShipToTaxExemptCert."Status"::Verified);
        if ShipToTaxExemptCert.FindSet()then repeat ContactEmail:='';
                // Try to get ship-to email first, then customer email
                if ShipToAddress.Get(ShipToTaxExemptCert."Customer No.", ShipToTaxExemptCert."Ship-to Code")then ContactEmail:=ShipToAddress."E-Mail";
                if(ContactEmail = '') and Customer.Get(ShipToTaxExemptCert."Customer No.")then ContactEmail:=Customer."E-Mail";
                if ContactEmail <> '' then begin
                    Clear(Recipients);
                    Recipients.Add(ContactEmail);
                    Subject:=StrSubstNo('Ship-to Tax Exempt Certificate Expiring Soon - Certificate %1', ShipToTaxExemptCert."Certificate No.");
                    Body:=StrSubstNo('Dear %1,\n\nYour tax exempt certificate %2 for ship-to address %3 (%4) is expiring on %5.\n\nPlease provide an updated certificate to continue receiving tax exempt status for this location.\n\nThank you.', ShipToTaxExemptCert."Ship-to Name", ShipToTaxExemptCert."Certificate No.", ShipToTaxExemptCert."Ship-to Code", ShipToTaxExemptCert."Ship-to Name", ShipToTaxExemptCert."Expiration Date");
                    EmailMessage.Create(Recipients, Subject, Body, false);
                    if Email.Send(EmailMessage)then Message('Expiration notification sent to %1 for ship-to certificate %2', ContactEmail, ShipToTaxExemptCert."Certificate No.")
                    else
                        Message('Failed to send notification to %1 for ship-to certificate %2', ContactEmail, ShipToTaxExemptCert."Certificate No.");
                end;
            until ShipToTaxExemptCert.Next() = 0;
    end;
    procedure BulkUploadCertificates()
    var
        TempCSVBuffer: Record "CSV Buffer" temporary;
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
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
                    Clear(ShipToTaxExemptCert);
                    ErrorText:='';
                    if TryCreateCertificateFromCSV(TempCSVBuffer, ShipToTaxExemptCert, ErrorText)then ProcessedCount+=1
                    else
                    begin
                        ErrorCount+=1;
                        Message('Error on line %1: %2', LineNo, ErrorText);
                    end;
                end;
            until TempCSVBuffer.Next() = 0;
        Message('Bulk upload completed. %1 ship-to certificates processed successfully, %2 errors.', ProcessedCount, ErrorCount);
    end;
    [TryFunction]
    local procedure TryCreateCertificateFromCSV(var TempCSVBuffer: Record "CSV Buffer" temporary; var ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate"; var ErrorText: Text)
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
            exit;
        end;
        if not ShipToAddress.Get(CustomerNo, ShipToCode)then begin
            ErrorText:=StrSubstNo('Ship-to address %1 does not exist for customer %2', ShipToCode, CustomerNo);
            exit;
        end;
        if CertificateNo = '' then begin
            ErrorText:='Certificate number is required';
            exit;
        end;
        ShipToTaxExemptCert.Init();
        ShipToTaxExemptCert."Customer No.":=CustomerNo;
        ShipToTaxExemptCert."Ship-to Code":=ShipToCode;
        ShipToTaxExemptCert."Certificate No.":=CertificateNo;
        ShipToTaxExemptCert.Validate("Customer No.");
        ShipToTaxExemptCert.Validate("Ship-to Code");
        // Parse additional fields...
        TempCSVBuffer.SetRange("Field No.", 5);
        if TempCSVBuffer.FindFirst() and (TempCSVBuffer.Value <> '')then if Evaluate(IssueDate, TempCSVBuffer.Value)then ShipToTaxExemptCert."Issue Date":=IssueDate;
        TempCSVBuffer.SetRange("Field No.", 6);
        if TempCSVBuffer.FindFirst() and (TempCSVBuffer.Value <> '')then if Evaluate(ExpirationDate, TempCSVBuffer.Value)then ShipToTaxExemptCert."Expiration Date":=ExpirationDate;
        ShipToTaxExemptCert."Status":=ShipToTaxExemptCert."Status"::Pending;
        ShipToTaxExemptCert.Insert(true);
    end;
    [EventSubscriber(ObjectType::Table, Database::"Ship-to Address", 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnShipToAddressDelete(var Rec: Record "Ship-to Address")
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.SetRange("Customer No.", Rec."Customer No.");
        ShipToTaxExemptCert.SetRange("Ship-to Code", Rec.Code);
        if not ShipToTaxExemptCert.IsEmpty then ShipToTaxExemptCert.DeleteAll(true);
    end;
    [EventSubscriber(ObjectType::Table, Database::Customer, 'OnAfterDeleteEvent', '', false, false)]
    local procedure OnCustomerDelete(var Rec: Record Customer)
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.SetRange("Customer No.", Rec."No.");
        if not ShipToTaxExemptCert.IsEmpty then ShipToTaxExemptCert.DeleteAll(true);
    end;
}
