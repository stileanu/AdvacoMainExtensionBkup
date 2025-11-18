xmlport 50201 "Ship-to Tax Exempt CSV Import"
{
    Caption = 'Ship-to Tax Exempt Certificate CSV Import';
    Direction = Import;
    Format = VariableText;
    FieldSeparator = ',';
    FieldDelimiter = '"';
    UseRequestPage = true;

    schema
    {
    textelement(Root)
    {
    tableelement("Ship-to Tax Exempt Certificate";
    "Ship-to Tax Exempt Certificate")
    {
    XmlName = 'ShipToTaxExemptCertificate';
    UseTemporary = true;

    fieldelement(CustomerNo;
    "Ship-to Tax Exempt Certificate"."Customer No.")
    {
    trigger OnAfterAssignField()
    begin
        ValidateCustomerNo("Ship-to Tax Exempt Certificate"."Customer No.");
    end;
    }
    fieldelement(ShipToCode;
    "Ship-to Tax Exempt Certificate"."Ship-to Code")
    {
    trigger OnAfterAssignField()
    begin
        ValidateShipToCode("Ship-to Tax Exempt Certificate"."Customer No.", "Ship-to Tax Exempt Certificate"."Ship-to Code");
    end;
    }
    fieldelement(CertificateNo;
    "Ship-to Tax Exempt Certificate"."Certificate No.")
    {
    }
    textelement(CertificateType)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertCertificateType(CertificateType, TempCertType);
        "Ship-to Tax Exempt Certificate"."Certificate Type":=TempCertType;
    end;
    }
    textelement(ExemptionType)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertExemptionType(ExemptionType, TempExemptType);
        "Ship-to Tax Exempt Certificate"."Exemption Type":=TempExemptType;
    end;
    }
    textelement(IssueDate)
    {
    trigger OnAfterAssignVariable()
    begin
        "Ship-to Tax Exempt Certificate"."Issue Date":=ConvertTextToDate(IssueDate);
    end;
    }
    textelement(ExpirationDate)
    {
    trigger OnAfterAssignVariable()
    begin
        "Ship-to Tax Exempt Certificate"."Expiration Date":=ConvertTextToDate(ExpirationDate);
        ValidateDates("Ship-to Tax Exempt Certificate"."Issue Date", "Ship-to Tax Exempt Certificate"."Expiration Date");
    end;
    }
    fieldelement(AuthorityState;
    "Ship-to Tax Exempt Certificate"."Authority State")
    {
    }
    textelement(Status)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertStatus(Status, TempStatus);
        "Ship-to Tax Exempt Certificate".Status:=TempStatus;
    end;
    }
    fieldelement(Notes;
    "Ship-to Tax Exempt Certificate".Notes)
    {
    }
    trigger OnAfterInitRecord()
    begin
        // Skip first line if requested and not yet skipped
        if SkipFirstLine and not FirstLineSkipped then begin
            FirstLineSkipped:=true;
            currXMLport.Skip();
        end;
    end;
    trigger OnBeforeInsertRecord()
    begin
        RecordCount+=1;
        // Validate required fields
        if "Ship-to Tax Exempt Certificate"."Customer No." = '' then Error('Customer No. is required on line %1', RecordCount);
        if "Ship-to Tax Exempt Certificate"."Ship-to Code" = '' then Error('Ship-to Code is required on line %1', RecordCount);
        if "Ship-to Tax Exempt Certificate"."Certificate No." = '' then Error('Certificate No. is required on line %1', RecordCount);
        // Check for duplicate certificate number (scoped to customer/ship-to)
        CheckDuplicateCertificate("Ship-to Tax Exempt Certificate"."Certificate No.", RecordCount);
        // Calculate Is Expired
        "Ship-to Tax Exempt Certificate"."Is Expired":="Ship-to Tax Exempt Certificate"."Expiration Date" < Today;
        // Insert the record manually
        InsertCertificateRecord();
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
                    field(ExemptionTypeValues;'Valid Exemption Types: Full Exemption, Partial Exemption, Sales Tax Only, Use Tax Only, Sales and Use')
                    {
                        ApplicationArea = All;
                        Caption = 'Exemption Types';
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
    TempCertType: Enum "Ship-to Tax Exempt Cert. Type";
    TempExemptType: Enum "Ship-to Tax Exemption Type";
    TempStatus: Enum "Ship-to Tax Exempt Status";
    RecordCount: Integer;
    SuccessCount: Integer;
    SkipFirstLine: Boolean;
    ValidateOnly: Boolean;
    FirstLineSkipped: Boolean;
    trigger OnPreXmlPort()
    begin
        RecordCount:=0;
        SuccessCount:=0;
        FirstLineSkipped:=not SkipFirstLine;
        if ValidateOnly then Message('Validation mode: No records will be imported.');
    end;
    trigger OnPostXmlPort()
    begin
        if ValidateOnly then Message('Validation completed. %1 records validated successfully.', SuccessCount)
        else
            Message('Import completed. %1 records imported successfully.', SuccessCount);
    end;
    local procedure ValidateCustomerNo(CustomerNo: Code[20])
    begin
        if CustomerNo = '' then Error('Customer No. cannot be empty');
        Customer.Reset();
        if not Customer.Get(CustomerNo)then Error('Customer %1 does not exist', CustomerNo);
    end;
    local procedure ValidateShipToCode(CustomerNo: Code[20]; ShipToCode: Code[10])
    begin
        if ShipToCode = '' then Error('Ship-to Code cannot be empty for ship-to specific certificates');
        ShipToAddress.Reset();
        ShipToAddress.SetRange("Customer No.", CustomerNo);
        ShipToAddress.SetRange(Code, ShipToCode);
        if not ShipToAddress.FindFirst()then Error('Ship-to Address %1 does not exist for Customer %2', ShipToCode, CustomerNo);
    end;
    local procedure ConvertCertificateType(TypeText: Text[50]; var CertType: Enum "Ship-to Tax Exempt Cert. Type")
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
    local procedure ConvertExemptionType(TypeText: Text[50]; var ExemptType: Enum "Ship-to Tax Exemption Type")
    begin
        case UpperCase(TypeText)of 'FULL EXEMPTION', 'ALL TAXES': ExemptType:=ExemptType::"Full Exemption";
        'PARTIAL EXEMPTION', 'PARTIAL': ExemptType:=ExemptType::"Partial Exemption";
        'SALES TAX ONLY', 'SALES TAX': ExemptType:=ExemptType::"Sales Tax Only";
        'USE TAX ONLY', 'USE TAX': ExemptType:=ExemptType::"Use Tax Only";
        'SALES AND USE', 'SALES AND USE TAX': ExemptType:=ExemptType::"Sales and Use";
        else
            Error('Invalid Exemption Type: %1. Valid values are: Full Exemption, Partial Exemption, Sales Tax Only, Use Tax Only, Sales and Use', TypeText);
        end;
    end;
    local procedure ConvertStatus(StatusText: Text[20]; var Status: Enum "Ship-to Tax Exempt Status")
    begin
        // Handle empty status or "NONE" - default to Pending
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
        // Check in main table for same customer (certificates can be duplicated across different customers)
        ExistingCert.Reset();
        ExistingCert.SetRange("Customer No.", "Ship-to Tax Exempt Certificate"."Customer No.");
        ExistingCert.SetRange("Certificate No.", CertificateNo);
        if not ExistingCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2 in the main certificates table (line %3)', CertificateNo, "Ship-to Tax Exempt Certificate"."Customer No.", LineNo);
        // Check in ship-to table for same customer and ship-to code
        ShipToCert.Reset();
        ShipToCert.SetRange("Customer No.", "Ship-to Tax Exempt Certificate"."Customer No.");
        ShipToCert.SetRange("Ship-to Code", "Ship-to Tax Exempt Certificate"."Ship-to Code");
        ShipToCert.SetRange("Certificate No.", CertificateNo);
        if not ShipToCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2, Ship-to %3 in the ship-to certificates table (line %4)', CertificateNo, "Ship-to Tax Exempt Certificate"."Customer No.", "Ship-to Tax Exempt Certificate"."Ship-to Code", LineNo);
    end;
    local procedure InsertCertificateRecord()
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        if ValidateOnly then begin
            SuccessCount+=1;
            exit;
        end;
        // Create a completely new record without any XMLport connection
        ShipToTaxExemptCert.Init();
        // Explicitly clear the Entry No. to ensure AutoIncrement works
        ShipToTaxExemptCert."Entry No.":=0;
        // Manually assign all fields from the temporary XMLport record
        ShipToTaxExemptCert."Customer No.":="Ship-to Tax Exempt Certificate"."Customer No.";
        ShipToTaxExemptCert."Ship-to Code":="Ship-to Tax Exempt Certificate"."Ship-to Code";
        ShipToTaxExemptCert."Certificate No.":="Ship-to Tax Exempt Certificate"."Certificate No.";
        ShipToTaxExemptCert."Certificate Type":="Ship-to Tax Exempt Certificate"."Certificate Type";
        ShipToTaxExemptCert."Exemption Type":="Ship-to Tax Exempt Certificate"."Exemption Type";
        ShipToTaxExemptCert."Issue Date":="Ship-to Tax Exempt Certificate"."Issue Date";
        ShipToTaxExemptCert."Expiration Date":="Ship-to Tax Exempt Certificate"."Expiration Date";
        ShipToTaxExemptCert."Authority State":="Ship-to Tax Exempt Certificate"."Authority State";
        ShipToTaxExemptCert.Status:="Ship-to Tax Exempt Certificate".Status;
        ShipToTaxExemptCert."Is Expired":="Ship-to Tax Exempt Certificate"."Is Expired";
        ShipToTaxExemptCert.Notes:="Ship-to Tax Exempt Certificate".Notes;
        // Validate the record before inserting
        ShipToTaxExemptCert.Validate("Customer No.");
        ShipToTaxExemptCert.Validate("Ship-to Code");
        // Insert with validation - AutoIncrement should assign the Entry No.
        ShipToTaxExemptCert.Insert(true);
        SuccessCount+=1;
    end;
    local procedure ConvertTextToDate(DateText: Text): Date var
        ResultDate: Date;
    begin
        if(DateText = '') or (UpperCase(DateText) = 'NONE')then exit(0D);
        if Evaluate(ResultDate, DateText)then exit(ResultDate)
        else
            exit(0D);
    end;
}
