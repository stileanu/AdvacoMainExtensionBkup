report 50100 "Planning Report"
{
    //ITDEV_001 10/30/22 New Report ver.1.0.0.76
    Caption = 'Item Planning & Trends';
    UsageCategory = ReportsAndAnalysis;
    ApplicationArea = All;
    DefaultLayout = RDLC;
    RDLCLayout = 'Reports\50100_PlanningReport.rdl';

    //DefaultRenderingLayout = LayoutName;
    dataset
    {
        dataitem("ItemTotal"; "Item")
        {
            DataItemTableView = where(Class=filter('ITEM'));

            //RequestFilterFields = 
            column(txtReportTitleLbl; txtReportTitleLbl)
            {
            }
            column(txtFiltersLbl; txtFiltersMsg)
            {
            }
            column(txtItemNoLbl; txtItemNoLbl)
            {
            }
            column(txtAlternatePartsLbl; txtAlternatePartsLbl)
            {
            }
            column(txtItemDescriptionLbl; txtItemDescriptionLbl)
            {
            }
            column(txtQtyOnOpenOrdersLbl; txtQtyOnOpenOrdersLbl)
            {
            }
            column(txtQtyAvailableLbl; txtQtyAvailableLbl)
            {
            }
            column(txtUsageQtyLbl; txtUsageQtyLbl)
            {
            }
            column(txtUsagePrevYearLbl; txtUsagePrevYearLbl)
            {
            }
            column(ParentNo_; codeParentNo_)
            {
            }
            column(Child_PartNo_; txtChildPartNo_)
            {
            }
            column(ItemDescription; txtParentName)
            {
            }
            column(OpenPurch_OrderQty; decOpenOrderQty)
            {
            DecimalPlaces = 2: 5;
            }
            column(QtyAvailable; decQtyAvalable)
            {
            DecimalPlaces = 2: 5;
            }
            column(Usage; decUsageQty)
            {
            DecimalPlaces = 2: 5;
            }
            column(PrevYearUsage; decPre_YearUsage)
            {
            DecimalPlaces = 2: 5;
            }
            trigger OnAfterGetRecord()
            begin
                if(ItemTotal.codeParentProdRep <> '') and not boolListChildSep then CurrReport.Skip();
                // Initialize Qty.
                txtChildPartNo_:='';
                decOpenOrderQty:=0;
                decQtyAvalable:=0;
                decUsageQty:=0;
                decPre_YearUsage:=0;
                // Set Item info
                codeParentNo_:=ItemTotal."No.";
                txtParentName:=ItemTotal.Description;
                txtChildPartNo_:='';
                Clear(Item1);
                Item1.Reset();
                if not Item1.Get(ItemTotal."No.")then CurrReport.Skip();
                Item1.SetFilter("Location Filter", '%1|%2', 'MAIN', 'COMMITTED');
                Item1.CalcFields("Qty. on Purchase Orders", Inventory, "Reserved Qty. on Inventory");
                decOpenOrderQty:=Item1."Qty. on Purchase Orders";
                decQtyAvalable:=(Item1.Inventory - Item1."Reserved Qty. on Inventory");
                // Calculate Sales this year and last year
                // This Year
                //InitialDate := CalcDate('CY-1Y+1D', Today);
                //EndDate := Today; // will be the filter
                //ItemTotal.SetRange("Date Filter", InitialDate, EndDate);
                Item1.SetRange("Date Filter", InitialFilterDate, EndFilterDate);
                // added assembly qty.
                /// ver. 1.0.0.90 start
                 //Item1.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)");
                Item1.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)", "Aseembly C. (Qty.)");
                //decUsageQty := Item1."Sales (Qty.)" + Item1."Negative Adjmt. (Qty.)";
                decUsageQty:=Item1."Sales (Qty.)" + Item1."Negative Adjmt. (Qty.)" + Item1."Aseembly C. (Qty.)";
                /// ver. 1.0.0.90 end
                 // Last year
                InitialDate:=CalcDate('-1Y', InitialFilterDate);
                EndDate:=CalcDate('CY-1Y', EndFilterDate);
                Item1.SetRange("Date Filter", InitialDate, EndDate);
                /// ver. 1.0.0.90 start
                 // added assembly qty.
                //Item1.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)");
                Item1.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)", "Aseembly C. (Qty.)");
                //decPre_YearUsage := Item1."Sales (Qty.)" + Item1."Negative Adjmt. (Qty.)";
                decPre_YearUsage:=Item1."Sales (Qty.)" + Item1."Negative Adjmt. (Qty.)" + Item1."Aseembly C. (Qty.)";
                /// ver. 1.0.0.90 end
                 // Get children numbers
                Item3.Reset();
                Item3.SetRange(codeParentProdRep, ItemTotal."No.");
                if Item3.FindFirst()then begin
                    repeat Item2.Reset();
                        Item2.Get(Item3."No.");
                        Item2.SetFilter("Location Filter", '%1|%2', 'MAIN', 'COMMITTED');
                        Item2.CalcFields("Qty. on Purchase Orders", Inventory, "Reserved Qty. on Inventory");
                        if txtChildPartNo_ <> '' then txtChildPartNo_+=' + ';
                        txtChildPartNo_+=Item2."No.";
                        decOpenOrderQty+=Item2."Qty. on Purchase Orders";
                        decQtyAvalable+=(Item2.Inventory - Item2."Reserved Qty. on Inventory");
                        // Calculate Sales this year and last year
                        // This Year
                        InitialDate:=CalcDate('CY-1Y+1D', Today);
                        EndDate:=Today; // will be the filter
                        Item2.SetRange("Date Filter", InitialDate, EndDate);
                        /// ver. 1.0.0.90 start
                         //Item2.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)");
                        Item2.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)", "Aseembly C. (Qty.)");
                        //decUsageQty += (Item2."Sales (Qty.)" + Item2."Negative Adjmt. (Qty.)");
                        decUsageQty+=(Item2."Sales (Qty.)" + Item2."Negative Adjmt. (Qty.)" + Item2."Aseembly C. (Qty.)");
                        /// ver. 1.0.0.90 end
                         // Last year
                        InitialDate:=CalcDate('-1Y', InitialDate);
                        EndDate:=CalcDate('CY-1Y', EndDate);
                        Item2.SetRange("Date Filter", InitialDate, EndDate);
                        /// ver. 1.0.0.90 start
                         //Item2.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)");
                        Item2.CalcFields("Sales (Qty.)", "Negative Adjmt. (Qty.)", "Aseembly C. (Qty.)");
                        //decPre_YearUsage += (Item2."Sales (Qty.)" + Item2."Negative Adjmt. (Qty.)");
                        decPre_YearUsage+=(Item2."Sales (Qty.)" + Item2."Negative Adjmt. (Qty.)" + Item2."Aseembly C. (Qty.)");
                    /// ver. 1.0.0.90 start
                    until Item3.Next() = 0;
                end;
            end;
        }
    }
    requestpage
    {
        layout
        {
            area(Content)
            {
                group(Filters)
                {
                    field(Item; codeItemFilter)
                    {
                        ApplicationArea = All;
                    }
                    field("Date Filter"; dateDateFilter)
                    {
                        ApplicationArea = All;
                    }
                }
            }
        }
        actions
        {
        /*
            area(processing)
            {
                action(ActionName)
                {
                    ApplicationArea = All;

                }
            }
            */
        }
        trigger OnClosePage()
        begin
            ItemTotal.SetFilter("No.", codeItemFilter);
            if dateDateFilter = '' then dateDateFilter:='1/1..T'
            else if StrPos(dateDateFilter, '..') = 0 then dateDateFilter:='1/1..' + dateDateFilter;
            ItemTotal.SetFilter("Date Filter", dateDateFilter);
            InitialFilterDate:=ItemTotal.GetRangeMin("Date Filter");
            EndFilterDate:=ItemTotal.GetRangeMax("Date Filter");
            if InitialFilterDate = 0D then InitialFilterDate:=CalcDate('CY-1Y+1D', Today);
            if EndFilterDate = 0D then EndFilterDate:=Today;
            txtFiltersMsg:='Filters: ' + ItemTotal.GetFilters;
        end;
    }
    /*
    rendering
    {
        layout(LayoutName)
        {
            Type = RDLC;
            LayoutFile = 'mylayout.rdl';
        }
    }
    */
    trigger OnPreReport()
    begin
        txtChildPartNo_:='';
        decOpenOrderQty:=0;
        decUsageQty:=0;
        decPre_YearUsage:=0;
        decQtyAvalable:=0;
        boolListChildSep:=false;
    end;
    var Item1: Record Item;
    Item2: Record Item;
    Item3: Record Item;
    codeParentNo_: Code[20];
    txtParentName: Text[100];
    txtChildPartNo_: Text[1020];
    decOpenOrderQty: Decimal;
    decQtyAvalable: Decimal;
    decUsageQty: Decimal;
    decPre_YearUsage: Decimal;
    codeItemFilter: Text;
    dateDateFilter: Text;
    boolListChildSep: Boolean;
    InitialDate: Date;
    EndDate: Date;
    InitialFilterDate: Date;
    EndFilterDate: Date;
    // Report labels
    txtReportTitleLbl: Label 'Item Planning & Trends';
    txtFiltersMsg: Text;
    txtItemNoLbl: Label 'Item Number';
    txtAlternatePartsLbl: Label 'Alt Part Number(s)';
    txtItemDescriptionLbl: Label 'Item Description';
    txtQtyOnOpenOrdersLbl: Label 'Open Purchase Order Qty';
    txtQtyAvailableLbl: Label 'Quantity Available';
    txtUsageQtyLbl: Label 'Usage';
    txtUsagePrevYearLbl: Label 'Previous Year Usage';
    local procedure InitializeLine();
    begin
    end;
}
