report 50200 "Ship-to Tax Exempt Cert. List"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Ship-to Tax Exempt Certificate List';
    DefaultLayout = RDLC;
    RDLCLayout = './Reports/ShipToTaxExemptCertList.rdl';

    dataset
    {
        dataitem("Ship-to Tax Exempt Certificate"; "Ship-to Tax Exempt Certificate")
        {
            RequestFilterFields = "Customer No.", "Ship-to Code", "Certificate Type", "Status", "Expiration Date";

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle; ReportTitle)
            {
            }
            column(PrintDate; Format(Today, 0, 4))
            {
            }
            column(PrintTime; Format(Time, 0, 1))
            {
            }
            column(UserID; UserId)
            {
            }
            column(EntryNo; "Entry No.")
            {
            }
            column(CustomerNo; "Customer No.")
            {
            }
            column(CustomerName; "Customer Name")
            {
            }
            column(ShipToCode; "Ship-to Code")
            {
            }
            column(ShipToName; "Ship-to Name")
            {
            }
            column(ShipToAddress; "Ship-to Address")
            {
            }
            column(ShipToCity; "Ship-to City")
            {
            }
            column(ShipToState; "Ship-to State")
            {
            }
            column(ShipToZIPCode; "Ship-to ZIP Code")
            {
            }
            column(ShipToCountry; "Ship-to Country")
            {
            }
            column(CertificateNo; "Certificate No.")
            {
            }
            column(CertificateType; "Certificate Type")
            {
            }
            column(ExemptionType; "Exemption Type")
            {
            }
            column(IssueDate; Format("Issue Date"))
            {
            }
            column(ExpirationDate; Format("Expiration Date"))
            {
            }
            column(IsExpired; "Is Expired")
            {
            }
            column(IssuingAuthority; "Issuing Authority")
            {
            }
            column(AuthorityState; "Authority State")
            {
            }
            column(Status; "Status")
            {
            }
            column(VerificationDate; Format("Verification Date"))
            {
            }
            column(VerifiedBy; "Verified By")
            {
            }
            column(TaxAreaCode; "Tax Area Code")
            {
            }
            column(Notes; "Notes")
            {
            }
            column(DocumentFileName; "Document File Name")
            {
            }
            column(HasDocument; HasDocument)
            {
            }
            column(ExpirationWarning; ExpirationWarning)
            {
            }
            column(FullShipToAddress; FullShipToAddress)
            {
            }
            trigger OnAfterGetRecord()
            begin
                HasDocument:="Certificate Document".HasValue;
                ExpirationWarning:=ShowExpirationWarning();
                FullShipToAddress:=GetShipToAddressText();
            end;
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
                    Caption = 'Options';

                    field(IncludeExpired; IncludeExpired)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Certificates';
                        ToolTip = 'Include expired certificates in the report.';
                    }
                    field(ValidOnly; ValidOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Valid Certificates Only';
                        ToolTip = 'Show only verified and non-expired certificates.';
                    }
                    field(ShowExpiringWarning; ShowExpiringWarning)
                    {
                        ApplicationArea = All;
                        Caption = 'Highlight Expiring Certificates';
                        ToolTip = 'Highlight certificates that are expiring within 30 days.';
                    }
                    field(GroupByShipTo; GroupByShipTo)
                    {
                        ApplicationArea = All;
                        Caption = 'Group by Ship-to Address';
                        ToolTip = 'Group the report by ship-to address.';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            IncludeExpired:=true;
            ValidOnly:=false;
            ShowExpiringWarning:=true;
            GroupByShipTo:=true;
        end;
    }
    trigger OnPreReport()
    begin
        ReportTitle:='Ship-to Tax Exempt Certificate List';
        // Apply additional filters only if not already filtered by list page
        if ValidOnly then begin
            if "Ship-to Tax Exempt Certificate".GetFilter("Status") = '' then "Ship-to Tax Exempt Certificate".SetRange("Status", "Ship-to Tax Exempt Certificate"."Status"::Verified);
            if "Ship-to Tax Exempt Certificate".GetFilter("Is Expired") = '' then "Ship-to Tax Exempt Certificate".SetRange("Is Expired", false);
            ReportTitle+=' - Valid Certificates Only';
        end
        else if not IncludeExpired then begin
                if "Ship-to Tax Exempt Certificate".GetFilter("Is Expired") = '' then "Ship-to Tax Exempt Certificate".SetRange("Is Expired", false);
                ReportTitle+=' - Excluding Expired';
            end;
        if GroupByShipTo then ReportTitle+=' - Grouped by Ship-to Address';
    end;
    var ReportTitle: Text;
    IncludeExpired: Boolean;
    ValidOnly: Boolean;
    ShowExpiringWarning: Boolean;
    GroupByShipTo: Boolean;
    HasDocument: Boolean;
    ExpirationWarning: Boolean;
    FullShipToAddress: Text;
    local procedure ShowExpirationWarning(): Boolean begin
        if not ShowExpiringWarning then exit(false);
        // Show warning if certificate expires within 30 days
        exit(("Ship-to Tax Exempt Certificate"."Expiration Date" <> 0D) and ("Ship-to Tax Exempt Certificate"."Expiration Date" <= CalcDate('+30D', Today)) and not "Ship-to Tax Exempt Certificate"."Is Expired");
    end;
    local procedure GetShipToAddressText(): Text var
        AddressText: Text;
    begin
        AddressText:="Ship-to Tax Exempt Certificate"."Ship-to Address";
        if "Ship-to Tax Exempt Certificate"."Ship-to City" <> '' then begin
            if AddressText <> '' then AddressText+=', ';
            AddressText+="Ship-to Tax Exempt Certificate"."Ship-to City";
        end;
        if "Ship-to Tax Exempt Certificate"."Ship-to State" <> '' then begin
            if AddressText <> '' then AddressText+=', ';
            AddressText+="Ship-to Tax Exempt Certificate"."Ship-to State";
        end;
        if "Ship-to Tax Exempt Certificate"."Ship-to ZIP Code" <> '' then begin
            if AddressText <> '' then AddressText+=' ';
            AddressText+="Ship-to Tax Exempt Certificate"."Ship-to ZIP Code";
        end;
        if "Ship-to Tax Exempt Certificate"."Ship-to Country" <> '' then begin
            if AddressText <> '' then AddressText+=', ';
            AddressText+="Ship-to Tax Exempt Certificate"."Ship-to Country";
        end;
        exit(AddressText);
    end;
}
