table 50203 "Ship-to Tax Exempt Certificate"
{
    Caption = 'Ship-to Tax Exempt Certificate';
    DataClassification = CustomerContent;
    LookupPageID = "Ship-to Tax Exempt Cert. List";
    DrillDownPageID = "Ship-to Tax Exempt Cert. Card";

    fields
    {
        field(1; "Entry No."; Integer)
        {
            Caption = 'Entry No.';
            AutoIncrement = true;
            DataClassification = SystemMetadata;
        }
        field(10; "Customer No."; Code[20])
        {
            Caption = 'Customer No.';
            TableRelation = Customer;
            NotBlank = true;
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                Customer: Record Customer;
            begin
                if Customer.Get("Customer No.")then "Customer Name":=Customer.Name;
            end;
        }
        field(11; "Ship-to Code"; Code[10])
        {
            Caption = 'Ship-to Code';
            TableRelation = "Ship-to Address".Code where("Customer No."=field("Customer No."));
            NotBlank = true;
            DataClassification = CustomerContent;

            trigger OnValidate()
            var
                ShipToAddress: Record "Ship-to Address";
            begin
                if ShipToAddress.Get("Customer No.", "Ship-to Code")then begin
                    "Ship-to Name":=ShipToAddress.Name;
                    "Ship-to Address":=ShipToAddress.Address;
                    "Ship-to Address 2":=ShipToAddress."Address 2";
                    "Ship-to City":=ShipToAddress.City;
                    "Ship-to State":=ShipToAddress.County;
                    "Ship-to ZIP Code":=ShipToAddress."Post Code";
                    "Ship-to Country":=ShipToAddress."Country/Region Code";
                end;
            end;
            trigger OnLookup()
            var
                ShipToAddress: Record "Ship-to Address";
            begin
                if "Customer No." = '' then begin
                    Message('Please select a Customer No. first before selecting a Ship-to Code.');
                    exit;
                end;
                ShipToAddress.SetRange("Customer No.", "Customer No.");
                if Page.RunModal(Page::"Ship-to Address List", ShipToAddress) = Action::LookupOK then begin
                    "Ship-to Code":=ShipToAddress.Code;
                    Validate("Ship-to Code");
                end;
            end;
        }
        field(12; "Customer Name"; Text[100])
        {
            Caption = 'Customer Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(13; "Ship-to Name"; Text[100])
        {
            Caption = 'Ship-to Name';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(14; "Ship-to Address"; Text[100])
        {
            Caption = 'Ship-to Address';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(15; "Ship-to Address 2"; Text[50])
        {
            Caption = 'Ship-to Address 2';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(16; "Ship-to City"; Text[30])
        {
            Caption = 'Ship-to City';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(17; "Ship-to State"; Text[30])
        {
            Caption = 'Ship-to State';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(18; "Ship-to ZIP Code"; Code[20])
        {
            Caption = 'Ship-to ZIP Code';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(19; "Ship-to Country"; Code[10])
        {
            Caption = 'Ship-to Country';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(20; "Certificate No."; Code[50])
        {
            Caption = 'Certificate No.';
            DataClassification = CustomerContent;
            NotBlank = true;
        }
        field(21; "Certificate Type";Enum "Ship-to Tax Exempt Cert. Type")
        {
            Caption = 'Certificate Type';
            DataClassification = CustomerContent;
        }
        field(22; "Exemption Type";Enum "Ship-to Tax Exemption Type")
        {
            Caption = 'Exemption Type';
            DataClassification = CustomerContent;
        }
        field(30; "Issue Date"; Date)
        {
            Caption = 'Issue Date';
            DataClassification = CustomerContent;
        }
        field(31; "Expiration Date"; Date)
        {
            Caption = 'Expiration Date';
            DataClassification = CustomerContent;

            trigger OnValidate()
            begin
                if("Expiration Date" <> 0D) and ("Issue Date" <> 0D)then if "Expiration Date" < "Issue Date" then Error('Expiration Date cannot be earlier than Issue Date.');
                UpdateExpirationStatus();
            end;
        }
        field(32; "Is Expired"; Boolean)
        {
            Caption = 'Is Expired';
            DataClassification = CustomerContent;
            Editable = false;
        }
        field(40; "Issuing Authority"; Text[100])
        {
            Caption = 'Issuing Authority';
            DataClassification = CustomerContent;
        }
        field(41; "Authority State"; Text[100])
        {
            Caption = 'Authority State';
            DataClassification = CustomerContent;
        }
        field(50; "Certificate Document"; Media)
        {
            Caption = 'Certificate Document';
            DataClassification = CustomerContent;
        }
        field(51; "Document File Name"; Text[250])
        {
            Caption = 'Document File Name';
            DataClassification = CustomerContent;
        }
        field(60; "Tax Area Code"; Code[20])
        {
            Caption = 'Tax Area Code';
            TableRelation = "Tax Area";
            DataClassification = CustomerContent;
        }
        field(61; "Tax Jurisdiction Code"; Code[10])
        {
            Caption = 'Tax Jurisdiction Code';
            TableRelation = "Tax Jurisdiction";
            DataClassification = CustomerContent;
        }
        field(70; "Status";Enum "Ship-to Tax Exempt Status")
        {
            Caption = 'Status';
            DataClassification = CustomerContent;
        }
        field(71; "Verification Date"; Date)
        {
            Caption = 'Verification Date';
            DataClassification = CustomerContent;
        }
        field(72; "Verified By"; Code[50])
        {
            Caption = 'Verified By';
            DataClassification = EndUserIdentifiableInformation;
            TableRelation = "User Setup"."User ID";
        }
        field(80; "Notes"; Text[250])
        {
            Caption = 'Notes';
            DataClassification = CustomerContent;
        }
        field(90; "Created Date"; DateTime)
        {
            Caption = 'Created Date';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(91; "Created By"; Code[50])
        {
            Caption = 'Created By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
        field(92; "Last Modified Date"; DateTime)
        {
            Caption = 'Last Modified Date';
            DataClassification = SystemMetadata;
            Editable = false;
        }
        field(93; "Last Modified By"; Code[50])
        {
            Caption = 'Last Modified By';
            DataClassification = EndUserIdentifiableInformation;
            Editable = false;
        }
    }
    keys
    {
        key(PK; "Entry No.")
        {
            Clustered = true;
        }
        key(ShipTo; "Customer No.", "Ship-to Code", "Certificate No.")
        {
        }
        key(CertificateNo; "Certificate No.")
        {
        }
        key(ExpirationDate; "Expiration Date")
        {
        }
    }
    fieldgroups
    {
        fieldgroup(DropDown; "Certificate No.", "Customer No.", "Ship-to Code", "Ship-to Name", "Expiration Date", "Status")
        {
        }
        fieldgroup(Brick; "Certificate No.", "Ship-to Name", "Expiration Date", "Status")
        {
        }
    }
    trigger OnInsert()
    begin
        "Created Date":=CurrentDateTime;
        "Created By":=UserId;
        UpdateExpirationStatus();
    end;
    trigger OnModify()
    begin
        "Last Modified Date":=CurrentDateTime;
        "Last Modified By":=UserId;
        UpdateExpirationStatus();
    end;
    var DocumentAlreadyExistsErr: Label 'A tax exempt certificate with number %1 already exists for customer %2, ship-to %3.', Comment = '%1 = Certificate No., %2 = Customer No., %3 = Ship-to Code';
    procedure UploadCertificateDocument()
    var
        InStream: InStream;
        FileName: Text;
    begin
        if UploadIntoStream('Upload Tax Exempt Certificate', '', 'PDF Files (*.pdf)|*.pdf|Image Files (*.jpg;*.jpeg;*.png)|*.jpg;*.jpeg;*.png|All Files (*.*)|*.*', FileName, InStream)then begin
            Clear("Certificate Document");
            "Certificate Document".ImportStream(InStream, FileName);
            "Document File Name":=FileName;
            if Modify(true)then begin
                if "Certificate Document".HasValue then Message('Certificate document uploaded and stored successfully.\File: %1', "Document File Name")
                else
                    Message('Warning: Document upload may have failed. Please try again.');
            end
            else
                Message('Error: Failed to save certificate record.');
        end
        else
            Message('Document upload was cancelled.');
    end;
    procedure DownloadCertificateDocument()
    var
        TempBlob: Codeunit "Temp Blob";
        OutStream: OutStream;
        InStream: InStream;
        FileName: Text;
    begin
        if not "Certificate Document".HasValue then begin
            Message('No certificate document is attached.');
            exit;
        end;
        TempBlob.CreateOutStream(OutStream);
        "Certificate Document".ExportStream(OutStream);
        TempBlob.CreateInStream(InStream);
        if "Document File Name" <> '' then FileName:="Document File Name"
        else
            FileName:=StrSubstNo('Certificate_%1_%2_%3.pdf', "Customer No.", "Ship-to Code", "Certificate No.");
        DownloadFromStream(InStream, 'Download Certificate', '', '', FileName);
    end;
    procedure ViewCertificateDocument()
    var
        InStream: InStream;
    begin
        if not "Certificate Document".HasValue then begin
            Message('No certificate document is attached.');
            exit;
        end;
        // Simply download the file for viewing
        DownloadCertificateDocument();
    end;
    procedure UpdateExpirationStatus()
    begin
        if "Expiration Date" <> 0D then "Is Expired":="Expiration Date" < Today
        else
            "Is Expired":=false;
    end;
    procedure CheckForDuplicateCertificate()
    var
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        ShipToTaxExemptCert.SetRange("Customer No.", "Customer No.");
        ShipToTaxExemptCert.SetRange("Ship-to Code", "Ship-to Code");
        ShipToTaxExemptCert.SetRange("Certificate No.", "Certificate No.");
        ShipToTaxExemptCert.SetFilter("Entry No.", '<>%1', "Entry No.");
        if not ShipToTaxExemptCert.IsEmpty then Error(DocumentAlreadyExistsErr, "Certificate No.", "Customer No.", "Ship-to Code");
    end;
    procedure VerifyCertificate()
    begin
        "Status":="Status"::Verified;
        "Verification Date":=Today;
        "Verified By":=UserId;
        Modify(true);
    end;
    procedure ExpireCertificate()
    begin
        "Status":="Status"::Expired;
        Modify(true);
    end;
    procedure IsValidForTax(): Boolean begin
        exit(("Status" = "Status"::Verified) and not "Is Expired");
    end;
    procedure GetExpirationWarningDays(): Integer begin
        exit(30);
    end;
    procedure ShowExpirationWarning(): Boolean begin
        if("Expiration Date" = 0D) or "Is Expired" then exit(false);
        exit("Expiration Date" <= CalcDate(StrSubstNo('+%1D', GetExpirationWarningDays()), Today));
    end;
    procedure GetShipToAddressText(): Text begin
        exit(StrSubstNo('%1 %2, %3, %4 %5', "Ship-to Address", "Ship-to Address 2", "Ship-to City", "Ship-to State", "Ship-to ZIP Code").Trim());
    end;
}
