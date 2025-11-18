report 61011 "Advaco Revenue by Customer"
{
    ApplicationArea = All;
    Caption = 'Advaco Revenue by Customer';
    UsageCategory = ReportsAndAnalysis;
    DefaultLayout = RDLC;
    RDLCLayout = './Reports/61011_RevenueByCustomerByState.rdl';

    dataset
    {
        dataitem("Sales Invoice Header"; "Sales Invoice Header")
        {
            RequestFilterFields = "Posting Date", "Sell-to Customer No.", "Bill-to Customer No.";

            column(CompanyName; CompanyProperty.DisplayName())
            {
            }
            column(ReportTitle; 'Advaco Revenue by Customer Report')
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
            dataitem(StateGroup; "Integer")
            {
                DataItemTableView = sorting(Number);

                column(StateCode; StateCode)
                {
                }
                column(StateName; GetStateName(StateCode))
                {
                }
                column(StateTotal; StateTotal)
                {
                }
                column(StateTotalExclTax; StateTotalExclTax)
                {
                }
                column(StateTaxAmount; StateTaxAmount)
                {
                }
                column(StateInvoiceCount; StateInvoiceCount)
                {
                }
                column(StateCustomerCount; StateCustomerCount)
                {
                }
                dataitem(CustomerGroup; "Integer")
                {
                    DataItemTableView = sorting(Number);

                    column(CustomerNo; CustomerNo)
                    {
                    }
                    column(CustomerName; CustomerName)
                    {
                    }
                    column(CustomerCity; CustomerCity)
                    {
                    }
                    column(CustomerTotal; CustomerTotal)
                    {
                    }
                    column(CustomerTotalExclTax; CustomerTotalExclTax)
                    {
                    }
                    column(CustomerTaxAmount; CustomerTaxAmount)
                    {
                    }
                    column(CustomerInvoiceCount; CustomerInvoiceCount)
                    {
                    }
                    column(CustomerHasTaxExemptCert; CustomerHasTaxExemptCert)
                    {
                    }
                    column(CustomerTaxExemptCertNo; CustomerTaxExemptCertNo)
                    {
                    }
                    column(CustomerTaxExemptStatus; CustomerTaxExemptStatus)
                    {
                    }
                    column(CustomerTaxExemptExpiration; CustomerTaxExemptExpiration)
                    {
                    }
                    column(CustomerTaxExemptType; CustomerTaxExemptType)
                    {
                    }
                    column(CustomerTaxExemptAuthority; CustomerTaxExemptAuthority)
                    {
                    }
                    column(CustomerTaxLiable; CustomerTaxLiable)
                    {
                    }
                    column(CustomerSalesperson; CustomerSalesperson)
                    {
                    }
                    column(CustomerRep; CustomerRep)
                    {
                    }
                    dataitem(CustomerDetail; "Sales Invoice Header")
                    {
                        column(DetailInvoiceNo; "No.")
                        {
                        }
                        column(DetailInvoiceDate; "Posting Date")
                        {
                        }
                        column(DetailInvoiceAmount; Amount)
                        {
                        }
                        column(DetailInvoiceAmountIncludingVAT; "Amount Including VAT")
                        {
                        }
                        column(DetailTaxAmount; "Amount Including VAT" - Amount)
                        {
                        }
                        column(DetailSalespersonCode; "Salesperson Code")
                        {
                        }
                        column(DetailRep; Rep)
                        {
                        }
                        column(DetailTaxLiable; "Tax Liable")
                        {
                        }
                        column(DetailTaxExemptionNo; "Tax Exemption No.")
                        {
                        }
                        column(DetailWorkOrderNo; "Order No.")
                        {
                        }
                        column(DetailCustomerPONo; "Your Reference")
                        {
                        }
                        column(DetailShipToCode; "Ship-to Code")
                        {
                        }
                        column(DetailShipToName; "Ship-to Name")
                        {
                        }
                        column(DetailShipToCity; "Ship-to City")
                        {
                        }
                        column(DetailShipToCounty; "Ship-to County")
                        {
                        }
                        trigger OnPreDataItem()
                        begin
                            SetRange("Posting Date", StartDate, EndDate);
                            // Apply tax exempt filter
                            case TaxExemptFilter of
                                TaxExemptFilter::"Tax Exempt Only":
                                    SetRange("Tax Liable", false);
                                TaxExemptFilter::"Taxable Only":
                                    SetRange("Tax Liable", true);
                                TaxExemptFilter::All:
                                    SetRange("Tax Liable"); // Clear filter
                            end;
                            // Set filters for current county and customer
                            SetRange("Bill-to County", StateCode);
                            SetRange("Bill-to Customer No.", CustomerNo);
                        end;

                        trigger OnAfterGetRecord()
                        begin
                            if ShouldIncludeRecord() then begin
                                CustomerTotal += Amount;
                                CustomerTotalExclTax += Amount;
                                CustomerTaxAmount += ("Amount Including VAT" - Amount);
                                CustomerInvoiceCount += 1;
                            end
                            else
                                CurrReport.Skip();
                        end;
                    }
                    trigger OnPreDataItem()
                    begin
                        Clear(CustomerList);
                        PopulateCustomerListForState();
                        SetRange(Number, 1, CustomerList.Count);
                    end;

                    trigger OnAfterGetRecord()
                    begin
                        if CustomerList.Count >= Number then begin
                            CustomerNo := CustomerList.Get(Number);
                            // Reset customer totals
                            Clear(CustomerTotal);
                            Clear(CustomerTotalExclTax);
                            Clear(CustomerTaxAmount);
                            Clear(CustomerInvoiceCount);
                            // Get customer information
                            GetCustomerInfo();
                            GetCustomerTaxExemptInfo();
                        end
                        else
                            CurrReport.Break();
                    end;

                    trigger OnPostDataItem()
                    begin
                        // Add to state totals
                        StateTotal += CustomerTotal;
                        StateTotalExclTax += CustomerTotalExclTax;
                        StateTaxAmount += CustomerTaxAmount;
                        StateInvoiceCount += CustomerInvoiceCount;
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
                        Clear(StateTotal);
                        Clear(StateTotalExclTax);
                        Clear(StateTaxAmount);
                        Clear(StateInvoiceCount);
                        // Count unique customers in this state
                        CountCustomersInState();
                    end
                    else
                        CurrReport.Break();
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
                        ToolTip = 'Specifies the start date for the revenue period.';
                    }
                    field(EndDateField; EndDate)
                    {
                        ApplicationArea = All;
                        Caption = 'End Date';
                        ToolTip = 'Specifies the end date for the revenue period.';
                    }
                    field(TaxExemptFilterField; TaxExemptFilter)
                    {
                        ApplicationArea = All;
                        Caption = 'Tax Exempt Filter';
                        ToolTip = 'Filter by tax exempt status: All records, Tax Exempt Only, Taxable Only, or With Tax Exempt Certificates.';
                    }
                    field(IncludeExpiredCertsField; IncludeExpiredCerts)
                    {
                        ApplicationArea = All;
                        Caption = 'Include Expired Certificates';
                        ToolTip = 'Include customers with expired tax exempt certificates.';
                    }
                    field(ShowDetailLinesField; ShowDetailLines)
                    {
                        ApplicationArea = All;
                        Caption = 'Show Detail Lines';
                        ToolTip = 'Show individual invoice lines for each customer.';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            if StartDate = 0D then StartDate := CalcDate('-1Y', Today);
            if EndDate = 0D then EndDate := Today;
            ShowDetailLines := true;
        end;
    }
    var
        StartDate: Date;
        EndDate: Date;
        TaxExemptFilter: Enum "Tax Exempt Filter Option";
        IncludeExpiredCerts: Boolean;
        ShowDetailLines: Boolean;
        FilterDescription: Text[250];
        StateList: List of [Text[30]];
        CustomerList: List of [Code[20]];
        StateCode: Text[30];
        CustomerNo: Code[20];
        CustomerName: Text[100];
        CustomerCity: Text[30];
        CustomerSalesperson: Code[20];
        CustomerRep: Code[10];
        CustomerTaxLiable: Boolean;
        StateTotal: Decimal;
        StateTotalExclTax: Decimal;
        StateTaxAmount: Decimal;
        StateInvoiceCount: Integer;
        StateCustomerCount: Integer;
        CustomerTotal: Decimal;
        CustomerTotalExclTax: Decimal;
        CustomerTaxAmount: Decimal;
        CustomerInvoiceCount: Integer;
        CustomerHasTaxExemptCert: Boolean;
        CustomerTaxExemptCertNo: Code[30];
        CustomerTaxExemptStatus: Text[20];
        CustomerTaxExemptExpiration: Date;
        CustomerTaxExemptType: Text[30];
        CustomerTaxExemptAuthority: Text[100];

    trigger OnPreReport()
    begin
        FilterDescription := "Sales Invoice Header".GetFilters;
        if FilterDescription = '' then FilterDescription := 'No filters applied';
    end;

    local procedure PopulateStateList()
    var
        TempSalesInvoiceHeader: Record "Sales Invoice Header" temporary;
        CurrentState: Text[30];
    begin
        "Sales Invoice Header".Reset();
        "Sales Invoice Header".SetRange("Posting Date", StartDate, EndDate);
        if "Sales Invoice Header".FindSet() then
            repeat
                CurrentState := "Sales Invoice Header"."Bill-to County";
                if (CurrentState <> '') and (not StateList.Contains(CurrentState)) then StateList.Add(CurrentState);
            until "Sales Invoice Header".Next() = 0;
    end;

    local procedure PopulateCustomerListForState()
    var
        TempSalesInvoiceHeader: Record "Sales Invoice Header" temporary;
        CurrentCustomer: Code[20];
    begin
        "Sales Invoice Header".Reset();
        "Sales Invoice Header".SetRange("Posting Date", StartDate, EndDate);
        "Sales Invoice Header".SetRange("Bill-to County", StateCode);
        if "Sales Invoice Header".FindSet() then
            repeat
                CurrentCustomer := "Sales Invoice Header"."Bill-to Customer No.";
                if (CurrentCustomer <> '') and (not CustomerList.Contains(CurrentCustomer)) then CustomerList.Add(CurrentCustomer);
            until "Sales Invoice Header".Next() = 0;
    end;

    local procedure CountCustomersInState()
    var
        TempSalesInvoiceHeader: Record "Sales Invoice Header" temporary;
        TempCustomerList: List of [Code[20]];
    begin
        "Sales Invoice Header".Reset();
        "Sales Invoice Header".SetRange("Posting Date", StartDate, EndDate);
        "Sales Invoice Header".SetRange("Bill-to County", StateCode);
        if "Sales Invoice Header".FindSet() then
            repeat
                if not TempCustomerList.Contains("Sales Invoice Header"."Bill-to Customer No.") then TempCustomerList.Add("Sales Invoice Header"."Bill-to Customer No.");
            until "Sales Invoice Header".Next() = 0;
        StateCustomerCount := TempCustomerList.Count;
    end;

    local procedure GetCustomerInfo()
    var
        Customer: Record Customer;
    begin
        Clear(CustomerName);
        Clear(CustomerCity);
        Clear(CustomerSalesperson);
        Clear(CustomerRep);
        Clear(CustomerTaxLiable);
        if Customer.Get(CustomerNo) then begin
            CustomerName := Customer.Name;
            CustomerCity := Customer.City;
            CustomerSalesperson := Customer."Salesperson Code";
            CustomerRep := Customer.Rep;
            CustomerTaxLiable := Customer."Tax Liable";
        end;
    end;

    local procedure GetCustomerTaxExemptInfo()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        ShipToTaxExemptCert: Record "Ship-to Tax Exempt Certificate";
    begin
        Clear(CustomerHasTaxExemptCert);
        Clear(CustomerTaxExemptCertNo);
        Clear(CustomerTaxExemptStatus);
        Clear(CustomerTaxExemptExpiration);
        Clear(CustomerTaxExemptType);
        Clear(CustomerTaxExemptAuthority);
        // Check customer-level certificates first
        TaxExemptCert.Reset();
        TaxExemptCert.SetRange("Customer No.", CustomerNo);
        TaxExemptCert.SetFilter(Status, '<>%1', TaxExemptCert.Status::Rejected);
        if not IncludeExpiredCerts then TaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        if TaxExemptCert.FindFirst() then begin
            CustomerHasTaxExemptCert := true;
            CustomerTaxExemptCertNo := TaxExemptCert."Certificate No.";
            CustomerTaxExemptStatus := Format(TaxExemptCert.Status);
            CustomerTaxExemptExpiration := TaxExemptCert."Expiration Date";
            CustomerTaxExemptType := Format(TaxExemptCert."Exemption Type");
            CustomerTaxExemptAuthority := TaxExemptCert."Authority State";
            exit;
        end;
        // Check ship-to level certificates (any ship-to for this customer)
        ShipToTaxExemptCert.Reset();
        ShipToTaxExemptCert.SetRange("Customer No.", CustomerNo);
        ShipToTaxExemptCert.SetFilter(Status, '<>%1', ShipToTaxExemptCert.Status::Rejected);
        if not IncludeExpiredCerts then ShipToTaxExemptCert.SetFilter("Expiration Date", '>%1|=%2', Today, 0D);
        if ShipToTaxExemptCert.FindFirst() then begin
            CustomerHasTaxExemptCert := true;
            CustomerTaxExemptCertNo := ShipToTaxExemptCert."Certificate No.";
            CustomerTaxExemptStatus := Format(ShipToTaxExemptCert.Status);
            CustomerTaxExemptExpiration := ShipToTaxExemptCert."Expiration Date";
            CustomerTaxExemptType := Format(ShipToTaxExemptCert."Exemption Type");
            CustomerTaxExemptAuthority := ShipToTaxExemptCert."Authority State";
        end;
    end;

    local procedure ShouldIncludeRecord(): Boolean
    begin
        case TaxExemptFilter of
            TaxExemptFilter::"With Tax Exempt Certificates":
                exit(CustomerHasTaxExemptCert);
            TaxExemptFilter::"Without Tax Exempt Certificates":
                exit(not CustomerHasTaxExemptCert);
            else
                exit(true);
        end;
    end;

    local procedure GetTaxExemptFilterText(): Text[50]
    begin
        case TaxExemptFilter of
            TaxExemptFilter::All:
                exit('All Records');
            TaxExemptFilter::"Tax Exempt Only":
                exit('Tax Exempt Only');
            TaxExemptFilter::"Taxable Only":
                exit('Taxable Only');
            TaxExemptFilter::"With Tax Exempt Certificates":
                exit('With Tax Exempt Certificates');
            TaxExemptFilter::"Without Tax Exempt Certificates":
                exit('Without Tax Exempt Certificates');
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
