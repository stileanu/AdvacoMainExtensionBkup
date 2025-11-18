report 50300 "Revenue by State Report"
{
    ApplicationArea = All;
    Caption = 'Revenue by State Report';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Reports/50300_RevenueByStateReport.Report.rdl';

    dataset
    {
        dataitem(Customer; Customer)
        {
            RequestFilterFields = "No.", "Name", "Country/Region Code";

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle;'Revenue by State Report')
            {
            }
            column(FilterDescription; FilterDescription)
            {
            }
            column(PrintDate; Today)
            {
            }
            column(CustomerNo; "No.")
            {
            }
            column(CustomerName; Name)
            {
            }
            column(CustomerState; CustomerState)
            {
            }
            column(PrimaryState; GetPrimaryState())
            {
            }
            column(CustomerCity; City)
            {
            }
            column(CustomerAddress; Address)
            {
            }
            column(CustomerPostCode; "Post Code")
            {
            }
            column(TaxAreaCode; "Tax Area Code")
            {
            }
            column(TaxLiable; "Tax Liable")
            {
            }
            column(HasTaxExemptCert; HasTaxExemptCert)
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
            column(TotalRevenue; TotalRevenue)
            {
            }
            column(TotalRevenueExclTax; TotalRevenueExclTax)
            {
            }
            column(TotalTaxAmount; TotalTaxAmount)
            {
            }
            column(InvoiceCount; InvoiceCount)
            {
            }
            trigger OnPreDataItem()
            begin
                // Set up filters based on request page
                if StartDate <> 0D then SetFilter("Date Filter", '%1..%2', StartDate, EndDate);
                // Build filter description
                FilterDescription:='';
                if StartDate <> 0D then FilterDescription:=StrSubstNo('Date Range: %1 to %2', StartDate, EndDate);
                if ShowTaxExemptOnly then FilterDescription:=FilterDescription + ' | Tax Exempt Customers Only';
                if ShowTaxableOnly then FilterDescription:=FilterDescription + ' | Taxable Customers Only';
                if SelectedStates <> '' then FilterDescription:=FilterDescription + ' | States: ' + SelectedStates;
            end;
            trigger OnAfterGetRecord()
            begin
                // Get customer state from address or country
                CustomerState:=GetCustomerState();
                // Calculate revenue for this customer
                CalculateCustomerRevenue();
                // Get tax exempt certificate information
                GetTaxExemptInfo();
                // Apply tax status filter
                if ShowTaxExemptOnly and not HasTaxExemptCert then CurrReport.Skip();
                if ShowTaxableOnly and HasTaxExemptCert then CurrReport.Skip();
                // Apply state filter if specified
                if SelectedStates <> '' then if not IsStateInFilter(CustomerState, SelectedStates)then CurrReport.Skip();
                // Skip if no significant revenue in the period
                if TotalRevenue <= 0 then CurrReport.Skip();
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
                group(Filters)
                {
                    Caption = 'Report Filters';

                    field(StartDate; StartDate)
                    {
                        ApplicationArea = All;
                        Caption = 'Start Date';
                        ToolTip = 'Specify the start date for the revenue period.';
                    }
                    field(EndDate; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specify the end date for the revenue period.';
                    }
                    field(SelectedStates; SelectedStates)
                    {
                        ApplicationArea = All;
                        Caption = 'States (comma separated)';
                        ToolTip = 'Enter specific states to include using two-letter codes (e.g., TX,CA,NY) or full names (e.g., Texas,California,New York). Leave blank for all states.';
                        MultiLine = true;
                    }
                }
                group(TaxStatusFilter)
                {
                    Caption = 'Tax Status Filter';

                    field(ShowTaxExemptOnly; ShowTaxExemptOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Tax Exempt Customers Only';
                        ToolTip = 'Select to show only customers with valid tax exempt certificates.';
                    }
                    field(ShowTaxableOnly; ShowTaxableOnly)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Taxable Customers Only';
                        ToolTip = 'Select to show only customers without tax exempt certificates.';
                    }
                    field(IncludeExpiredCerts; IncludeExpiredCerts)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Certificates';
                        ToolTip = 'Select to include customers with expired tax exempt certificates in tax exempt category.';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            if StartDate = 0D then StartDate:=CalcDate('-1Y', Today);
            if EndDate = 0D then EndDate:=Today;
        end;
    }
    var StartDate: Date;
    EndDate: Date;
    SelectedStates: Text;
    ShowTaxExemptOnly: Boolean;
    ShowTaxableOnly: Boolean;
    IncludeExpiredCerts: Boolean;
    FilterDescription: Text;
    TotalRevenue: Decimal;
    TotalRevenueExclTax: Decimal;
    TotalTaxAmount: Decimal;
    InvoiceCount: Integer;
    HasTaxExemptCert: Boolean;
    TaxExemptCertNo: Text[50];
    TaxExemptStatus: Text[30];
    TaxExemptExpiration: Date;
    CustomerState: Text[250]; // Increased size to handle multiple states
    local procedure GetCustomerState(): Text[250]var
        ShipToAddress: Record "Ship-to Address";
        StatesList: List of[Text];
        StateCode: Text[30];
        CustomerStateCode: Text[30];
        StatesText: Text[250];
        i: Integer;
    begin
        Clear(StatesList);
        // First, get the customer's main address state
        if Customer.County <> '' then CustomerStateCode:=Customer.County
        else if Customer."Country/Region Code" <> '' then CustomerStateCode:=Customer."Country/Region Code"
            else
                CustomerStateCode:='Unknown';
        // Convert and add customer's main state if valid
        CustomerStateCode:=ConvertToStateCode(CustomerStateCode);
        if(CustomerStateCode <> 'Unknown') and (CustomerStateCode <> '')then StatesList.Add(CustomerStateCode);
        // Get all ship-to addresses for this customer
        ShipToAddress.Reset();
        ShipToAddress.SetRange("Customer No.", Customer."No.");
        if ShipToAddress.FindSet()then repeat // Get state from ship-to address
                if ShipToAddress.County <> '' then StateCode:=ShipToAddress.County
                else if ShipToAddress."Country/Region Code" <> '' then StateCode:=ShipToAddress."Country/Region Code"
                    else
                        StateCode:='';
                // Convert to standard state code
                if StateCode <> '' then begin
                    StateCode:=ConvertToStateCode(StateCode);
                    // Add to list if not already present and valid
                    if(StateCode <> 'Unknown') and (StateCode <> '') and (not StatesList.Contains(StateCode))then StatesList.Add(StateCode);
                end;
            until ShipToAddress.Next() = 0;
        // Build comma-separated string of states
        StatesText:='';
        for i:=1 to StatesList.Count do begin
            if StatesText <> '' then StatesText:=StatesText + ', ';
            StatesText:=StatesText + StatesList.Get(i);
        end;
        // Return states list or 'Unknown' if no states found
        if StatesText = '' then exit('Unknown')
        else
            exit(StatesText);
    end;
    local procedure ConvertToStateCode(InputState: Text[30]): Text[30]begin
        // Convert common state names/variations to two-letter codes
        case UpperCase(InputState)of 'ALABAMA', 'AL': exit('AL');
        'ALASKA', 'AK': exit('AK');
        'ARIZONA', 'AZ': exit('AZ');
        'ARKANSAS', 'AR': exit('AR');
        'CALIFORNIA', 'CA': exit('CA');
        'COLORADO', 'CO': exit('CO');
        'CONNECTICUT', 'CT': exit('CT');
        'DELAWARE', 'DE': exit('DE');
        'FLORIDA', 'FL': exit('FL');
        'GEORGIA', 'GA': exit('GA');
        'HAWAII', 'HI': exit('HI');
        'IDAHO', 'ID': exit('ID');
        'ILLINOIS', 'IL': exit('IL');
        'INDIANA', 'IN': exit('IN');
        'IOWA', 'IA': exit('IA');
        'KANSAS', 'KS': exit('KS');
        'KENTUCKY', 'KY': exit('KY');
        'LOUISIANA', 'LA': exit('LA');
        'MAINE', 'ME': exit('ME');
        'MARYLAND', 'MD': exit('MD');
        'MASSACHUSETTS', 'MA': exit('MA');
        'MICHIGAN', 'MI': exit('MI');
        'MINNESOTA', 'MN': exit('MN');
        'MISSISSIPPI', 'MS': exit('MS');
        'MISSOURI', 'MO': exit('MO');
        'MONTANA', 'MT': exit('MT');
        'NEBRASKA', 'NE': exit('NE');
        'NEVADA', 'NV': exit('NV');
        'NEW HAMPSHIRE', 'NH': exit('NH');
        'NEW JERSEY', 'NJ': exit('NJ');
        'NEW MEXICO', 'NM': exit('NM');
        'NEW YORK', 'NY': exit('NY');
        'NORTH CAROLINA', 'NC': exit('NC');
        'NORTH DAKOTA', 'ND': exit('ND');
        'OHIO', 'OH': exit('OH');
        'OKLAHOMA', 'OK': exit('OK');
        'OREGON', 'OR': exit('OR');
        'PENNSYLVANIA', 'PA': exit('PA');
        'RHODE ISLAND', 'RI': exit('RI');
        'SOUTH CAROLINA', 'SC': exit('SC');
        'SOUTH DAKOTA', 'SD': exit('SD');
        'TENNESSEE', 'TN': exit('TN');
        'TEXAS', 'TX': exit('TX');
        'UTAH', 'UT': exit('UT');
        'VERMONT', 'VT': exit('VT');
        'VIRGINIA', 'VA': exit('VA');
        'WASHINGTON', 'WA': exit('WA');
        'WEST VIRGINIA', 'WV': exit('WV');
        'WISCONSIN', 'WI': exit('WI');
        'WYOMING', 'WY': exit('WY');
        'DISTRICT OF COLUMBIA', 'DC': exit('DC');
        'PUERTO RICO', 'PR': exit('PR');
        else // If no match found, return the input as-is (might be a valid code already)
            if StrLen(InputState) = 2 then exit(UpperCase(InputState))
            else
                exit('Unknown');
        end;
    end;
    local procedure IsStateInFilter(StateToCheck: Text[250]; StateFilterList: Text): Boolean var
        FilterStates: List of[Text];
        CustomerStates: List of[Text];
        FilterStateItem: Text;
        CustomerStateItem: Text;
        I, J: Integer;
    begin
        // Split the comma-separated filter states into a list
        FilterStates:=StateFilterList.Split(',');
        // Split the comma-separated customer states into a list
        CustomerStates:=StateToCheck.Split(',');
        // Check if any customer state matches any filter state
        for I:=1 to CustomerStates.Count do begin
            CustomerStateItem:=CustomerStates.Get(I).Trim();
            for J:=1 to FilterStates.Count do begin
                FilterStateItem:=FilterStates.Get(J).Trim();
                // Convert both states to standard two-letter codes for comparison
                if UpperCase(ConvertToStateCode(FilterStateItem)) = UpperCase(ConvertToStateCode(CustomerStateItem))then exit(true);
            end;
        end;
        exit(false);
    end;
    local procedure GetPrimaryState(): Text[30]var
        StatesList: List of[Text];
    begin
        // Split the customer states and return the first one (primary state)
        if CustomerState <> '' then begin
            StatesList:=CustomerState.Split(',');
            if StatesList.Count > 0 then exit(StatesList.Get(1).Trim());
        end;
        exit('Unknown');
    end;
    local procedure CalculateCustomerRevenue()
    var
        CustLedgEntry: Record "Cust. Ledger Entry";
        DetailedCustLedgEntry: Record "Detailed Cust. Ledg. Entry";
    begin
        Clear(TotalRevenue);
        Clear(TotalRevenueExclTax);
        Clear(TotalTaxAmount);
        Clear(InvoiceCount);
        CustLedgEntry.Reset();
        CustLedgEntry.SetRange("Customer No.", Customer."No.");
        CustLedgEntry.SetFilter("Document Type", '%1|%2', CustLedgEntry."Document Type"::Invoice, CustLedgEntry."Document Type"::"Credit Memo");
        if StartDate <> 0D then CustLedgEntry.SetRange("Posting Date", StartDate, EndDate);
        if CustLedgEntry.FindSet()then repeat // Calculate basic revenue amounts - use absolute value to ensure positive revenue
                if CustLedgEntry."Document Type" = CustLedgEntry."Document Type"::Invoice then TotalRevenue+=Abs(CustLedgEntry."Amount (LCY)")
                else
                    TotalRevenue-=Abs(CustLedgEntry."Amount (LCY)"); // Subtract credit memos
                InvoiceCount+=1;
            until CustLedgEntry.Next() = 0;
        // For now, set tax amount to 0 and revenue excl tax equals total revenue
        TotalTaxAmount:=0;
        TotalRevenueExclTax:=TotalRevenue;
    end;
    local procedure GetTaxExemptInfo()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        Clear(HasTaxExemptCert);
        Clear(TaxExemptCertNo);
        Clear(TaxExemptStatus);
        Clear(TaxExemptExpiration);
        // Check customer-level certificates first
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Customer No.", Customer."No.");
        TaxExemptCert.SetFilter(Status, '<>%1', TaxExemptCert.Status::Rejected);
        if not IncludeExpiredCerts then TaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        if TaxExemptCert.FindFirst()then begin
            HasTaxExemptCert:=true;
            TaxExemptCertNo:=TaxExemptCert."Certificate No.";
            TaxExemptStatus:=Format(TaxExemptCert.Status);
            TaxExemptExpiration:=TaxExemptCert."Expiration Date";
            exit;
        end;
        // Check ship-to certificates if no customer-level certificate
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetRange("Customer No.", Customer."No.");
        ShipToTaxExemptCert.SetFilter(Status, '<>%1', ShipToTaxExemptCert.Status::Rejected);
        if not IncludeExpiredCerts then ShipToTaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        if ShipToTaxExemptCert.FindFirst()then begin
            HasTaxExemptCert:=true;
            TaxExemptCertNo:=ShipToTaxExemptCert."Certificate No." + ' (Ship-to: ' + ShipToTaxExemptCert."Ship-to Code" + ')';
            TaxExemptStatus:=Format(ShipToTaxExemptCert.Status);
            TaxExemptExpiration:=ShipToTaxExemptCert."Expiration Date";
        end;
    end;
}
