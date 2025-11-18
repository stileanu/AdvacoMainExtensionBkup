report 50144 "Ship-toStateTransacAnalysis"
{
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    Caption = 'Ship-to State Transaction Analysis';

    //DefaultRenderingLayout = LayoutName;
    dataset
    {
        dataitem(PostSalesInvoice; "Sales Invoice Header")
        {
            RequestFilterFields = "Posting Date", "Sell-to Customer No.";

            /*
            column(DocumentNo; "No.")
            {
            }
            column(PostingDate; "Posting Date")
            {
            }
            column(CustomerNo; "Sell-to Customer No.")
            {
            }
            column(CustomerName; "Sell-to Customer Name")
            {
            }
            column(ShipToState; ShipToStateCode)
            {
            }
            column(Amount1; "Amount Including VAT")
            {
            }
            column(TransactionType; TransactionType)
            {
            }
            */
            trigger OnAfterGetRecord()
            var
                SalesInvoiceLine: Record "Sales Invoice Line";
                TotalQty: Decimal;
            begin
                // Get ship-to state (2-letter code)
                ShipToStateCode:=CopyStr(PostSalesInvoice."Ship-to County", 1, 2);
                // Calc Flow field for Amount
                CalcFields(Amount, "Amount Including VAT");
                Amount1:=PostSalesInvoice."Amount Including VAT";
            end;
        }
        dataitem(StateSummary; Integer)
        {
            DataItemTableView = sorting(Number)where(Number=const(1));

            column(SummaryHeader;'State Summary')
            {
            }
            trigger OnPreDataItem()
            begin
                // Initialize state arrays with 2-letter codes
                Clear(StateCodes);
                Clear(StateVolumeCount);
                Clear(StateNonVolumeCount);
                Clear(StateVolumeAmount);
                Clear(StateNonVolumeAmount);
                StateCodes[1]:='AL';
                StateCodes[2]:='AK';
                StateCodes[3]:='AZ';
                StateCodes[4]:='AR';
                StateCodes[5]:='CA';
                StateCodes[6]:='CO';
                StateCodes[7]:='CT';
                StateCodes[8]:='DE';
                StateCodes[9]:='FL';
                StateCodes[10]:='GA';
                StateCodes[11]:='HI';
                StateCodes[12]:='ID';
                StateCodes[13]:='IL';
                StateCodes[14]:='IN';
                StateCodes[15]:='IA';
                StateCodes[16]:='KS';
                StateCodes[17]:='KY';
                StateCodes[18]:='LA';
                StateCodes[19]:='ME';
                StateCodes[20]:='MD';
                StateCodes[21]:='MA';
                StateCodes[22]:='MI';
                StateCodes[23]:='MN';
                StateCodes[24]:='MS';
                StateCodes[25]:='MO';
                StateCodes[26]:='MT';
                StateCodes[27]:='NE';
                StateCodes[28]:='NV';
                StateCodes[29]:='NH';
                StateCodes[30]:='NJ';
                StateCodes[31]:='NM';
                StateCodes[32]:='NY';
                StateCodes[33]:='NC';
                StateCodes[34]:='ND';
                StateCodes[35]:='OH';
                StateCodes[36]:='OK';
                StateCodes[37]:='OR';
                StateCodes[38]:='PA';
                StateCodes[39]:='RI';
                StateCodes[40]:='SC';
                StateCodes[41]:='SD';
                StateCodes[42]:='TN';
                StateCodes[43]:='TX';
                StateCodes[44]:='UT';
                StateCodes[45]:='VT';
                StateCodes[46]:='VA';
                StateCodes[47]:='WA';
                StateCodes[48]:='WV';
                StateCodes[49]:='WI';
                StateCodes[50]:='WY';
                StateCodes[51]:='DC';
            end;
        }
        dataitem(StateDetail; Integer)
        {
            DataItemTableView = sorting(Number)where(Number=filter(1..51));

            column(StateCode; CurrentStateCode)
            {
            }
            column(VolumeTransactions; CurrentVolumeCount)
            {
            }
            column(VolumeAmount; CurrentVolumeAmount)
            {
            }
            trigger OnAfterGetRecord()
            var
                SalesInvoiceHeader: Record "Sales Invoice Header";
                SalesInvoiceLine: Record "Sales Invoice Line";
                GetFiltersRec: Text;
            begin
                CurrentStateCode:=StateCodes[Number];
                CurrentVolumeCount:=0;
                CurrentVolumeAmount:=0;
                // Filter sales invoices by state code (first 2 characters)
                SalesInvoiceHeader.CopyFilters(PostSalesInvoice);
                SalesInvoiceHeader.SetFilter("Ship-to County", CurrentStateCode + '*');
                GetFiltersRec:=SalesInvoiceHeader.GetFilters();
                if SalesInvoiceHeader.FindSet()then repeat SalesInvoiceHeader.CalcFields(Amount, "Amount Including VAT");
                        Amount1:=SalesInvoiceHeader."Amount Including VAT";
                        CurrentVolumeCount+=1;
                        CurrentVolumeAmount+=Amount1;
                    until SalesInvoiceHeader.Next() = 0;
            end;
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

                    field(VolumeThresholdField; VolumeThreshold)
                    {
                        ApplicationArea = All;
                        Caption = 'Volume Threshold';
                        ToolTip = 'Minimum quantity to be considered a volume transaction';
                    }
                }
            }
        }
        trigger OnOpenPage()
        begin
            VolumeThreshold:=-1.0; // Default threshold
        end;
    }
    /*
    rendering
    {
        layout(LayoutName)
        {
            Type = Excel;
            LayoutFile = 'ShipToStateAnalysis.xlsx';
        }
    }
    */
    var ShipToStateCode: Code[2];
    Amount1: Decimal;
    TransactionType: Text[20];
    VolumeThreshold: Decimal;
    StateCodes: array[51]of Code[2];
    StateVolumeCount: array[51]of Integer;
    StateNonVolumeCount: array[51]of Integer;
    StateVolumeAmount: array[51]of Decimal;
    StateNonVolumeAmount: array[51]of Decimal;
    CurrentStateCode: Code[2];
    CurrentVolumeCount: Integer;
    CurrentNonVolumeCount: Integer;
    CurrentVolumeAmount: Decimal;
    CurrentNonVolumeAmount: Decimal;
}
