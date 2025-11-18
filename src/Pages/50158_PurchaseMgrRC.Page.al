page 50158 PurchaseMgrRC
{
    Caption = 'Purchase Manager', Comment = '{Dependency=Match,"ProfileDescription_PURCASEMANAGER"}';
    PageType = RoleCenter;

    layout
    {
        area(RoleCenter)
        {
            part(Control104; "Headline RC Order Processor")
            {
                Visible = false;
                ApplicationArea = Basic, Suite;
            }
        }
    }
    actions
    {
        area(Sections)
        {
            group(Action50000)
            {
                Caption = 'Work Orders';
                Image = RegisteredDocs;
                ToolTip = 'Vew or edit detailed information for the Work Orders in the system.';

                action(Action50001)
                {
                    ApplicationArea = All;
                    Caption = 'Work Order Master';
                    Image = OrderList;
                    RunObject = page "Work Order Master List";
                    ToolTip = 'View the list of Work Orders';
                }
                action(SepcialInquiry)
                {
                    ApplicationArea = All;
                    Caption = 'Special Inquiry';
                    Image = ViewDetails;
                    RunObject = page "Work Order Detail List";
                    ToolTip = 'View the lst of all details.';
                }
                action(Action50002)
                {
                    ApplicationArea = All;
                    Caption = 'Step Entry';
                    Image = StepInto;
                    RunObject = codeunit "Step Entry";
                    ToolTip = 'Enters data for current step and advances Work Order to next step.';
                }
                action(Action50003)
                {
                    ApplicationArea = All;
                    Caption = 'Quote Entry';
                    Image = Quote;
                    RunObject = codeunit "Quote Entry";
                    ToolTip = 'Enters data for current Work Order Quote step.';
                }
                action(Action50004)
                {
                    ApplicationArea = All;
                    Caption = 'Back Order Entry';
                    Image = OrderTracking;
                    RunObject = codeunit "Back Order Entry";
                    ToolTip = 'Enters data for current Work Order to put it in Back Order status.';
                }
                action(Action50005)
                {
                    ApplicationArea = All;
                    Caption = 'Parts Adjustment';
                    Image = PriceAdjustment;
                    RunObject = codeunit "Parts Adjustment";
                    ToolTip = 'Enters data to adjust parts list for current Work Order.';
                }
                action(Action50006)
                {
                    ApplicationArea = All;
                    Caption = 'Build Ahead';
                    Image = OrderPromising;
                    RunObject = codeunit "Build Ahead";
                    ToolTip = 'Enters data to put current Work Order in Build Ahead status.';
                }
                action(Action50007)
                {
                    ApplicationArea = All;
                    Caption = 'BA Quote Modify';
                    Image = NewSalesQuote;
                    RunObject = codeunit "Quote Modify";
                    ToolTip = 'Enters data to modify the quote step for current Work Order.';
                }
                action(Action50008)
                {
                    ApplicationArea = All;
                    Caption = 'Pump Module';
                    Image = BOMVersions;
                    RunObject = codeunit PumpModule;
                    ToolTip = 'Enters data to modify the quote step for current Work Order.';
                }
                action(DeleteWOD)
                {
                    ApplicationArea = All;
                    Caption = 'Delete Work Order';
                    Image = Delete;
                    RunObject = codeunit DeleteWODData;
                    ToolTip = 'Deletes a Work Order Detail.';
                }
            }
            group("Group")
            {
                Caption = 'Purchasing';

                action("Vendors")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Vendors';
                    RunObject = page "Vendor List";
                }
                action("Contacts")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Contacts';
                    RunObject = page "Contact List";
                }
                action("Quotes")
                {
                    ApplicationArea = Suite;
                    Caption = 'Purchase Quotes';
                    RunObject = page "Purchase Quotes";
                }
                action("Orders")
                {
                    ApplicationArea = Suite;
                    Caption = 'Purchase Orders';
                    RunObject = page "Purchase Order List";
                }
                action("Blanket Orders")
                {
                    ApplicationArea = Suite;
                    Caption = 'Blanket Purchase Orders';
                    RunObject = page "Blanket Purchase Orders";
                }
                action("Return Orders")
                {
                    ApplicationArea = PurchReturnOrder;
                    Caption = 'Purchase Return Orders';
                    RunObject = page "Purchase Return Order List";
                }
                action("Transfer Orders")
                {
                    ApplicationArea = Location;
                    Caption = 'Transfer Orders';
                    RunObject = page "Transfer Orders";
                }
                action("Invoices")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Purchase Invoices';
                    RunObject = page "Purchase Invoices";
                }
                action("Credit Memos")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Purchase Credit Memos';
                    RunObject = page "Purchase Credit Memos";
                }
                action(InspectDefectReport)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Inspect Defect Report';
                    RunObject = page "IDR Header";
                }
                action("Certificates of Supply")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Certificates of Supply';
                    RunObject = page "Certificates of Supply";
                }
                action("Subcontracting Worksheet")
                {
                    ApplicationArea = Manufacturing;
                    Caption = 'Subcontracting Worksheets';
                    RunObject = page "Subcontracting Worksheet";
                }
                action("Purchase Journals")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Purchase Journals';
                    RunObject = page "Purchase Journal";
                }
                action(DailyPartsExport)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Daily Parts Export';
                    RunObject = page "Daily Parts Export";
                }
                group(ItemBOM)
                {
                    Caption = 'BOM Items';

                    action("Production BOM")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Bill of Materials';
                        RunObject = page "Production BOM List";
                    //AccessByPermission = tabledata 5405 = R;
                    }
                    group("BOMRepGroup1")
                    {
                        Caption = 'BOM Reports';

                        action("Quantity Explosion of BOM")
                        {
                            ApplicationArea = Manufacturing;
                            Caption = 'Quantity Explosion of BOM';
                            RunObject = report "Quantity Explosion of BOM";
                        //AccessByPermission = tabledata 5405 = R;
                        }
                        action("Where-Used (Top Level)")
                        {
                            ApplicationArea = Manufacturing;
                            Caption = 'Where-Used (Top Level)';
                            RunObject = report "Where-Used (Top Level)";
                        //AccessByPermission = tabledata 5405 = R;
                        }
                        action("Routing Sheet")
                        {
                            ApplicationArea = Manufacturing;
                            Caption = 'Routing Sheet';
                            RunObject = report "Routing Sheet";
                        }
                        action("Compare List")
                        {
                            ApplicationArea = Manufacturing;
                            Caption = 'Item BOM Compare List';
                            RunObject = report "Compare List";
                        }
                    }
                }
                group(Misc50190)
                {
                    Caption = 'Miscelaneous';

                    action("Resource")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resources';
                        RunObject = page "Resource List";
                    }
                    action("ItemsMbr")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Items';
                        RunObject = page "Item List";
                    }
                    action("AddItem")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Add Item';
                        RunObject = page "Item Add";
                    }
                }
                group("Group1")
                {
                    Caption = 'Budgets & Analysis';

                    action("Purchase Budgets")
                    {
                        ApplicationArea = PurchaseBudget;
                        Caption = 'Purchase Budgets';
                        RunObject = page "Budget Names Purchase";
                    }
                    action("Purchase Analysis Reports")
                    {
                        ApplicationArea = PurchaseAnalysis;
                        Caption = 'Purchase Analysis Reports';
                        RunObject = page "Analysis Report Purchase";
                    }
                    action("Analysis by Dimensions")
                    {
                        ApplicationArea = Dimensions, PurchaseAnalysis;
                        Caption = 'Purchase Analysis by Dimensions';
                        RunObject = page "Analysis View List Purchase";
                    }
                    action("Item Dimensions - Detail")
                    {
                        ApplicationArea = Dimensions;
                        Caption = 'Item Dimensions - Detail';
                        RunObject = report "Item Dimensions - Detail";
                    }
                    action("Item Dimensions - Total")
                    {
                        ApplicationArea = Dimensions;
                        Caption = 'Item Dimensions - Total';
                        RunObject = report "Item Dimensions - Total";
                    }
                }
                group("Group2")
                {
                    Caption = 'Registers/Entries';

                    action("Purchase Quote Archives")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Quote Archives';
                        RunObject = page "Purchase Quote Archives";
                    }
                    action("Purchase Order Archives")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Order Archives';
                        RunObject = page "Purchase Order Archives";
                    }
                    action("Posted Purchase Invoices")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Posted Purchase Invoices';
                        RunObject = page "Posted Purchase Invoices";
                    }
                    action("Posted Return Shipments")
                    {
                        ApplicationArea = PurchReturnOrder;
                        Caption = 'Posted Purchase Return Shipments';
                        RunObject = page "Posted Return Shipments";
                    }
                    action("Posted Credit Memos")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Posted Purchase Credit Memos';
                        RunObject = page "Posted Purchase Credit Memos";
                    }
                    action("Posted Purchase Receipts")
                    {
                        ApplicationArea = Suite;
                        Caption = 'Posted Purchase Receipts';
                        RunObject = page "Posted Purchase Receipts";
                    }
                    action("G/L Registers")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'G/L Registers';
                        RunObject = page "G/L Registers";
                    }
                    action("Item Tracing")
                    {
                        ApplicationArea = ItemTracking;
                        Caption = 'Item Tracing';
                        RunObject = page "Item Tracing";
                    }
                    action("Purchase Return Order Archives")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Purchase Return Order Archives';
                        RunObject = page "Purchase Return List Archive";
                    }
                    action("Vendor Ledger Entries")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Vendor Ledger Entries';
                        RunObject = page "Vendor Ledger Entries";
                    }
                    action("Detailed Cust. Ledg. Entries")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Detailed Vendor Ledger Entries';
                        RunObject = page "Detailed Vendor Ledg. Entries";
                    }
                    action("Value Entries")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Value Entries';
                        RunObject = page "Value Entries";
                    }
                }
                group("Group3")
                {
                    Caption = 'Reports';

                    action("Inventory Purchase Orders")
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Advice';
                        RunObject = Report "Purchase Advice";
                    }
                    action("Inventory - Transaction Detail")
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Transaction Detail';
                        RunObject = Report "Item Transaction Detail";
                    }
                    action("Inventory - Reorders")
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Reorders';
                        RunObject = report "Inventory - Reorders";
                    }
                    action("Issue History")
                    {
                        Caption = 'Issue History';
                        ApplicationArea = All;
                        RunObject = report "Issue History";
                    }
                    action("Item/Vendor Catalog")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item/Vendor Catalog';
                        RunObject = Report "Item/Vendor Catalog";
                    }
                    action("Vendor - Summary Aging")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Aged Accounts Payable';
                        RunObject = Report "Aged Accounts Payable NA";
                    }
                    action("Vendor/Item Purchases")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Vendor Purchases by Item';
                        RunObject = Report "Vendor Purchases by Item";
                    }
                    action("List Price Sheet")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'List Price Sheet';
                        RunObject = Report "List Price Sheet v16";
                    }
                    action("Item Charges - Specification")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Charges - Specification';
                        RunObject = report "Item Charges - Specification";
                    }
                    action("Inventory - Vendor Purchases")
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory - Vendor Purchases';
                        RunObject = Report "Vendor Purchases by Item";
                    }
                    action("Item Substitutions")
                    {
                        ApplicationArea = Suite;
                        Caption = 'Item Substitutions';
                        RunObject = report "Item Substitutions";
                    }
                    action("Inventory Purchase Orders1")
                    {
                        ApplicationArea = Suite, Basic;
                        Caption = 'Purchase Advice';
                        RunObject = Report "Purchase Advice";
                    }
                    action("Purchase Order Status")
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Order Status';
                        RunObject = Report "Purchase Order Status";
                    }
                    // action("Order")
                    // {
                    //     ApplicationArea = Suite;
                    //     Caption = 'Order';
                    //     RunObject = codeunit 8815;
                    // }
                    action("Purchasing Deferral Summary")
                    {
                        ApplicationArea = Suite;
                        Caption = 'Purchasing Deferral Summary';
                        RunObject = report "Deferral Summary - Purchasing";
                    }
                    action("PO Received not Invoiced")
                    {
                        ApplicationArea = All;
                        Caption = 'PO Received not Invoiced';
                        RunObject = report "po received not invoiced";
                    }
                }
                group(BOMReportsOffice)
                {
                    Caption = 'BOM Reports Office';

                    action(ModelList)
                    {
                        ApplicationArea = All;
                        Caption = 'Model List';
                        RunObject = report "Model List";
                    }
                    action(BOLPullSheet)
                    {
                        ApplicationArea = All;
                        Caption = 'Bill of Material Pull Sheet';
                        //RunObject = report "Bill of Material Pull Sheet";
                        RunObject = codeunit UnderConstruction;
                    }
                    action(ModelBOL)
                    {
                        ApplicationArea = All;
                        Caption = 'Model - Bill of Material';
                        RunObject = report "Model - Bill of Materials";
                    }
                }
                group(ItemReportsOffice)
                {
                    Caption = 'Item Reports Office';

                    action(WO_BOSortedByPart)
                    {
                        ApplicationArea = All;
                        Caption = 'WO Back Orders Sorted By Part';
                        RunObject = report "WO Back Orders Sorted By Part";
                    }
                    action(WO_BOSortedByWO)
                    {
                        ApplicationArea = All;
                        Caption = 'WO Back Orders Sorted by WO';
                        RunObject = report "WO Back Orders Sorted by WO";
                    }
                    action(AvailabilityProjection)
                    {
                        ApplicationArea = All;
                        Caption = 'Availability Projection';
                        RunObject = report "Availability Projection";
                    }
                    action(AvailabilityStatus)
                    {
                        ApplicationArea = All;
                        Caption = 'Availability Status';
                        RunObject = report "Availability Status";
                    }
                    action(BackOrderFillByCustomer)
                    {
                        ApplicationArea = All;
                        Caption = 'Back Order Fill by Customer';
                        RunObject = report "Back Order Fill by Customer";
                    }
                    action(BackOrderFillByItem)
                    {
                        ApplicationArea = All;
                        Caption = 'Back Order Fill by Item';
                        RunObject = report "Back Order Fill by Item";
                    }
                    action(InventoryLabels)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Labels';
                        RunObject = report "Inventory Labels";
                    }
                    action(InventoryValuation)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Valuation';
                        RunObject = report "Inventory Valuation";
                    }
                    action(InventoryList)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory List';
                        RunObject = report "Inventory List";
                    }
                    action(InventoryToGLReconcile)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory to G/L Reconcile';
                        RunObject = report "Inventory to G/L Reconcile";
                    }
                    action(InventoryReorders)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory - Reorders';
                        RunObject = report "Inventory - Reorders";
                    }
                    action(InventoryReOrderLevelList)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Re-Order Level List';
                        RunObject = report "Inventory Re-Order Level List";
                    }
                    action(IssueHistory)
                    {
                        ApplicationArea = All;
                        Caption = 'Issue History';
                        RunObject = report "Issue History";
                    }
                    action(ItemCommentList)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Comment List';
                        RunObject = report "Item Comment List";
                    }
                    action(ItemCostAndPriceList)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Cost and Price List';
                        RunObject = report "Item Cost and Price List";
                    }
                    action(ItemRegister)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Register';
                        RunObject = report "Item Register";
                    }
                    action(ItemSalesByCustomer)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Sales by Customer';
                        RunObject = report "Item Sales by Customer";
                    }
                    action(ItemSalesStatistics)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Sales Statistics';
                        RunObject = report "Item Sales Statistics";
                    }
                    action(ItemTransactionDetail)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Transaction Detail';
                        RunObject = report "Item Transaction Detail";
                    }
                    action(ItemTurnover)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Turnover';
                        RunObject = report "Item Turnover";
                    }
                    action(ItemVendorCatalog)
                    {
                        ApplicationArea = All;
                        Caption = 'Item/Vendor Catalog';
                        RunObject = report "Item/Vendor Catalog";
                    }
                    action(ListPriceSheet)
                    {
                        ApplicationArea = All;
                        Caption = 'List Price Sheet';
                        RunObject = report "List Price Sheet v16";
                    }
                    action(LocationList)
                    {
                        ApplicationArea = All;
                        Caption = 'Location List';
                        RunObject = report "Location List";
                    }
                    action(OverStock)
                    {
                        ApplicationArea = All;
                        Caption = 'Over Stock';
                        RunObject = report "Over Stock";
                    }
                    action(PhysicalInventoryCount)
                    {
                        ApplicationArea = All;
                        Caption = 'Physical Inventory Count';
                        RunObject = report "Physical Inventory Count";
                    }
                    action(InventoryTurnover)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Turnover';
                        RunObject = report "Inventory Turnover";
                    }
                    action(PickingListByItem)
                    {
                        ApplicationArea = All;
                        Caption = 'Picking List by Item';
                        RunObject = report "Picking List by Item";
                    }
                    action(PickingListByOrder)
                    {
                        ApplicationArea = All;
                        Caption = 'Picking List by Order';
                        RunObject = report "Picking List by Order";
                    }
                    action(PurchaseAdvice)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Advice';
                        RunObject = report "Purchase Advice";
                    }
                    action(PurchaseOrderStatus)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Order Status';
                        RunObject = report "Purchase Order Status";
                    }
                    action(SalesHistory)
                    {
                        ApplicationArea = All;
                        Caption = 'Sales History';
                        RunObject = report "Sales History";
                    }
                    action(SalesOrderStatus)
                    {
                        ApplicationArea = All;
                        Caption = 'Sales Order Status';
                        RunObject = report "Sales Order Status";
                    }
                    action(TopInventoryItems)
                    {
                        ApplicationArea = All;
                        Caption = 'Top __ Inventory Items';
                        RunObject = report "Top __ Inventory Items";
                    }
                    action(VendorPurchasesByItem)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Purchases by Item';
                        RunObject = report "Vendor Purchases by Item";
                    }
                    action(InspectionDefectReport)
                    {
                        ApplicationArea = All;
                        Caption = 'Inspection Defect Report';
                        //RunObject = report "Inspection Defect Report";
                        RunObject = codeunit UnderConstruction;
                    }
                    action(InventoryRPQtyExclusion)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory RP & Qty Exclusion';
                        //RunObject = report "Inventory RP & Qty Exclusion";
                        RunObject = codeunit UnderConstruction;
                    }
                    action(InventoryEOQReOrderReport)
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory EOQ ReOrder Report';
                        //RunObject = report "Inventory EOQ ReOrder Report";
                        RunObject = codeunit UnderConstruction;
                    }
                }
                group(Purch_ReportsOffice)
                {
                    Caption = 'Purchase Reports Office';

                    action(ItemStatisticsByPurchaser)
                    {
                        ApplicationArea = All;
                        Caption = 'Item Statistics by Purchaser';
                        RunObject = report "Item Statistics by Purchaser";
                    }
                    action(OpenVendorEntries)
                    {
                        ApplicationArea = All;
                        Caption = 'Open Vendor Entries';
                        RunObject = report "Open Vendor Entries";
                    }
                    action(OutstandingOrderStatByPO)
                    {
                        ApplicationArea = All;
                        Caption = 'Outstanding Order Stat. by PO';
                        RunObject = report "Outstanding Order Stat. by PO";
                    }
                    action(OutstandingPurchOrderAging)
                    {
                        ApplicationArea = All;
                        Caption = 'Outstanding Purch. Order Aging';
                        RunObject = report "Outstanding Purch. Order Aging";
                    }
                    action(OutstandingPurchOrderStatus)
                    {
                        ApplicationArea = All;
                        Caption = 'Outstanding Purch.Order Status';
                        RunObject = report AdvOutstandingPOStatus;
                    }
                    action(OutstandingPOBySO_WO)
                    {
                        ApplicationArea = All;
                        Caption = 'Outstanding PO  by SO/WO';
                        RunObject = report "Outstanding PO  by SO/WO";
                    }
                    action(OutstandingBlanketOrders)
                    {
                        ApplicationArea = All;
                        Caption = 'Outstanding Blanket Orders';
                        RunObject = report "Outstanding Blanket Orders";
                    }
                    action(OutstandingEFTPurchInvoices)
                    {
                        ApplicationArea = All;
                        Caption = 'Outstanding EFT Purch.Invoices';
                        RunObject = report "Outstanding EFT Purch.Invoices";
                    }
                    action(PurchaseOrderReceivingRpt)
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Order Receiving Rpt';
                        RunObject = report "Purchase Order Receiving Rpt";
                    }
                    action(POReceivedNotInvoiced)
                    {
                        ApplicationArea = All;
                        Caption = 'PO Received not Invoiced';
                        RunObject = report "PO Received not Invoiced";
                    }
                    action(Top_VendorList)
                    {
                        ApplicationArea = All;
                        Caption = 'Top __ Vendor List';
                        RunObject = report "Top __ Vendor List";
                    }
                    action(VendorCommentList)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Comment List';
                        RunObject = report "Vendor Comment List";
                    }
                    /*
                    action(VendorDocumentNos_)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Document Nos.';
                        RunObject = report "Vendor Document Nos.";
                    }
                    */
                    action(VendorLabels)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Labels';
                        RunObject = report "Vendor Labels";
                    }
                    action(VendorPurchaseStatistics)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Purchase Statistics';
                        RunObject = report "Vendor Purchase Statistics";
                    }
                    action(VendorItemStatistics)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor/Item Statistics';
                        RunObject = report "Vendor/Item Statistics";
                    }
                    action(VendorList)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor List';
                        RunObject = report "Vendor List";
                    }
                    action(PIPAccountDetailReport)
                    {
                        ApplicationArea = All;
                        Caption = 'VPIP Account Detail Report';
                        //RunObject = report "PIP Account Detail Report";
                        RunObject = codeunit UnderConstruction;
                    }
                    action(VendorReturnStatistics)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Return Statistics';
                        //RunObject = report "Vendor Return Statistics";
                        RunObject = codeunit UnderConstruction;
                    }
                    action(InspectionDefectReport1)
                    {
                        ApplicationArea = All;
                        Caption = 'Inspection Defect Report';
                        //RunObject = report "Inspection Defect Report";
                        RunObject = codeunit UnderConstruction;
                    }
                    action(VendorResponsivness)
                    {
                        ApplicationArea = All;
                        Caption = 'Vendor Responsivness';
                        //RunObject = report "Vendor Responsivness";
                        RunObject = codeunit UnderConstruction;
                    }
                }
            }
            group("Group8")
            {
                Caption = 'Inventory & Costing';

                action("Items1")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Items';
                    RunObject = page "Item List";
                }
                action("Nonstock Items")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Nonstock Items';
                    RunObject = page "Catalog Item List";
                }
                action("Stock keeping Units")
                {
                    ApplicationArea = Warehouse;
                    Caption = 'Stockkeeping Units';
                    RunObject = page "Stockkeeping Unit List";
                }
                action("Adjust Cost - Item Entries...")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Adjust Cost Item Entries';
                    RunObject = report "Adjust Cost - Item Entries";
                }
                action("Standard Costs Worksheet")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Standard Costs Worksheet';
                    RunObject = page "Standard Cost Worksheet";
                }
                action("Adjust Item Costs/Prices")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Adjust Item Costs/Prices';
                    RunObject = report "Adjust Item Costs/Prices";
                }
                group("Group9")
                {
                    Caption = 'Journals';

                    action("Item Journal")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Journals';
                        RunObject = page "Item Journal";
                    }
                    action("Item Reclass. Journals")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Reclassification Journals';
                        RunObject = page "Item Reclass. Journal";
                    }
                    action("Recurring Item Journals")
                    {
                        ApplicationArea = Suite;
                        Caption = 'Recurring Item Journals';
                        RunObject = page "Recurring Item Jnl.";
                    }
                }
                group("Group10")
                {
                    Caption = 'Reports';

                    action("Inventory Valuation")
                    {
                        ApplicationArea = All;
                        Caption = 'Inventory Valuation';
                        RunObject = Report "Inventory Valuation";
                    }
                    action("Item Cost and Price List")
                    {
                        ApplicationArea = All;
                        Caption = 'Item Cost and Price List';
                        RunObject = Report "Item Cost and Price List";
                    }
                    action("Item Age Composition - Qty.")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Age Composition - Qty.';
                        RunObject = report "Item Age Composition - Qty.";
                    }
                    action("Inventory - Cost Variance1")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Inventory - Cost Variance';
                        RunObject = report "Inventory - Cost Variance";
                    }
                    action("Item Charges - Specification1")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Charges - Specification';
                        RunObject = report "Item Charges - Specification";
                    }
                    action("Inventory - Inbound Transfer1")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Inventory - Inbound Transfer';
                        RunObject = report "Inventory - Inbound Transfer";
                    }
                    action("Invt. Valuation - Cost Spec.")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Invt. Valuation - Cost Spec.';
                        RunObject = report "Invt. Valuation - Cost Spec.";
                    }
                    action("Item Age Composition - Value")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Age Composition - Value';
                        RunObject = report "Item Age Composition - Value";
                    }
                    action("Item Register - Value")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Item Register - Value';
                        RunObject = report "Item Register - Value";
                    }
                    action("Item Expiration - Quantity")
                    {
                        ApplicationArea = ItemTracking;
                        Caption = 'Item Expiration - Quantity';
                        RunObject = report "Item Expiration - Quantity";
                    }
                    action("Item Turnover")
                    {
                        ApplicationArea = All;
                        Caption = 'Item Turnover';
                        RunObject = Report "Item Turnover";
                    }
                    action("Over Stock")
                    {
                        ApplicationArea = All;
                        Caption = 'Over Stock';
                        RunObject = Report "Over Stock";
                    }
                    action("Inventory Purchase Orders3")
                    {
                        ApplicationArea = Suite, Basic;
                        Caption = 'Purchase Advice';
                        RunObject = Report "Purchase Advice";
                    }
                    action("Purchase Order Status1")
                    {
                        ApplicationArea = All;
                        Caption = 'Purchase Order Status';
                        RunObject = Report "Purchase Order Status";
                    }
                    action("Serial Number Status/Aging")
                    {
                        ApplicationArea = All;
                        Caption = 'Serial Number Status/Aging';
                        RunObject = Report "Serial Number Status/Aging";
                    }
                }
            }
            group(SalesReceivables)
            {
                Caption = 'Sales & Receivables';

                action(Customers)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Customers';
                    Image = Customer;
                    RunObject = Page "Customer List";
                    ToolTip = 'View or edit detailed information for the customers that you trade with. From each customer card, you can open related information, such as sales statistics and ongoing orders, and you can define special prices and line discounts that you grant if certain conditions are met.';
                }
                action(WorkInstructions)
                {
                    Caption = 'Work Instructions';
                    ApplicationArea = Basic, Suite;
                    Image = Documents;
                    RunObject = Page "Work Order Instructions";
                    ToolTip = 'View or edit instructions for a specific Work Order.';
                }
                action(SalesOrders)
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Sales Orders';
                    Image = "Order";
                    RunObject = Page "Sales Order List";
                    ToolTip = 'Record your agreements with customers to sell certain products on certain delivery and payment terms. Sales orders, unlike sales invoices, allow you to ship partially, deliver directly from your vendor to your customer, initiate warehouse handling, and print various customer-facing documents. Sales invoicing is integrated in the sales order process.';
                }
                action("Posted Sales Shipments")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Sales Shipments';
                    Image = PostedShipment;
                    RunObject = Page "Posted Sales Shipments";
                    ToolTip = 'Open the list of posted sales shipments.';
                }
                action("Posted Sales Invoices")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Posted Sales Invoices';
                    RunObject = Page "Posted Sales Invoices";
                    ToolTip = 'Open the list of posted sales invoices.';
                }
                action("InsideSalespeople")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Inside Salespeople';
                    RunObject = page "Salespersons/Purchasers";
                }
                action("OutsideRep")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Outside Rep';
                    RunObject = page "Outside Sales Reps";
                }
                action("InsideRepCorrectiom")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Inside/Rep Correction';
                    RunObject = page "Inside Sales/Sales Rep Update";
                }
                group(WOTransactions)
                {
                    Caption = 'Work Order';

                    action(Action50051)
                    {
                        ApplicationArea = All;
                        Caption = 'Work Order Master';
                        Image = OrderList;
                        RunObject = page "Work Order Master List";
                        ToolTip = 'View the list of Work Orders.';
                    }
                    action(Action50052)
                    {
                        ApplicationArea = All;
                        Caption = 'Quote Release';
                        Image = OrderList;
                        RunObject = codeunit "Quote Entry";
                        ToolTip = 'Edit and release a quote for an Work Order.';
                    }
                    action(Action50053)
                    {
                        ApplicationArea = All;
                        Caption = 'Re-Quote';
                        Image = OrderList;
                        RunObject = codeunit "Quote Entry";
                        ToolTip = 'Re-quote an Work Order.';
                    }
                }
                group(Reports1)
                {
                    Caption = 'Reports';

                    action(Action50054)
                    {
                        ApplicationArea = All;
                        Caption = 'Sales Order Status';
                        Image = Status;
                        RunObject = report "Office Sales Order Status";
                        ///--!
                        ToolTip = 'Reports Office Sales order Status.';
                    }
                    action(Action50055)
                    {
                        ApplicationArea = All;
                        Caption = 'Shipping Report';
                        Image = Status;
                        //RunObject = report "Bill of Lading Report"; ///--!
                        RunObject = codeunit UnderConstruction;
                        ToolTip = 'Reports Bill of Lading Status.';
                    }
                }
            }
            group("Resource50056")
            {
                Caption = 'Resources';

                action("Resources")
                {
                    ApplicationArea = Jobs;
                    Caption = 'Resources';
                    RunObject = page "Resource List";
                }
                action("Resource Groups")
                {
                    ApplicationArea = Jobs;
                    Caption = 'Resource Groups';
                    RunObject = page "Resource Groups";
                }
                action("Resource Price Changes")
                {
                    Visible = false;
                    ApplicationArea = Jobs;
                    Caption = 'Resource Price Changes';
                //RunObject = page "Resource Price Changes";
                }
                action("Adjust Resource Costs/Prices")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Adjust Resource Costs/Prices';
                //RunObject = report "Adjust Resource Costs/Prices";
                }
                group("Group50057")
                {
                    Caption = 'Capacity';

                    action("Resource Capacity")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Capacity';
                        RunObject = page "Resource Capacity";
                    }
                    action("Resource Group Capacity")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Group Capacity';
                        RunObject = page "Res. Group Capacity";
                    }
                }
                group("Group50058")
                {
                    Caption = 'Journals';

                    action("Resource Journals")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Resource Journals';
                        RunObject = page "Resource Journal";
                    }
                    action("Recurring Journals")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Recurring Resource Journals';
                        RunObject = page "Recurring Resource Jnl.";
                    }
                }
                group("Group50059")
                {
                    Caption = 'Entries/Registers';

                    action("Resource Registers")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Registers';
                        RunObject = page "Resource Registers";
                    }
                    action("Resource Capacity Entries")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Capacity Entries';
                        RunObject = page "Res. Capacity Entries";
                    }
                    action("Resource Ledger Entries")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Ledger Entries';
                        RunObject = page "Resource Ledger Entries";
                    }
                }
                group("Group50060")
                {
                    Caption = 'Reports';

                    action("Resource Register")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Register';
                        RunObject = Report "Resource Register";
                    }
                    action("Resource Statistics")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Statistics';
                        RunObject = Report "Resource Statistics";
                    }
                    action("Resource Usage")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource Usage';
                        RunObject = Report "Resource Usage";
                    }
                    action("Resource - Cost Breakdown")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Cost Breakdown';
                        RunObject = Report "Cost Breakdown";
                    }
                    action("Resource - List")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resource List';
                        RunObject = Report "Resource List";
                    }
                    action("Resource - Price List")
                    {
                        Visible = false;
                        ApplicationArea = Jobs;
                        Caption = 'Resource - Price List';
                    //RunObject = report "Resource - Price List";
                    }
                }
                group("Group5")
                {
                    Caption = 'Setup';

                    action("Resource Setup")
                    {
                        ApplicationArea = Jobs;
                        Caption = 'Resources Setup';
                        RunObject = page "Resources Setup";
                        AccessByPermission = tabledata 156=R;
                    }
                    action("Work Types")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Work Types';
                        RunObject = page "Work Types";
                    }
                    action("Units of Measure")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Units of Measure';
                        RunObject = page "Units of Measure";
                    }
                    action("Costs")
                    {
                        Visible = false;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Resource Costs';
                    //RunObject = page "Resource Costs";
                    }
                    action("Prices")
                    {
                        Visible = false;
                        ApplicationArea = Basic, Suite;
                        Caption = 'Resource Prices';
                    //RunObject = page "Resource Prices";
                    //AccessByPermission = tabledata 156 = R; 
                    }
                    action("Rounding Methods")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Rounding Methods';
                        RunObject = page "Rounding Methods";
                        AccessByPermission = tabledata 156=R;
                    }
                    action("Journal Templates")
                    {
                        ApplicationArea = Basic, Suite;
                        Caption = 'Resource Journal Templates';
                        RunObject = page "Resource Journal Templates";
                    }
                }
            }
            group(SystemAssemble)
            {
                Caption = 'System Assemble';

                action(CloseWOD)
                {
                    ApplicationArea = All;
                    Caption = 'System Assemble';
                    Image = Status;
                    RunObject = page "Close Work Order Details";
                    ToolTip = 'Closes Work Orders Detail.';
                }
            }
        }
        area(Processing)
        {
            action(WorkOrderMaster)
            {
                ApplicationArea = All;
                Caption = 'Work Order Master';
                Image = OrderList;
                RunObject = page "Work Order Master List";
                ToolTip = 'View the list of Work Orders';
            }
            action(SepcialInquiry1)
            {
                ApplicationArea = All;
                Caption = 'Special Inquiry';
                Image = ViewDetails;
                RunObject = page "Work Order Detail List";
                ToolTip = 'View the lst of all details.';
            }
            group(StepEntries)
            {
                Caption = 'WO Processing';

                action(StepEntry)
                {
                    ApplicationArea = All;
                    Caption = 'Step Entry';
                    Image = StepInto;
                    RunObject = codeunit "Step Entry";
                    ToolTip = 'Enters data for current step and advances Work Order to next step.';
                }
                action(QuoteEntry)
                {
                    ApplicationArea = All;
                    Caption = 'Quote Entry';
                    Image = Quote;
                    RunObject = codeunit "Quote Entry";
                    ToolTip = 'Enters data for current Work Order Quote step.';
                }
                action(BackOrderEntry)
                {
                    ApplicationArea = All;
                    Caption = 'Back Order Entry';
                    Image = OrderTracking;
                    RunObject = codeunit "Back Order Entry";
                    ToolTip = 'Enters data for current Work Order to put it in Back Order status.';
                }
                action(PartsAdjustment)
                {
                    ApplicationArea = All;
                    Caption = 'Parts Adjustment';
                    Image = PriceAdjustment;
                    RunObject = codeunit "Parts Adjustment";
                    ToolTip = 'Enters data to adjust parts list for current Work Order.';
                }
                action(BuildAhead)
                {
                    ApplicationArea = All;
                    Caption = 'Build Ahead';
                    Image = OrderPromising;
                    RunObject = codeunit "Build Ahead";
                    ToolTip = 'Enters data to put current Work Order in Build Ahead status.';
                }
                action(BAQuoteModify)
                {
                    ApplicationArea = All;
                    Caption = 'BA Quote Modify';
                    Image = NewSalesQuote;
                    RunObject = codeunit "Quote Modify";
                    ToolTip = 'Enters data to modify the quote step for current Work Order.';
                }
                action(PumpModule)
                {
                    ApplicationArea = All;
                    Caption = 'Pump Module';
                    Image = BOMVersions;
                    RunObject = codeunit PumpModule;
                    ToolTip = 'Enters data to modify the quote step for current Work Order.';
                }
            }
            group("Sales&Shipping")
            {
                Caption = 'Sales & Shipping Orders';

                action(PumpRelease)
                {
                    Visible = false;
                    ApplicationArea = All;
                    Caption = 'Pump Release';
                    Image = ReleaseDoc;
                    RunObject = codeunit PumpRelease;
                    ToolTip = 'Enters data to release a Work Order Detail.';
                }
                action(SalesOrderShipping)
                {
                    ApplicationArea = All;
                    Caption = 'Sales Order Shipping';
                    Image = Shipment;
                    RunObject = codeunit SOShipping;
                    ToolTip = 'Enters data to ship a Sales Order.';
                }
                action(WorkOrderShipping)
                {
                    ApplicationArea = All;
                    Caption = 'Work Order Shipping';
                    Image = ShipmentLines;
                    RunObject = codeunit Shipping;
                    ToolTip = 'Enters data to modify the quote step for current Work Order.';
                }
                action(SalesOrder)
                {
                    ApplicationArea = All;
                    Caption = 'Sales Order';
                    Image = Sales;
                    RunObject = page "Sales Order List";
                    ToolTip = 'Enters data for selected Sales Order.';
                }
            }
            group(Tasks1)
            {
                Caption = 'Tasks';

                action(OrderType)
                {
                    ApplicationArea = All;
                    Caption = 'Order Type';
                    Image = Sales;
                    RunObject = codeunit OrderType;
                    ToolTip = 'Edits Type for selected Work Order.';
                }
                action(ShopEmployees)
                {
                    ApplicationArea = All;
                    Caption = 'Shop Employees';
                    Image = Sales;
                    RunObject = page "Shop Employees";
                    ToolTip = 'Edits data for Shop Emplyee resources.';
                }
                action(AddModel)
                {
                    ApplicationArea = All;
                    Caption = 'Add Model';
                    Image = Sales;
                    RunObject = page "Model List";
                    ToolTip = 'Edits data for Pump Models.';
                }
            }
            group(FieldServiceGroup)
            {
                Caption = 'Field Service';

                action(FieldService)
                {
                    ApplicationArea = All;
                    Caption = 'Field Service';
                    Image = ServiceItemGroup;
                    RunObject = page "Field Service";
                    ToolTip = 'Edits data for Field Service orders.';
                }
                action(FSParts)
                {
                    ApplicationArea = All;
                    Caption = 'Field Service Parts';
                    Image = ServiceItemWorksheet;
                    RunObject = codeunit "FSParts";
                    ToolTip = 'Edits data for Field Service order Parts.';
                }
                action(FSShipping)
                {
                    ApplicationArea = All;
                    Caption = 'Field Service Shipping';
                    Image = ServiceTasks;
                    RunObject = codeunit "FSShipping";
                    ToolTip = 'Processes Field Service orders shipping.';
                }
            }
            group(History)
            {
                Caption = 'History';

                action("Navi&gate")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Navi&gate';
                    Image = Navigate;
                    RunObject = Page Navigate;
                    ToolTip = 'Find all entries and documents that exist for the document number and posting date on the selected entry or document.';
                }
            }
        }
        area(Reporting)
        {
            group(WorkOrder)
            {
                Caption = 'Reporting';
                Image = Report2;

                action(OfficeWorkOrderStatus)
                {
                    ApplicationArea = All;
                    Caption = 'Office Work Order Status';
                    Image = Status;
                    RunObject = report "Office Work Order Status Rpt";
                    ToolTip = 'Runs Office Work Order Status Report.';
                }
                action(ShopWorkOrderStatus)
                {
                    ApplicationArea = All;
                    Caption = 'Shop Work Order Status';
                    Image = Status;
                    RunObject = report "Shop Work Order Status Rpt";
                    ToolTip = 'Runs Shop Work Order Status Report.';
                }
                action(BoxedWorkOrderStatus)
                {
                    ApplicationArea = All;
                    Caption = 'Boxed Work Order Status';
                    Image = Status;
                    RunObject = report "Boxed Work Order Status Rpt";
                    ToolTip = 'Runs Shop Work Order Status Report.';
                }
                action(VendorRepairsStatus)
                {
                    ApplicationArea = All;
                    Caption = 'Vendor Repairs';
                    Image = Status;
                    //RunObject = report "Outstanding Vendor Repairs"; ///--!
                    RunObject = codeunit UnderConstruction;
                    ToolTip = 'Runs Shop Work Order Status Report.';
                }
            }
        }
    }
}
