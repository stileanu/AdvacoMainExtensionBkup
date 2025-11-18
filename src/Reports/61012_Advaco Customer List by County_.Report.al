report 61012 "Advaco Customer List"
{
    ApplicationArea = All;
    Caption = 'Advaco Customer List';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Reports/61012_CustomerListByState.rdl';

    dataset
    {
        dataitem(Customer; Customer)
        {
            RequestFilterFields = "No.", "Name", "Country/Region Code", "County", "City";

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle; 'Advaco Customer List by State Report')
            {
            }
            column(FilterDescription; FilterDescription)
            {
            }
            column(PrintDate; Today)
            {
            }
            column(UserId; UserId)
            {
            }
            column(TaxExemptFilter; GetTaxExemptFilterText())
            {
            }
            column(ShowExpiredCerts; IncludeExpiredCerts)
            {
            }
            column(IncludeZeroRevenue; IncludeZeroRevenue)
            {
            }
            dataitem(StateGroup; "Integer")
            {
                DataItemTableView = sorting(Number);

                column(StateCode; StateCode)
                {
                }
                column(StateName; GetStateName(StateCode))
                {
                }
                column(StateCustomerCount; StateCustomerCount)
                {
                }
                column(StateTotalRevenue; StateTotalRevenue)
                {
                }
                column(StateAvgRevenue; StateAvgRevenue)
                {
                }
                column(StateTaxExemptCount; StateTaxExemptCount)
                {
                }
                dataitem(CustomerInState; Customer)
                {
                    column(CustomerNo; "No.")
                    {
                    }
                    column(CustomerName; Name)
                    {
                    }
                    column(CustomerAddress; Address)
                    {
                    }
                    column(CustomerAddress2; "Address 2")
                    {
                    }
                    column(CustomerCity; City)
                    {
                    }
                    column(CustomerCounty; County)
                    {
                    }
                    column(CustomerPostCode; "Post Code")
                    {
                    }
                    column(CustomerCountryCode; "Country/Region Code")
                    {
                    }
                    column(CustomerPhone; "Phone No.")
                    {
                    }
                    column(CustomerFax; "Fax No.")
                    {
                    }
                    column(CustomerEmail; "E-Mail")
                    {
                    }
                    column(CustomerWebsite; "E-Mail")
                    {
                    }
                    column(CustomerContact; Contact)
                    {
                    }
                    column(CustomerSalesperson; "Salesperson Code")
                    {
                    }
                    column(CustomerRep; Rep)
                    {
                    }
                    column(CustomerPaymentTerms; "Payment Terms Code")
                    {
                    }
                    column(CustomerCreditLimit; "Credit Limit (LCY)")
                    {
                    }
                    column(CustomerBalance; Balance)
                    {
                    }
                    column(CustomerTaxLiable; "Tax Liable")
                    {
                    }
                    column(CustomerTaxAreaCode; "Tax Area Code")
                    {
                    }
                    column(CustomerBlocked; Blocked)
                    {
                    }
                    column(CustomerSince; "Customer Since")
                    {
                    }
                    column(CustomerLastDateModified; "Last Date Modified")
                    {
                    }
                    column(CustomerRevenue; CustomerRevenue)
                    {
                    }
                    column(CustomerRevenueExclTax; CustomerRevenueExclTax)
                    {
                    }
                    column(CustomerTaxAmount; CustomerTaxAmount)
                    {
                    }
                    column(CustomerInvoiceCount; CustomerInvoiceCount)
                    {
                    }
                    column(CustomerLastInvoiceDate; CustomerLastInvoiceDate)
                    {
                    }
                    column(CustomerFirstInvoiceDate; CustomerFirstInvoiceDate)
                    {
                    }
                    column(CustomerAvgDaysToPay; CustomerAvgDaysToPay)
                    {
                    }
                    column(HasTaxExemptCert; HasTaxExemptCert)
                    {
                    }
                    column(TaxExemptCertCount; TaxExemptCertCount)
                    {
                    }
                    column(TaxExemptCertNo; TaxExemptCertNo)
                    {
                    }
                    column(TaxExemptStatus; TaxExemptStatus)
                    {
                    }
                    column(TaxExemptExpiration; TaxExemptExpiration)
                    {
                    }
                    column(TaxExemptType; TaxExemptType)
                    {
                    }
                    column(TaxExemptAuthority; TaxExemptAuthority)
                    {
                    }
                    column(ShipToTaxExemptCount; ShipToTaxExemptCount)
                    {
                    }
                    column(ShipToTaxExemptStates; ShipToTaxExemptStates)
                    {
                    }
                    trigger OnAfterGetRecord()
                    begin
                        CalculateCustomerMetrics();
                        GetTaxExemptInfo();
                        // Apply revenue and tax exempt filters
                        if not ShouldIncludeCustomer() then CurrReport.Skip();
                        // Update state totals
                        StateCustomerCount += 1;
                        StateTotalRevenue += CustomerRevenue;
                        if HasTaxExemptCert then StateTaxExemptCount += 1;
                    end;

                    trigger OnPreDataItem()
                    begin
                        SetRange(County, StateCode);
                    end;
                }
                trigger OnPreDataItem()
                begin
                    Clear(StateList);
                    PopulateStateList();
                    SetRange(Number, 1, StateList.Count);
                end;

                trigger OnAfterGetRecord()
                begin
                    if StateList.Count >= Number then begin
                        StateCode := StateList.Get(Number);
                        // Reset state totals
                        Clear(StateCustomerCount);
                        Clear(StateTotalRevenue);
                        Clear(StateTaxExemptCount);
                        Clear(StateAvgRevenue);
                    end
                    else
                        CurrReport.Break();
                end;

                trigger OnPostDataItem()
                begin
                    // Calculate state averages
                    if StateCustomerCount > 0 then StateAvgRevenue := StateTotalRevenue / StateCustomerCount;
                end;
            }
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Options)
                {
                    Caption = 'Options';

                    field(StartDateField; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Specifies the start date for the revenue calculation period.';
                    }
                    field(EndDateField; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for the revenue calculation period.';
                    }
                    field(TaxExemptFilterField; TaxExemptFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Tax Exempt Filter';
                        ToolTip = 'Filter by tax exempt status: All customers, With Tax Exempt Certificates, or Without Tax Exempt Certificates.';
                    }
                    field(IncludeExpiredCertsField; IncludeExpiredCerts)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Certificates';
                        ToolTip = 'Include customers with expired tax exempt certificates.';
                    }
                    field(IncludeZeroRevenueField; IncludeZeroRevenue)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Zero Revenue Customers';
                        ToolTip = 'Include customers with no revenue in the specified period.';
                    }
                    field(MinRevenueField; MinimumRevenue)
                    {
                        ApplicationArea = All;
                        Caption = 'Minimum Revenue';
                        ToolTip = 'Only include customers with revenue above this amount.';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            if StartDate = 0D then StartDate := CalcDate('-1Y', Today);
            if EndDate = 0D then EndDate := Today;
            IncludeZeroRevenue := true;
        end;
    }
    var
        StartDate: Date;
        EndDate: Date;
        TaxExemptFilter: Enum "Tax Exempt Filter Option";
        IncludeExpiredCerts: Boolean;
        IncludeZeroRevenue: Boolean;
        MinimumRevenue: Decimal;
        FilterDescription: Text[250];
        StateList: List of [Text[30]];
        StateCode: Text[30];
        StateCustomerCount: Integer;
        StateTotalRevenue: Decimal;
        StateAvgRevenue: Decimal;
        StateTaxExemptCount: Integer;
        CustomerRevenue: Decimal;
        CustomerRevenueExclTax: Decimal;
        CustomerTaxAmount: Decimal;
        CustomerInvoiceCount: Integer;
        CustomerLastInvoiceDate: Date;
        CustomerFirstInvoiceDate: Date;
        CustomerAvgDaysToPay: Decimal;
        HasTaxExemptCert: Boolean;
        TaxExemptCertCount: Integer;
        TaxExemptCertNo: Code[30];
        TaxExemptStatus: Text[20];
        TaxExemptExpiration: Date;
        TaxExemptType: Text[30];
        TaxExemptAuthority: Text[100];
        ShipToTaxExemptCount: Integer;
        ShipToTaxExemptStates: Text[250];

    trigger OnPreReport()
    begin
        FilterDescription := Customer.GetFilters;
        if FilterDescription = '' then FilterDescription := 'No filters applied';
    end;

    local procedure PopulateStateList()
    var
        TempCustomer: Record Customer temporary;
        CurrentState: Text[30];
    begin
        Customer.Reset();
        if Customer.FindSet() then
            repeat
                CurrentState := Customer.County;
                if (CurrentState <> '') and (not StateList.Contains(CurrentState)) then StateList.Add(CurrentState);
            until Customer.Next() = 0;
    end;

    local procedure CalculateCustomerMetrics()
    var
        SalesInvoiceHeader: Record "Sales Invoice Header";
        CustLedgEntry: Record "Cust. Ledger Entry";
        SalesInvoiceLine: Record "Sales Invoice Line";
        TotalDays: Integer;
        InvoiceCount: Integer;
    begin
        Clear(CustomerRevenue);
        Clear(CustomerRevenueExclTax);
        Clear(CustomerTaxAmount);
        Clear(CustomerInvoiceCount);
        Clear(CustomerLastInvoiceDate);
        Clear(CustomerFirstInvoiceDate);
        Clear(CustomerAvgDaysToPay);
        // Calculate revenue from sales invoices
        SalesInvoiceHeader.Reset();
        SalesInvoiceHeader.SetRange("Bill-to Customer No.", Customer."No.");
        SalesInvoiceHeader.SetRange("Posting Date", StartDate, EndDate);
        if SalesInvoiceHeader.FindSet() then begin
            CustomerFirstInvoiceDate := SalesInvoiceHeader."Posting Date";
            repeat
                CustomerRevenue += SalesInvoiceHeader.Amount;
                CustomerRevenueExclTax += SalesInvoiceHeader.Amount;
                CustomerTaxAmount += (SalesInvoiceHeader."Amount Including VAT" - SalesInvoiceHeader.Amount);
                CustomerInvoiceCount += 1;
                CustomerLastInvoiceDate := SalesInvoiceHeader."Posting Date";
            until SalesInvoiceHeader.Next() = 0;
        end;
        // Calculate average days to pay
        CustLedgEntry.Reset();
        CustLedgEntry.SetRange("Customer No.", Customer."No.");
        CustLedgEntry.SetRange("Document Type", CustLedgEntry."Document Type"::Invoice);
        CustLedgEntry.SetRange("Posting Date", StartDate, EndDate);
        CustLedgEntry.SetRange(Open, false);
        if CustLedgEntry.FindSet() then begin
            TotalDays := 0;
            InvoiceCount := 0;
            repeat
                if CustLedgEntry."Closed at Date" <> 0D then begin
                    TotalDays += CustLedgEntry."Closed at Date" - CustLedgEntry."Posting Date";
                    InvoiceCount += 1;
                end;
            until CustLedgEntry.Next() = 0;
            if InvoiceCount > 0 then CustomerAvgDaysToPay := TotalDays / InvoiceCount;
        end;
    end;

    local procedure GetTaxExemptInfo()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
        StatesList: List of [Text[30]];
        StateText: Text[250];
        i: Integer;
    begin
        Clear(HasTaxExemptCert);
        Clear(TaxExemptCertCount);
        Clear(TaxExemptCertNo);
        Clear(TaxExemptStatus);
        Clear(TaxExemptExpiration);
        Clear(TaxExemptType);
        Clear(TaxExemptAuthority);
        Clear(ShipToTaxExemptCount);
        Clear(ShipToTaxExemptStates);
        // Count customer-level certificates
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Customer No.", Customer."No.");
        if not IncludeExpiredCerts then TaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        TaxExemptCertCount := TaxExemptCert.Count;
        if TaxExemptCertCount > 0 then begin
            HasTaxExemptCert := true;
            TaxExemptCert.SetFilter(Status, '<>%1', TaxExemptCert.Status::Rejected);
            if TaxExemptCert.FindFirst() then begin
                TaxExemptCertNo := TaxExemptCert."Certificate No.";
                TaxExemptStatus := Format(TaxExemptCert.Status);
                TaxExemptExpiration := TaxExemptCert."Expiration Date";
                TaxExemptType := Format(TaxExemptCert."Exemption Type");
                TaxExemptAuthority := TaxExemptCert."Authority State";
            end;
        end;
        // Count ship-to level certificates and collect states
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetRange("Customer No.", Customer."No.");
        if not IncludeExpiredCerts then ShipToTaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        ShipToTaxExemptCount := ShipToTaxExemptCert.Count;
        if ShipToTaxExemptCount > 0 then begin
            HasTaxExemptCert := true;
            // Collect unique states for ship-to certificates
            ShipToTaxExemptCert.SetFilter(Status, '<>%1', ShipToTaxExemptCert.Status::Rejected);
            if ShipToTaxExemptCert.FindSet() then
                repeat
                    if (ShipToTaxExemptCert."Authority State" <> '') and (not StatesList.Contains(ShipToTaxExemptCert."Authority State")) then StatesList.Add(ShipToTaxExemptCert."Authority State");
                    // Use first certificate for primary info if no customer-level cert
                    if TaxExemptCertCount = 0 then begin
                        TaxExemptCertNo := ShipToTaxExemptCert."Certificate No.";
                        TaxExemptStatus := Format(ShipToTaxExemptCert.Status);
                        TaxExemptExpiration := ShipToTaxExemptCert."Expiration Date";
                        TaxExemptType := Format(ShipToTaxExemptCert."Exemption Type");
                        TaxExemptAuthority := ShipToTaxExemptCert."Authority State";
                        TaxExemptCertCount := 1; // Reset to 1 to show we have at least one cert
                    end;
                until ShipToTaxExemptCert.Next() = 0;
            // Build states list text
            for i := 1 to StatesList.Count do begin
                if StateText <> '' then StateText += ', ';
                StateText += StatesList.Get(i);
                if StrLen(StateText) > 200 then begin // Prevent overflow
                    StateText += '...';
                    break;
                end;
            end;
            ShipToTaxExemptStates := StateText;
        end;
    end;

    local procedure ShouldIncludeCustomer(): Boolean
    begin
        // Apply revenue filter
        if not IncludeZeroRevenue and (CustomerRevenue = 0) then exit(false);
        if CustomerRevenue < MinimumRevenue then exit(false);
        // Apply tax exempt filter
        case TaxExemptFilter of
            TaxExemptFilter::"With Tax Exempt Certificates":
                exit(HasTaxExemptCert);
            TaxExemptFilter::"Without Tax Exempt Certificates":
                exit(not HasTaxExemptCert);
            else
                exit(true);
        end;
    end;

    local procedure GetTaxExemptFilterText(): Text[50]
    begin
        case TaxExemptFilter of
            TaxExemptFilter::All:
                exit('All Customers');
            TaxExemptFilter::"With Tax Exempt Certificates":
                exit('With Tax Exempt Certificates');
            TaxExemptFilter::"Without Tax Exempt Certificates":
                exit('Without Tax Exempt Certificates');
            else
                exit('All Customers');
        end;
    end;

    local procedure GetStateName(StateCodeParam: Text[30]): Text[50]
    begin
        // Convert state codes to full names - add more as needed
        case StateCodeParam of
            'AL':
                exit('Alabama');
            'AK':
                exit('Alaska');
            'AZ':
                exit('Arizona');
            'AR':
                exit('Arkansas');
            'CA':
                exit('California');
            'CO':
                exit('Colorado');
            'CT':
                exit('Connecticut');
            'DE':
                exit('Delaware');
            'FL':
                exit('Florida');
            'GA':
                exit('Georgia');
            'HI':
                exit('Hawaii');
            'ID':
                exit('Idaho');
            'IL':
                exit('Illinois');
            'IN':
                exit('Indiana');
            'IA':
                exit('Iowa');
            'KS':
                exit('Kansas');
            'KY':
                exit('Kentucky');
            'LA':
                exit('Louisiana');
            'ME':
                exit('Maine');
            'MD':
                exit('Maryland');
            'MA':
                exit('Massachusetts');
            'MI':
                exit('Michigan');
            'MN':
                exit('Minnesota');
            'MS':
                exit('Mississippi');
            'MO':
                exit('Missouri');
            'MT':
                exit('Montana');
            'NE':
                exit('Nebraska');
            'NV':
                exit('Nevada');
            'NH':
                exit('New Hampshire');
            'NJ':
                exit('New Jersey');
            'NM':
                exit('New Mexico');
            'NY':
                exit('New York');
            'NC':
                exit('North Carolina');
            'ND':
                exit('North Dakota');
            'OH':
                exit('Ohio');
            'OK':
                exit('Oklahoma');
            'OR':
                exit('Oregon');
            'PA':
                exit('Pennsylvania');
            'RI':
                exit('Rhode Island');
            'SC':
                exit('South Carolina');
            'SD':
                exit('South Dakota');
            'TN':
                exit('Tennessee');
            'TX':
                exit('Texas');
            'UT':
                exit('Utah');
            'VT':
                exit('Vermont');
            'VA':
                exit('Virginia');
            'WA':
                exit('Washington');
            'WV':
                exit('West Virginia');
            'WI':
                exit('Wisconsin');
            'WY':
                exit('Wyoming');
            'DC':
                exit('District of Columbia');
            else
                exit(StateCodeParam);
        end;
    end;
}
