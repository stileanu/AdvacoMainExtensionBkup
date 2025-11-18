xmlport 50200 "Tax Exempt Cert CSV Import"
{
    Caption = 'Tax Exempt Certificate CSV Import';
    Direction = Import;
    Format = VariableText;
    FieldSeparator = ',';
    FieldDelimiter = '"';
    UseRequestPage = true;

    schema
    {
    textelement(Root)
    {
    tableelement("Tax Exempt Certificate";
    "Tax Exempt Certificate")
    {
    XmlName = 'TaxExemptCertificate';
    UseTemporary = true;

    fieldelement(CustomerNo;
    "Tax Exempt Certificate"."Customer No.")
    {
    trigger OnAfterAssignField()
    begin
        ValidateCustomerNo("Tax Exempt Certificate"."Customer No.");
    end;
    }
    fieldelement(CertificateNo;
    "Tax Exempt Certificate"."Certificate No.")
    {
    }
    textelement(CertificateType)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertCertificateType(CertificateType, TempCertType);
        "Tax Exempt Certificate"."Certificate Type":=TempCertType;
    end;
    }
    textelement(ExemptionType)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertExemptionType(ExemptionType, TempExemptType);
        "Tax Exempt Certificate"."Exemption Type":=TempExemptType;
    end;
    }
    textelement(IssueDate)
    {
    trigger OnAfterAssignVariable()
    begin
        "Tax Exempt Certificate"."Issue Date":=ConvertTextToDate(IssueDate);
    end;
    }
    textelement(ExpirationDate)
    {
    trigger OnAfterAssignVariable()
    begin
        "Tax Exempt Certificate"."Expiration Date":=ConvertTextToDate(ExpirationDate);
        ValidateDates("Tax Exempt Certificate"."Issue Date", "Tax Exempt Certificate"."Expiration Date");
    end;
    }
    fieldelement(AuthorityState;
    "Tax Exempt Certificate"."Authority State")
    {
    }
    textelement(Status)
    {
    trigger OnAfterAssignVariable()
    begin
        ConvertStatus(Status, TempStatus);
        "Tax Exempt Certificate".Status:=TempStatus;
    end;
    }
    fieldelement(Notes;
    "Tax Exempt Certificate".Notes)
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
        if "Tax Exempt Certificate"."Customer No." = '' then Error('Customer No. is required on line %1', RecordCount);
        if "Tax Exempt Certificate"."Certificate No." = '' then Error('Certificate No. is required on line %1', RecordCount);
        // Check for duplicate certificate number
        CheckDuplicateCertificate("Tax Exempt Certificate"."Certificate No.", RecordCount);
        // Set defaults
        if Format("Tax Exempt Certificate".Status) = '' then "Tax Exempt Certificate".Status:="Tax Exempt Certificate".Status::Pending;
        // Set Ship-to Code to blank for customer-level certificates
        "Tax Exempt Certificate"."Ship-to Code":='';
        // Calculate Is Expired
        "Tax Exempt Certificate"."Is Expired":="Tax Exempt Certificate"."Expiration Date" < Today;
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
                }
                group(Information)
                {
                    Caption = 'CSV Format Information';

                    field(FormatInfo;'Expected CSV columns: Customer No., Certificate No., Certificate Type, Exemption Type, Issue Date, Expiration Date, Authority State, Status, Notes')
                    {
                        ApplicationArea = All;
                        Caption = 'Format';
                        Editable = false;
                        MultiLine = true;
                        ShowCaption = false;
                    }
                }
            }
        }
    }
    var TempTaxExemptCert: Record "Tax Exempt Certificate" temporary;
    Customer: Record Customer;
    TempCertType: Enum "Tax Exempt Certificate Type";
    TempExemptType: Enum "Tax Exemption Type";
    TempStatus: Enum "Tax Exempt Cert. Status";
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
        'PARTIAL EXEMPTION': ExemptType:=ExemptType::"Partial Exemption";
        'SALES TAX', 'SALES TAX ONLY': ExemptType:=ExemptType::"Sales Tax Only";
        'USE TAX', 'USE TAX ONLY': ExemptType:=ExemptType::"Use Tax Only";
        'STATE TAX', 'STATE TAX ONLY': ExemptType:=ExemptType::"State Tax Only";
        'LOCAL TAX', 'LOCAL TAX ONLY': ExemptType:=ExemptType::"Local Tax Only";
        else
            Error('Invalid Exemption Type: %1. Valid values are: Full Exemption, Partial Exemption, Sales Tax Only, Use Tax Only, State Tax Only, Local Tax Only', TypeText);
        end;
    end;
    local procedure ConvertStatus(StatusText: Text[20]; var Status: Enum "Tax Exempt Cert. Status")
    begin
        // Handle empty status - default to Pending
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
        ExistingCert.SetRange("Customer No.", "Tax Exempt Certificate"."Customer No.");
        ExistingCert.SetRange("Certificate No.", CertificateNo);
        if not ExistingCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2 in the main certificates table (line %3)', CertificateNo, "Tax Exempt Certificate"."Customer No.", LineNo);
        // Check in ship-to table for same customer
        ShipToCert.Reset();
        ShipToCert.SetRange("Customer No.", "Tax Exempt Certificate"."Customer No.");
        ShipToCert.SetRange("Certificate No.", CertificateNo);
        if not ShipToCert.IsEmpty then Error('Certificate No. %1 already exists for Customer %2 in the ship-to certificates table (line %3)', CertificateNo, "Tax Exempt Certificate"."Customer No.", LineNo);
    end;
    local procedure InsertCertificateRecord()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
    begin
        if ValidateOnly then exit;
        // Create a completely new record without any XMLport connection
        TaxExemptCert.Init();
        // Explicitly clear the Entry No. to ensure AutoIncrement works
        TaxExemptCert."Entry No.":=0;
        // Manually assign fields instead of TransferFields to avoid Entry No. conflict
        TaxExemptCert."Customer No.":="Tax Exempt Certificate"."Customer No.";
        TaxExemptCert."Ship-to Code":="Tax Exempt Certificate"."Ship-to Code";
        TaxExemptCert."Certificate No.":="Tax Exempt Certificate"."Certificate No.";
        TaxExemptCert."Certificate Type":="Tax Exempt Certificate"."Certificate Type";
        TaxExemptCert."Exemption Type":="Tax Exempt Certificate"."Exemption Type";
        TaxExemptCert."Issue Date":="Tax Exempt Certificate"."Issue Date";
        TaxExemptCert."Expiration Date":="Tax Exempt Certificate"."Expiration Date";
        TaxExemptCert."Authority State":="Tax Exempt Certificate"."Authority State";
        TaxExemptCert.Status:="Tax Exempt Certificate".Status;
        TaxExemptCert."Is Expired":="Tax Exempt Certificate"."Is Expired";
        TaxExemptCert.Notes:="Tax Exempt Certificate".Notes;
        // Validate the record before inserting
        TaxExemptCert.Validate("Customer No.");
        // Entry No. will be auto-assigned by the system
        TaxExemptCert.Insert(true);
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
