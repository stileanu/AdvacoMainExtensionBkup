xmlport 50202 "Unified Tax Exempt CSV Import"
{
    Caption = 'Unified Tax Exempt Certificate CSV Import';
    Direction = Import;
    Format = VariableText;
    FieldSeparator = ',';
    FieldDelimiter = '"';
    UseRequestPage = true;

    schema
    {
    textelement(Root)
    {
    tableelement(Buffer;
    "Unified Tax Exempt Cert Buffer")
    {
    XmlName = 'UnifiedTaxExemptCertificate';
    UseTemporary = true;

    fieldelement(CustomerNo;
    Buffer."Customer No.")
    {
    trigger OnAfterAssignField()
    begin
        ValidateCustomerNo(Buffer."Customer No.");
    end;
    }
    fieldelement(ShipToCode;
    Buffer."Ship-to Code")
    {
    trigger OnAfterAssignField()
    begin
        if Buffer."Ship-to Code" <> '' then ValidateShipToCode(Buffer."Customer No.", Buffer."Ship-to Code");
    end;
    }
    fieldelement(CertificateNo;
    Buffer."Certificate No.")
    {
    }
    textelement(CertificateType)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertCertificateType(CertificateType, TempCertType);
        Buffer."Certificate Type":=Format(TempCertType);
    end;
    }
    textelement(ExemptionType)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertExemptionType(ExemptionType, TempExemptType);
        Buffer."Exemption Type":=Format(TempExemptType);
    end;
    }
    textelement(IssueDate)
    {
    trigger OnAfterAssignVariable()
    begin
        Buffer."Issue Date":=ConvertTextToDate(IssueDate);
    end;
    }
    textelement(ExpirationDate)
    {
    trigger OnAfterAssignVariable()
    begin
        Buffer."Expiration Date":=ConvertTextToDate(ExpirationDate);
        ValidateDates(Buffer."Issue Date", Buffer."Expiration Date");
    end;
    }
    fieldelement(AuthorityState;
    Buffer."Authority State")
    {
    }
    textelement(Status)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertStatus(Status, TempStatus);
        Buffer.Status:=Format(TempStatus);
    end;
    }
    fieldelement(Notes;
    Buffer.Notes)
    {
    }
    trigger OnAfterInitRecord()
    begin
        if SkipFirstLine and not FirstLineSkipped then begin
            FirstLineSkipped:=true;
            currXMLport.Skip();
        end;
    end;
    trigger OnBeforeInsertRecord()
    begin
        RecordCount+=1;
        // Validate required fields
        if Buffer."Customer No." = '' then Error('Customer No. is required on line %1', RecordCount);
        if Buffer."Certificate No." = '' then Error('Certificate No. is required on line %1', RecordCount);
        // Check for duplicate certificate number
        CheckDuplicateCertificate(Buffer."Certificate No.", RecordCount);
        // Set defaults
        if Buffer.Status = '' then Buffer.Status:=Format("Tax Exempt Cert. Status"::Pending);
        // Calculate Is Expired
        Buffer."Is Expired":=Buffer."Expiration Date" < Today;
        // Determine certificate source type
        if Buffer."Ship-to Code" = '' then Buffer."Source Type":='Customer-Level'
        else
            Buffer."Source Type":='Ship-to Specific';
        // Insert the record manually
        InsertCertificateRecord();
        SuccessCount+=1;
        // SKIP the XMLport insert entirely to prevent Entry No.='0' conflicts
        currXMLport.Skip();
    end;
    trigger OnAfterInsertRecord()
    begin
        // This should never execute because we skip the XMLport insert
        Message('WARNING: XMLport insert was not skipped - this should not happen');
    end;
    }
    }
    }
    requestpage
    {
        SaveValues = true;

        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Import Options';

                    field(SkipFirstLine; SkipFirstLine)
                    {
                        ApplicationArea = All;
                        Caption = 'Skip First Line (Header)';
                        ToolTip = 'Select this option if your CSV file contains column headers in the first line.';
                    }
                    field(ValidateOnly; ValidateOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Validate Only';
                        ToolTip = 'Select this option to validate the data without importing it.';
                    }
                    field(UpdateExisting; UpdateExisting)
                    {
                        ApplicationArea = All;
                        Caption = 'Update Existing Certificates';
                        ToolTip = 'Select this option to update existing certificates with the same certificate number.';
                    }
                }
                group(Information)
                {
                    Caption = 'CSV Format Information';

                    field(FormatInfo;'Expected CSV columns: Customer No., Ship-to Code, Certificate No., Certificate Type, Exemption Type, Issue Date, Expiration Date, Authority State, Status, Notes')
                    {
                        ApplicationArea = All;
                        Caption = 'Format';
                        Editable = false;
                        MultiLine = true;
                        ShowCaption = false;
                    }
                    field(ShipToInfo;'Leave Ship-to Code blank for customer-level certificates that apply to all addresses.')
                    {
                        ApplicationArea = All;
                        Caption = 'Ship-to Code';
                        Editable = false;
                        MultiLine = true;
                        ShowCaption = false;
                    }
                }
            }
        }
    }
    var Customer: Record Customer;
    ShipToAddress: Record "Ship-to Address";
    TempCertType: Enum "Tax Exempt Certificate Type";
    TempExemptType: Enum "Tax Exemption Type";
    TempStatus: Enum "Tax Exempt Cert. Status";
    TempShipToCertType: Enum "Ship-to Tax Exempt Cert. Type";
    TempShipToExemptType: Enum "Ship-to Tax Exemption Type";
    TempShipToStatus: Enum "Ship-to Tax Exempt Status";
    RecordCount: Integer;
    SuccessCount: Integer;
    CustomerLevelCount: Integer;
    ShipToSpecificCount: Integer;
    SkipFirstLine: Boolean;
    ValidateOnly: Boolean;
    UpdateExisting: Boolean;
    FirstLineSkipped: Boolean;
    trigger OnPreXmlPort()
    begin
        RecordCount:=0;
        SuccessCount:=0;
        CustomerLevelCount:=0;
        ShipToSpecificCount:=0;
        FirstLineSkipped:=not SkipFirstLine;
        if ValidateOnly then Message('Validation mode: No records will be imported.');
    end;
    trigger OnPostXmlPort()
    var
        ResultMsg: Text;
    begin
        if ValidateOnly then ResultMsg:='Validation completed. %1 records validated successfully.'
        else
            ResultMsg:='Import completed. %1 records imported successfully.';
        ResultMsg:=ResultMsg + '\Customer-level certificates: %2\Ship-to specific certificates: %3';
        Message(ResultMsg, SuccessCount, CustomerLevelCount, ShipToSpecificCount);
    end;
    local procedure ValidateCustomerNo(CustomerNo: Code[20])
    begin
        if CustomerNo = '' then Error('Customer No. cannot be empty');
        Customer.Reset();
        if not Customer.Get(CustomerNo)then Error('Customer %1 does not exist', CustomerNo);
    end;
    local procedure ValidateShipToCode(CustomerNo: Code[20]; ShipToCode: Code[10])
    begin
        if ShipToCode = '' then exit;
        ShipToAddress.Reset();
        ShipToAddress.SetRange("Customer No.", CustomerNo);
        ShipToAddress.SetRange(Code, ShipToCode);
        if not ShipToAddress.FindFirst()then Error('Ship-to Address %1 does not exist for Customer %2', ShipToCode, CustomerNo);
    end;
    local procedure ConvertCertificateType(TypeText: Text[50]; var CertType: Enum "Tax Exempt Certificate Type")
    begin
        case UpperCase(TypeText)of 'RESALE': CertType:=CertType::Resale;
        'MANUFACTURING': CertType:=CertType::Manufacturing;
        'GOVERNMENT': CertType:=CertType::Government;
        'NON-PROFIT', 'NONPROFIT': CertType:=CertType::"Non-Profit";
        'OTHER': CertType:=CertType::Other;
        else
            Error('Invalid Certificate Type: %1. Valid values are: Resale, Manufacturing, Government, Non-Profit, Other', TypeText);
        end;
    end;
    local procedure ConvertExemptionType(TypeText: Text[50]; var ExemptType: Enum "Tax Exemption Type")
    begin
        case UpperCase(TypeText)of 'FULL EXEMPTION', 'ALL TAXES': ExemptType:=ExemptType::"Full Exemption";
        'PARTIAL EXEMPTION', 'PARTIAL', 'OTHER': ExemptType:=ExemptType::"Partial Exemption";
        'SALES TAX ONLY', 'SALES TAX': ExemptType:=ExemptType::"Sales Tax Only";
        'USE TAX ONLY', 'USE TAX': ExemptType:=ExemptType::"Use Tax Only";
        'STATE TAX ONLY', 'STATE TAX': ExemptType:=ExemptType::"State Tax Only";
        'LOCAL TAX ONLY', 'LOCAL TAX': ExemptType:=ExemptType::"Local Tax Only";
        else
            Error('Invalid Exemption Type: %1. Valid values are: Full Exemption, Partial Exemption, Sales Tax Only, Use Tax Only, State Tax Only, Local Tax Only', TypeText);
        end;
    end;
    local procedure ConvertStatus(StatusText: Text[20]; var Status: Enum "Tax Exempt Cert. Status")
    begin
        // Handle empty status - default to Pending (changed from Verified to match other XMLports)
        if(StatusText = '') or (UpperCase(StatusText) = 'NONE')then begin
            Status:=Status::Pending;
            exit;
        end;
        case UpperCase(StatusText)of 'PENDING': Status:=Status::Pending;
        'VERIFIED': Status:=Status::Verified;
        'EXPIRED': Status:=Status::Expired;
        'REJECTED': Status:=Status::Rejected;
        else
            Error('Invalid Status: %1. Valid values are: Pending, Verified, Expired, Rejected', StatusText);
        end;
    end;
    local procedure ValidateDates(IssueDate: Date; ExpirationDate: Date)
    begin
        if(IssueDate <> 0D) and (ExpirationDate <> 0D)then if IssueDate > ExpirationDate then Error('Issue Date cannot be later than Expiration Date');
    end;
    local procedure CheckDuplicateCertificate(CertificateNo: Code[30]; LineNo: Integer)
    var
        ExistingCert: Record "Tax Exempt Certificate";
        ShipToCert: Record "Ship-to Tax Exempt Certificate";
    begin
        if UpdateExisting then exit; // Allow duplicates when updating
        if Buffer."Ship-to Code" = '' then begin
            // Customer-level certificate - check for same customer
            ExistingCert.Reset();
            ExistingCert.SetRange("Customer No.", Buffer."Customer No.");
            ExistingCert.SetRange("Certificate No.", CertificateNo);
            if not ExistingCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2 in the main certificates table (line %3)', CertificateNo, Buffer."Customer No.", LineNo);
            // Check in ship-to table for same customer
            ShipToCert.Reset();
            ShipToCert.SetRange("Customer No.", Buffer."Customer No.");
            ShipToCert.SetRange("Certificate No.", CertificateNo);
            if not ShipToCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2 in the ship-to certificates table (line %3)', CertificateNo, Buffer."Customer No.", LineNo);
        end
        else
        begin
            // Ship-to specific certificate - check for same customer and ship-to
            ExistingCert.Reset();
            ExistingCert.SetRange("Customer No.", Buffer."Customer No.");
            ExistingCert.SetRange("Certificate No.", CertificateNo);
            if not ExistingCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2 in the main certificates table (line %3)', CertificateNo, Buffer."Customer No.", LineNo);
            ShipToCert.Reset();
            ShipToCert.SetRange("Customer No.", Buffer."Customer No.");
            ShipToCert.SetRange("Ship-to Code", Buffer."Ship-to Code");
            ShipToCert.SetRange("Certificate No.", CertificateNo);
            if not ShipToCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2, Ship-to %3 in the ship-to certificates table (line %4)', CertificateNo, Buffer."Customer No.", Buffer."Ship-to Code", LineNo);
        end;
    end;
    local procedure InsertCertificateRecord()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        if ValidateOnly then exit;
        if Buffer."Ship-to Code" = '' then begin
            // Customer-level certificate
            if UpdateExisting then begin
                TaxExemptCert.Reset();
                TaxExemptCert.SetRange("Certificate No.", Buffer."Certificate No.");
                if TaxExemptCert.FindFirst()then begin
                    UpdateCustomerLevelCertificate(TaxExemptCert);
                    exit;
                end;
            end;
            TaxExemptCert.Init();
            // Explicitly clear the Entry No. to ensure AutoIncrement works
            TaxExemptCert."Entry No.":=0;
            TaxExemptCert."Customer No.":=Buffer."Customer No.";
            TaxExemptCert."Ship-to Code":='';
            TaxExemptCert."Certificate No.":=Buffer."Certificate No.";
            Evaluate(TempCertType, Buffer."Certificate Type");
            TaxExemptCert."Certificate Type":=TempCertType;
            Evaluate(TempExemptType, Buffer."Exemption Type");
            TaxExemptCert."Exemption Type":=TempExemptType;
            TaxExemptCert."Issue Date":=Buffer."Issue Date";
            TaxExemptCert."Expiration Date":=Buffer."Expiration Date";
            TaxExemptCert."Authority State":=Buffer."Authority State";
            Evaluate(TempStatus, Buffer.Status);
            TaxExemptCert.Status:=TempStatus;
            TaxExemptCert."Is Expired":=Buffer."Is Expired";
            TaxExemptCert.Notes:=Buffer.Notes;
            // Validate the record before inserting
            TaxExemptCert.Validate("Customer No.");
            TaxExemptCert.Insert(true);
            CustomerLevelCount+=1;
        end
        else
        begin
            // Ship-to specific certificate
            if UpdateExisting then begin
                ShipToTaxExemptCert.Reset();
                ShipToTaxExemptCert.SetRange("Certificate No.", Buffer."Certificate No.");
                if ShipToTaxExemptCert.FindFirst()then begin
                    UpdateShipToLevelCertificate(ShipToTaxExemptCert);
                    exit;
                end;
            end;
            ShipToTaxExemptCert.Init();
            // Explicitly clear the Entry No. to ensure AutoIncrement works
            ShipToTaxExemptCert."Entry No.":=0;
            ShipToTaxExemptCert."Customer No.":=Buffer."Customer No.";
            ShipToTaxExemptCert."Ship-to Code":=Buffer."Ship-to Code";
            ShipToTaxExemptCert."Certificate No.":=Buffer."Certificate No.";
            Evaluate(TempCertType, Buffer."Certificate Type");
            ShipToTaxExemptCert."Certificate Type":=ConvertToShipToCertType(TempCertType);
            Evaluate(TempExemptType, Buffer."Exemption Type");
            ShipToTaxExemptCert."Exemption Type":=ConvertToShipToExemptType(TempExemptType);
            ShipToTaxExemptCert."Issue Date":=Buffer."Issue Date";
            ShipToTaxExemptCert."Expiration Date":=Buffer."Expiration Date";
            ShipToTaxExemptCert."Authority State":=Buffer."Authority State";
            Evaluate(TempStatus, Buffer.Status);
            ShipToTaxExemptCert.Status:=ConvertToShipToStatus(TempStatus);
            ShipToTaxExemptCert."Is Expired":=Buffer."Is Expired";
            ShipToTaxExemptCert.Notes:=Buffer.Notes;
            // Validate the record before inserting
            ShipToTaxExemptCert.Validate("Customer No.");
            ShipToTaxExemptCert.Validate("Ship-to Code");
            ShipToTaxExemptCert.Insert(true);
            ShipToSpecificCount+=1;
        end;
    end;
    local procedure UpdateCustomerLevelCertificate(var TaxExemptCert: Record "Tax Exempt Certificate")
    begin
        Evaluate(TempCertType, Buffer."Certificate Type");
        TaxExemptCert."Certificate Type":=TempCertType;
        Evaluate(TempExemptType, Buffer."Exemption Type");
        TaxExemptCert."Exemption Type":=TempExemptType;
        TaxExemptCert."Issue Date":=Buffer."Issue Date";
        TaxExemptCert."Expiration Date":=Buffer."Expiration Date";
        TaxExemptCert."Authority State":=Buffer."Authority State";
        Evaluate(TempStatus, Buffer.Status);
        TaxExemptCert.Status:=TempStatus;
        TaxExemptCert."Is Expired":=Buffer."Is Expired";
        TaxExemptCert.Notes:=Buffer.Notes;
        TaxExemptCert.Modify(true);
        CustomerLevelCount+=1;
    end;
    local procedure UpdateShipToLevelCertificate(var ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate")
    begin
        Evaluate(TempCertType, Buffer."Certificate Type");
        ShipToTaxExemptCert."Certificate Type":=ConvertToShipToCertType(TempCertType);
        Evaluate(TempExemptType, Buffer."Exemption Type");
        ShipToTaxExemptCert."Exemption Type":=ConvertToShipToExemptType(TempExemptType);
        ShipToTaxExemptCert."Issue Date":=Buffer."Issue Date";
        ShipToTaxExemptCert."Expiration Date":=Buffer."Expiration Date";
        ShipToTaxExemptCert."Authority State":=Buffer."Authority State";
        Evaluate(TempStatus, Buffer.Status);
        ShipToTaxExemptCert.Status:=ConvertToShipToStatus(TempStatus);
        ShipToTaxExemptCert."Is Expired":=Buffer."Is Expired";
        ShipToTaxExemptCert.Notes:=Buffer.Notes;
        ShipToTaxExemptCert.Modify(true);
        ShipToSpecificCount+=1;
    end;
    local procedure ConvertToShipToCertType(CertType: Enum "Tax Exempt Certificate Type"): Enum "Ship-to Tax Exempt Cert. Type" begin
        case CertType of CertType::Resale: exit(TempShipToCertType::Resale);
        CertType::Manufacturing: exit(TempShipToCertType::Manufacturing);
        CertType::Government: exit(TempShipToCertType::Government);
        CertType::"Non-Profit": exit(TempShipToCertType::"Non-Profit");
        CertType::Other: exit(TempShipToCertType::Other);
        end;
    end;
    local procedure ConvertToShipToExemptType(ExemptType: Enum "Tax Exemption Type"): Enum "Ship-to Tax Exemption Type" begin
        case ExemptType of ExemptType::"Sales Tax Only": exit(TempShipToExemptType::"Sales Tax Only");
        ExemptType::"Use Tax Only": exit(TempShipToExemptType::"Use Tax Only");
        ExemptType::"Full Exemption": exit(TempShipToExemptType::"Full Exemption");
        ExemptType::"Partial Exemption": exit(TempShipToExemptType::"Partial Exemption");
        ExemptType::"State Tax Only": exit(TempShipToExemptType::"Partial Exemption");
        ExemptType::"Local Tax Only": exit(TempShipToExemptType::"Partial Exemption");
        end;
    end;
    local procedure ConvertToShipToStatus(Status: Enum "Tax Exempt Cert. Status"): Enum "Ship-to Tax Exempt Status" begin
        case Status of Status::Pending: exit(TempShipToStatus::Pending);
        Status::Verified: exit(TempShipToStatus::Verified);
        Status::Expired: exit(TempShipToStatus::Expired);
        Status::Rejected: exit(TempShipToStatus::Rejected);
        end;
    end;
    local procedure ConvertTextToDate(DateText: Text): Date var
        ResultDate: Date;
    begin
        // Handle empty string or "NONE" values
        if(DateText = '') or (UpperCase(DateText) = 'NONE')then exit(0D);
        // Try to convert the text to date
        if Evaluate(ResultDate, DateText)then exit(ResultDate)
        else
            exit(0D);
    end;
}
