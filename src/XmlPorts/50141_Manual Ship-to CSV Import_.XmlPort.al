xmlport 50141 "Manual Ship-to CSV Import"
{
    Caption = 'Manual Ship-to Tax Exempt CSV Import';
    Direction = Import;
    Format = VariableText;
    FieldSeparator = ',';
    TextEncoding = UTF8;

    schema
    {
    textelement(Root)
    {
    textelement(CustomerNo)
    {
    }
    textelement(ShipToCode)
    {
    }
    textelement(CertificateNumber)
    {
    }
    textelement(CertificateType)
    {
    }
    textelement(ExemptionType)
    {
    }
    textelement(IssueDate)
    {
    }
    textelement(ExpirationDate)
    {
    }
    textelement(AuthorityState)
    {
    }
    textelement(Status)
    {
    }
    textelement(Notes)
    {
    }
    trigger OnAfterAssignVariable()
    begin
        ProcessRecord();
    end;
    }
    }
    var SuccessCount: Integer;
    ErrorCount: Integer;
    SkippedCount: Integer;
    LineNo: Integer;
    SkipFirstLine: Boolean;
    ValidateOnly: Boolean;
    IsFirstLine: Boolean;
    trigger OnPreXmlPort()
    begin
        SuccessCount:=0;
        ErrorCount:=0;
        SkippedCount:=0;
        LineNo:=0;
        IsFirstLine:=true;
    end;
    trigger OnPostXmlPort()
    begin
        Message('Import completed: %1 successful, %2 errors, %3 skipped', SuccessCount, ErrorCount, SkippedCount);
    end;
    local procedure ProcessRecord()
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        TempDate: Date;
        TempStatus: Enum "Ship-to Tax Exempt Status";
        TempCertType: Enum "Ship-to Tax Exempt Cert. Type";
        TempExemptionType: Enum "Ship-to Tax Exemption Type";
    begin
        LineNo+=1;
        // Skip header line if specified
        if IsFirstLine and SkipFirstLine then begin
            IsFirstLine:=false;
            exit;
        end;
        IsFirstLine:=false;
        // Skip empty lines
        if(CustomerNo = '') and (ShipToCode = '') and (CertificateNumber = '')then exit;
        // Clear and initialize new record each time
        Clear(ShipToTaxExemptCert);
        ShipToTaxExemptCert.Init();
        // Basic field assignments
        ShipToTaxExemptCert."Customer No.":=CustomerNo;
        ShipToTaxExemptCert."Ship-to Code":=ShipToCode;
        ShipToTaxExemptCert."Certificate No.":=CertificateNumber;
        ShipToTaxExemptCert."Authority State":=AuthorityState;
        ShipToTaxExemptCert.Notes:=Notes;
        // Handle Certificate Type
        if CertificateType <> '' then begin
            if Evaluate(TempCertType, CertificateType)then ShipToTaxExemptCert."Certificate Type":=TempCertType
            else
            begin
                ErrorCount+=1;
                Message('Invalid Certificate Type "%1" at line %2', CertificateType, LineNo);
                exit;
            end;
        end;
        // Handle Exemption Type
        if ExemptionType <> '' then begin
            if Evaluate(TempExemptionType, ExemptionType)then ShipToTaxExemptCert."Exemption Type":=TempExemptionType
            else
            begin
                ErrorCount+=1;
                Message('Invalid Exemption Type "%1" at line %2', ExemptionType, LineNo);
                exit;
            end;
        end;
        // Handle Issue Date
        if IssueDate <> '' then begin
            if IssueDate = 'NONE' then ShipToTaxExemptCert."Issue Date":=0D
            else if Evaluate(TempDate, IssueDate)then ShipToTaxExemptCert."Issue Date":=TempDate
                else
                begin
                    ErrorCount+=1;
                    Message('Invalid Issue Date "%1" at line %2', IssueDate, LineNo);
                    exit;
                end;
        end;
        // Handle Expiration Date
        if ExpirationDate <> '' then begin
            if ExpirationDate = 'NONE' then ShipToTaxExemptCert."Expiration Date":=0D
            else if Evaluate(TempDate, ExpirationDate)then ShipToTaxExemptCert."Expiration Date":=TempDate
                else
                begin
                    ErrorCount+=1;
                    Message('Invalid Expiration Date "%1" at line %2', ExpirationDate, LineNo);
                    exit;
                end;
        end;
        // Handle Status
        if Status = '' then ShipToTaxExemptCert.Status:=ShipToTaxExemptCert.Status::Pending
        else
        begin
            if Evaluate(TempStatus, Status)then ShipToTaxExemptCert.Status:=TempStatus
            else
            begin
                ErrorCount+=1;
                Message('Invalid Status "%1" at line %2', Status, LineNo);
                exit;
            end;
        end;
        // Check for duplicates
        if not CheckForDuplicate(ShipToTaxExemptCert)then begin
            if ValidateOnly then begin
                SuccessCount+=1;
            end
            else
            begin
                // Entry No. is AutoIncrement - leave it as 0
                ShipToTaxExemptCert."Entry No.":=0;
                // Insert the record
                if ShipToTaxExemptCert.Insert(true)then SuccessCount+=1
                else
                begin
                    ErrorCount+=1;
                    Message('Failed to insert record at line %1: %2', LineNo, GetLastErrorText());
                end;
            end;
        end
        else
        begin
            SkippedCount+=1;
        end;
    end;
    local procedure CheckForDuplicate(var TempRecord: Record "Ship-to Tax Exempt Certificate"): Boolean var
        ExistingRecord: Record "Ship-to Tax Exempt Certificate";
    begin
        ExistingRecord.SetRange("Customer No.", TempRecord."Customer No.");
        ExistingRecord.SetRange("Ship-to Code", TempRecord."Ship-to Code");
        ExistingRecord.SetRange("Certificate No.", TempRecord."Certificate No.");
        if not ExistingRecord.IsEmpty then exit(true);
        exit(false);
    end;
    procedure SetSkipFirstLine(Skip: Boolean)
    begin
        SkipFirstLine:=Skip;
    end;
    procedure SetValidateOnly(Validate: Boolean)
    begin
        ValidateOnly:=Validate;
    end;
}
