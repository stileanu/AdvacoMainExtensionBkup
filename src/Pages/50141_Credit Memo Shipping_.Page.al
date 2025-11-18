page 50141 "Credit Memo Shipping"
{
    // 05/2/18
    //   ContainerType control set to field options in table 50001.
    ApplicationArea = All;
    UsageCategory = Tasks;
    DeleteAllowed = false;
    PageType = Card;
    SourceTable = "Purchase Header";
    SourceTableView = SORTING("Document Type", "Location Code", "No.")ORDER(Ascending)WHERE("Document Type"=FILTER("Credit Memo"));

    layout
    {
        area(content)
        {
            group(Shipping)
            {
                group(Control1220060024)
                {
                    ShowCaption = false;

                    field("No."; Rec."No.")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to Name"; Rec."Ship-to Name")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to Address"; Rec."Ship-to Address")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to Address 2"; Rec."Ship-to Address 2")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to City"; Rec."Ship-to City")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to County"; Rec."Ship-to County")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to Post Code"; Rec."Ship-to Post Code")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to Contact"; Rec."Ship-to Contact")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Phone No."; Rec."Phone No.")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                    field("Ship-to UPS Zone"; Rec."Ship-to UPS Zone")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                }
                group(Control1220060025)
                {
                    ShowCaption = false;

                    field(Shipper; Shipper)
                    {
                        ApplicationArea = All;
                        Caption = 'Shippers Initals';
                        TableRelation = Resource."No." WHERE(Type=CONST(Person));
                    }
                    field(ShippingTime; ShippingTime)
                    {
                        ApplicationArea = All;
                        Caption = 'Shipping Time';
                    }
                    field(ShippingWeight; ShippingWeight)
                    {
                        ApplicationArea = All;
                        Caption = 'Shipment Weight';
                    }
                    field(ContainerQuantity; ContainerQuantity)
                    {
                        ApplicationArea = All;
                        Caption = 'Total Containers';
                    }
                    field(ContainerType; ContainerType)
                    {
                        ApplicationArea = All;
                        Caption = 'Container Type';
                    }
                    field(LabelCount; LabelCount)
                    {
                        ApplicationArea = All;
                        Caption = 'Label Quantity';
                    }
                    field("Shipping Agent"; Rec."Shipping Agent")
                    {
                        ApplicationArea = All;
                    }
                    field("Shipment Method Code"; Rec."Shipment Method Code")
                    {
                        ApplicationArea = All;
                    }
                    field("Shipping Account"; Rec."Shipping Account")
                    {
                        ApplicationArea = All;
                    }
                    field("Shipping Charge"; Rec."Shipping Charge")
                    {
                        ApplicationArea = All;
                    }
                    field("Package Tracking No."; Rec."Package Tracking No.")
                    {
                        ApplicationArea = All;
                    }
                    field("Bill of Lading"; Rec."Bill of Lading")
                    {
                        ApplicationArea = All;
                        Editable = false;
                    }
                }
            }
            part(PurchLines; "Credit Memo Subform")
            {
                ApplicationArea = All;
                SubPageLink = "Document No."=FIELD("No.");
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ProcessCrMemo)
            //action("Print &BOL and Labels")
            {
                ApplicationArea = All;
                Caption = 'Process Credit Memo for Shipping.';
                Image = PrintVoucher;
                Promoted = true;
                PromotedCategory = Process;
                PromotedIsBig = true;

                trigger OnAction()
                var
                    Ship: Codeunit Shipping;
                begin
                    // 2021_01_11 Intelice Start
                    // Test for processed order
                    if Rec."Shipping Processed" then begin
                        Message('Current Order %1 is already processed. You cannot process it.', Rec."No.");
                        exit;
                    end;
                    if Rec."Bill of Lading" <> 0 then Error('Order %1 was already processed for shipping.', Rec."No.");
                    // 2021_01_11 Intelice End
                    WorkOrderCount:=0;
                    if Rec."Your Reference" = '' then Error('Customer PO Number must be Entered');
                    if Shipper = '' then Error('Shippers Initials must be Entered');
                    if ShippingTime = 0 then Error('Shipping Time must be Entered');
                    if ShippingWeight = 0 then Error('Shipment Weight must be Entered');
                    if ContainerQuantity = 0 then Error('Total Containers must be Entered');
                    if ContainerType = ContainerType::" " then Error('Container Type must be Entered');
                    if Rec."Shipping Agent" = '' then Error('Shipping Agent must be Entered');
                    if Rec."Shipment Method Code" = '' then Error('Shipment Method Code must be Entered');
                    if Rec."Shipping Charge" = Rec."Shipping Charge"::" " then Error('Shipping Charge must be Entered');
                    // Check Items with Serial Numbers because then it may be a pump on a Work Order which will need to be closed
                    PurchaseLine2.SetRange("Document Type", Rec."Document Type");
                    PurchaseLine2.SetRange("Document No.", Rec."No.");
                    PurchaseLine2.SetFilter(Quantity, '<>%1', 0);
                    if PurchaseLine2.Find('-')then begin
                        repeat Defective:=0;
                            if Item2.Get(PurchaseLine2."No.")then begin
                                if Item2."Costing Method" = Item2."Costing Method"::Specific then begin
                                    TrackingSpecificationExists:=ReserveSalesLine.FindReservEntry(PurchaseLine2, ReservationEntry);
                                    IF not TrackingSpecificationExists THEN BEGIN
                                        ERROR('Item %1 Serial No. is blank, so the Item can not be shipped, Contact Purchasing', PurchaseLine2."No.");
                                    END
                                    ELSE
                                    BEGIN
                                        SerialNo:=ReservationEntry."Serial No.";
                                        ItemLedgerSerial.SetCurrentKey("Item No.", Open, "Serial No.", "Location Code");
                                        ItemLedgerSerial.SetRange("Item No.", Item2."No.");
                                        ItemLedgerSerial.SetRange(ItemLedgerSerial.Open, true);
                                        ItemLedgerSerial.SETRANGE("Serial No.", ReservationEntry."Serial No.");
                                        if ItemLedgerSerial.Find('-')then begin
                                            //Search Work Orders for a Matching Serial Number
                                            WOD.SETRANGE(WOD."Serial No.", ReservationEntry."Serial No.");
                                            WOD.SetRange(WOD.Complete, false);
                                            if WOD.Find('+')then begin
                                                WOD.CalcFields(WOD."Detail Step");
                                                //Verify Work Order Detail is in Shipping and ready to be closed
                                                if WOD."Detail Step" = WOD."Detail Step"::SHP then begin
                                                    WorkOrderCount:=WorkOrderCount + 1;
                                                    WorkOrderNo[WorkOrderCount]:=WOD."Work Order No.";
                                                end
                                                else
                                                begin
                                                    Error('Work Order %1 isn''t currently in shipping, Please contact Shop Manager', WOD."Work Order No.");
                                                end;
                                            end
                                            else
                                            begin
                                                //SINCE WORK ORDER NOT FOUND THEN THE ITEM SHOULD BE IN DEFECTIVE
                                                if ItemLedgerSerial."Location Code" <> 'DEFECTIVE' then begin
                                                    Error('Item %1 Serial No. %2 needs to be moved to Defective, Contact Purchasing', Item2."No.", DefectiveInventoryQty."Serial No.");
                                                end;
                                            end;
                                        end
                                        else
                                        begin
                                            //SINCE WORK ORDER NOT FOUND THEN THE ITEM SHOULD BE IN DEFECTIVE
                                            ERROR('Item %1 with Serial NO. %2 isn''t on Inventory, Contact Purchasing', Item2."No.", ReservationEntry."Serial No.");
                                        end;
                                    end;
                                end
                                else
                                begin
                                    // If the item is not a Pump then it needs to be in Defective Inventory before it ships
                                    DefectiveInventoryQty.SetCurrentKey("Item No.", "Location Code", "Variant Code", "Document No.");
                                    DefectiveInventoryQty.SetRange("Item No.", Item2."No.");
                                    DefectiveInventoryQty.SetRange("Location Code", 'Defective');
                                    if DefectiveInventoryQty.Find('-')then begin
                                        repeat Defective:=Defective + DefectiveInventoryQty.Quantity;
                                        until DefectiveInventoryQty.Next = 0;
                                    end;
                                    if PurchaseLine2.Quantity > Defective then Error('Item %1 only has %2 in Defective Inventory, Contact Purchasing', Item2."No.", Defective);
                                end;
                            END;
                        until PurchaseLine2.Next = 0;
                    end;
                    PurchaseLine2.Reset;
                    //Create Bill of Lading Record
                    if BOL.Find('+')then BLInteger:=BOL."Bill of Lading" + 1
                    else
                        BLInteger:=100000;
                    BOL2.Init;
                    BOL2."Bill of Lading":=BLInteger;
                    BOL2.Type:=BOL2.Type::"Credit Memo";
                    BOL2."Order No.":=Rec."No.";
                    BOL2."PO No.":=Rec."Your Reference";
                    BOL2.Customer:=Rec."Sell-to Customer No.";
                    BOL2."Ship To Name":=Rec."Ship-to Name";
                    BOL2."Ship To Address":=Rec."Ship-to Address";
                    BOL2."Ship To Address2":=Rec."Ship-to Address 2";
                    BOL2."Ship To City":=Rec."Ship-to City";
                    BOL2."Ship To State":=Rec."Ship-to County";
                    BOL2."Ship To Zip Code":=Rec."Ship-to Post Code";
                    BOL2.Attention:=Rec."Ship-to Contact";
                    BOL2."Phone No.":=Rec."Phone No.";
                    BOL2."Shipping Weight":=ShippingWeight;
                    BOL2."Container Quantity":=ContainerQuantity;
                    BOL2."Container Type":=Ship.ContainerToBOLContainer(ContainerType);
                    BOL2.Employee:=Shipper;
                    BOL2."Shipment Date":=Today;
                    BOL2.Carrier:=Rec."Shipping Agent";
                    BOL2."Shipping Method":=Rec."Shipment Method Code";
                    //ShChrgToBOLShChrg(Rec."Shipping Charge", BOL2."Shipping Charge");
                    BOL2."Shipping Charge":=BOLShipCharge.FromInteger(Rec."Shipping Charge".AsInteger());
                    BOL2."Shipping Account":=Rec."Shipping Account";
                    BOL2."Label Quantity":=LabelsToPrint;
                    BOL2.Insert;
                    //Update Credit Memo
                    Rec."Bill of Lading":=BOL2."Bill of Lading";
                    Rec."Shipment Date":=Today;
                    Rec.Modify;
                    Commit;
                    //Update Work Orders when Pumps are returned to Vendors
                    if WorkOrderCount > 0 then begin
                        WorkOrderCount2:=0;
                        repeat WorkOrderCount2:=WorkOrderCount2 + 1;
                            WorkOrderFind:=WorkOrderNo[WorkOrderCount2];
                            "WOD UPDATE".Reset;
                            WOS.Reset;
                            PartsComplete.Reset;
                            "WOD UPDATE".SetRange("WOD UPDATE"."Work Order No.", WorkOrderFind);
                            if "WOD UPDATE".Find('-')then begin
                                WOP.Reset;
                                WOP.SetCurrentKey("Work Order No.", "Part No.");
                                WOP.SetRange(WOP."Work Order No.", WOD."Work Order No.");
                                WOP.SetRange(WOP."Part Type", WOP."Part Type"::Item);
                                if WOP.Find('-')then begin
                                    repeat //Return & Remove Parts and Move Defective Pumps to Defective Inventory
                                        if WOP."Pulled Quantity" > 0 then begin
                                            if Item.Get(WOP."Part No.")then begin
                                                WOP.CalcFields(WOP."In-Process Quantity");
                                                if Item."Costing Method" = Item."Costing Method"::Specific then begin
                                                    //IF the Pump was a Build Ahead Then the pump will be moved from In Process to Defective
                                                    if WOP."In-Process Quantity" > 0 then begin
                                                        MoveInventoryCM;
                                                        WOP."In-Process Quantity":=0;
                                                        WOP.Modify;
                                                    end;
                                                end
                                                else
                                                begin
                                                    ReturnInventoryCM;
                                                    RemoveInventoryCM;
                                                    WOP."In-Process Quantity":=0;
                                                    WOP.Modify;
                                                end;
                                            end;
                                        //Move Defective Pumps that weren't Build Aheads from Main to Defective
                                        end
                                        else
                                        begin
                                            if Item."Costing Method" = Item."Costing Method"::Specific then MoveInventoryDefective;
                                        end;
                                    until WOP.Next = 0;
                                end;
                                UpdateWODCM;
                                UpdatePartsCM;
                                UpdateWOSCM;
                            end
                            else
                            begin
                                Message('ORDER NOT FOUND %1', WorkOrderFind);
                            end;
                        until WorkOrderCount = WorkOrderCount2;
                    end;
                    /*
                    //Print Bill of Lading and Shipping Labels
                    if not Confirm('Is Bill of Lading and Labels loaded in Printers?', false) then begin
                        if not Confirm('Last Chance, Is Bill of Lading and Labels loaded in Printers?', false) then begin
                            OK := true;
                        end else begin
                            BOL2.SetRange(BOL2."Bill of Lading", BOL2."Bill of Lading");
                            REPORT.RunModal(50140, false, false, BOL2);               // BOL Document
                            BOL2."BOL Printed" := true;
                            BOL2.Modify;
                            LabelCount := LabelsToPrint;
                            repeat
                            begin
                                LabelCount := LabelCount - 1;
                                REPORT.RunModal(50015, false, false, BOL2);               // Shipping Label
                            end;
                            until LabelCount = 0;
                            BOL2."Label Printed" := true;
                            BOL2.Modify;
                            ConfirmLabelsCM;
                        end;
                    end else begin
                        BOL2.SetRange(BOL2."Bill of Lading", BOL2."Bill of Lading");
                        REPORT.RunModal(50140, false, false, BOL2);               // BOL Document
                        BOL2."BOL Printed" := true;
                        BOL2.Modify;
                        LabelCount := LabelsToPrint;
                        if LabelCount > 0 then begin
                            repeat
                            begin
                                LabelCount := LabelCount - 1;
                                REPORT.RunModal(50015, false, false, BOL2);               // Shipping Label
                            end;
                            until LabelCount = 0;
                            BOL2."Label Printed" := true;
                        end else begin
                            BOL2."Label Printed" := false;
                        end;
                        BOL2.Modify;
                        ConfirmLabelsCM;
                    end;
                    */
                    // 2021_01_11 Intelice Start
                    // Mark current WOD as processed
                    Rec."Shipping Processed":=true;
                    Rec.Modify();
                //CurrPage.Close;
                // 2021_01_11 Intelice End
                end;
            }
            group(PrintDocs)
            {
                Caption = 'Print Documents';

                action(PrintBillOfLading)
                {
                    Caption = 'Print BOL';
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        // 2021_01_11 Intelice Start
                        if not Rec."Shipping Processed" then begin
                            Message('You nedd to <Process> this order to be able to print BOL.');
                            exit;
                        end;
                        // 2021_01_11 Intelice End
                        PrintBOL;
                    end;
                }
                action(PrintAddressLabels)
                {
                    Caption = 'Print Address Labels';
                    ApplicationArea = All;

                    trigger OnAction()
                    begin
                        // 2021_01_11 Intelice Start
                        if not Rec."Shipping Processed" then begin
                            Message('You nedd to <Process> this order to be able to print Address Labels.');
                            exit;
                        end;
                        // 2021_01_11 Intelice End
                        PrintLabels;
                    end;
                }
            }
        }
    }
    trigger OnOpenPage()
    begin
        LabelsToPrint:=1;
    end;
    var ReserveSalesLine: Codeunit "Purch. Line-Reserve";
    TrackingSpecificationExists: Boolean;
    PurchSetup: Record "Purchases & Payables Setup";
    PurchaseLine: Record "Purchase Line";
    ReservationEntry: Record "Reservation Entry";
    ChangeExchangeRate: Page "Change Exchange Rate";
    CopyPurchDoc: Report "Copy Purchase Document";
    ReportPrint: Codeunit "Test Report-Print";
    QuantityReserved: Decimal;
    OrderComplete: Boolean;
    OrderReserved: Boolean;
    Location: Record Location;
    PrintPick: Integer;
    PickComplete: Boolean;
    NothingPicked: Boolean;
    ShippingWeight: Decimal;
    ContainerQuantity: Integer;
    ContainerType: Enum Container;
    Shipper: Code[3];
    LabelsToPrint: Integer;
    Window: Dialog;
    LabelCount: Integer;
    ShippingTime: Decimal;
    BOL: Record BillofLading;
    BOL2: Record BillofLading;
    BLInteger: Integer;
    SerialNo: Code[20];
    OK: Boolean;
    PurchaseLine2: Record "Purchase Line";
    Item2: Record Item;
    ItemLedgerSerial: Record "Item Ledger Entry";
    DefectiveInventoryQty: Record "Item Ledger Entry";
    Defective: Decimal;
    WorkOrderNo: array[999]of Code[10];
    WorkOrderCount: Integer;
    WorkOrderCount2: Integer;
    WorkOrderFind: Code[10];
    WOD: Record WorkOrderDetail;
    "WOD UPDATE": Record WorkOrderDetail;
    ReturnInventoryQty: Decimal;
    RemoveInventoryQty: Decimal;
    MoveInventoryQty: Decimal;
    WOS: Record Status;
    WOP: Record Parts;
    ItemJournalLine: Record "Item Journal Line";
    ItemJournalClear: Record "Item Journal Line";
    LineNumber: Integer;
    PostLine: Codeunit "Item Jnl.-Post Line";
    PartsComplete: Record Parts;
    Item: Record Item;
    ItemLedgEntryType: Enum "Item Ledger Entry Type";
    procedure UpdateWODCM()
    begin
        "WOD UPDATE"."Vendor Carrier":=Rec."Shipping Agent";
        "WOD UPDATE"."Vendor Shipping Method":=Rec."Shipment Method Code";
        "WOD UPDATE"."Vendor Shipping Charge":=Rec."Shipping Charge";
        "WOD UPDATE"."Vendor Shipping Account":=Rec."Shipping Account";
        "WOD UPDATE"."Vendor Container":=ContainerType;
        "WOD UPDATE"."Vendor Container Quantity":=ContainerQuantity;
        "WOD UPDATE"."Vendor Ship Weight":=ShippingWeight;
        "WOD UPDATE"."RMA PO No.":=Rec."Your Reference";
        "WOD UPDATE"."Ship Date":=WorkDate;
        "WOD UPDATE".Complete:=true;
        "WOD UPDATE"."Vendor Bill of Lading":=BLInteger;
        "WOD UPDATE"."Vendor Package Tracking No.":=Rec."Package Tracking No.";
        "WOD UPDATE"."Vendor Code":=Rec."Ship-to Code";
        "WOD UPDATE"."Vendor Name":=Rec."Ship-to Name";
        "WOD UPDATE"."Vendor Address":=Rec."Ship-to Address";
        "WOD UPDATE"."Vendor Address2":=Rec."Ship-to Address 2";
        "WOD UPDATE"."Vendor City":=Rec."Ship-to City";
        "WOD UPDATE"."Vendor State":=Rec."Ship-to County";
        "WOD UPDATE"."Vendor Zip":=Rec."Ship-to Post Code";
        "WOD UPDATE"."Vendor Contact":=Rec."Ship-to Contact";
        "WOD UPDATE"."Vendor Phone No.":=Rec."Phone No.";
        "WOD UPDATE".Modify;
    end;
    procedure UpdateWOSCM()
    begin
        WOS.SetCurrentKey(WOS."Order No.", WOS."Line No.");
        WOS.SetRange(WOS."Order No.", "WOD UPDATE"."Work Order No.");
        if WOS.Find('+')then begin
            WOS.Status:=WOS.Status::Complete;
            WOS."Date Out":=WorkDate;
            WOS."Regular Hours":=ShippingTime;
            WOS.Employee:=Shipper;
            WOS.Modify;
        end;
    end;
    procedure UpdatePartsCM()
    begin
        PartsComplete.SetCurrentKey("Work Order No.", "Part No.");
        PartsComplete.SetRange(PartsComplete."Work Order No.", "WOD UPDATE"."Work Order No.");
        if PartsComplete.Find('-')then begin
            repeat PartsComplete.Complete:=true;
                PartsComplete.Modify;
            until PartsComplete.Next = 0;
        end;
    end;
    procedure ReturnInventoryCM()
    var
        lItem: Record Item;
    begin
        ReturnInventoryQty:=WOP."Pulled Quantity";
        if ReturnInventoryQty <> 0 then begin
            if WOP."Part Type" = WOP."Part Type"::Item then begin
                ItemJournalLine.Init;
                ItemJournalLine."Journal Template Name":='TRANSFER';
                ItemJournalLine.Validate(ItemJournalLine."Journal Template Name");
                ItemJournalLine."Journal Batch Name":='IN PROCESS';
                ItemJournalLine.Validate(ItemJournalLine."Journal Batch Name");
                ItemJournalLine."Line No.":=LineNumber;
                ItemJournalLine."Entry Type":=ItemLedgEntryType::Transfer;
                ///--! Transfer
                ItemJournalLine."Document No.":=WOP."Work Order No.";
                // 20230801 v 1.0.0.69 Start
                lItem.Get(WOP."Part No.");
                //ItemJournalLine."Item No." := WOP."Part No.";
                //ItemJournalLine.Validate(ItemJournalLine."Item No.");
                ItemJournalLine.VALIDATE(ItemJournalLine."Item No.", lItem."No.");
                ItemJournalLine.Validate("Gen. Prod. Posting Group", lItem."Gen. Prod. Posting Group");
                // 20230801 v 1.0.0.69 End
                ItemJournalLine."Posting Date":=WorkDate;
                ItemJournalLine.Description:=WOP."Work Order No." + ' ' + 'CREDIT RETURN PARTS';
                ItemJournalLine."Location Code":='IN PROCESS';
                ItemJournalLine.Quantity:=ReturnInventoryQty;
                ItemJournalLine.Validate(ItemJournalLine.Quantity);
                ItemJournalLine."New Location Code":='MAIN';
                ItemJournalLine.Validate(ItemJournalLine."New Location Code");
                //>
                ///--! Serial No. issue
                 //if SerialNo <> '' then begin
                //    ItemJournalLine."Serial No." := SerialNo;
                //    ItemJournalLine."New Serial No." := SerialNo;
                //end;
                if SerialNo <> '' then begin
                    WOD.SetItemSerialNo_(Database::"Item Journal Line", ItemJournalLine, SerialNo);
                    //ItemJournalLine."Serial No." := SerialNo;
                    //ItemJournalLine."New Serial No." := SerialNo;
                    ItemJournalLine."Serial No.":=''; //ICE RSK 5/5/22
                    ItemJournalLine."New Serial No.":=''; //ICE RSK 5/5/22
                end;
                //<
                ItemJournalLine.Insert;
                PostLine.Run(ItemJournalLine);
                ItemJournalClear.SetRange(ItemJournalClear."Journal Template Name", ItemJournalLine."Journal Template Name");
                ItemJournalClear.SetRange(ItemJournalClear."Journal Batch Name", ItemJournalLine."Journal Batch Name");
                if ItemJournalClear.Find('-')then repeat ItemJournalClear.Delete;
                    until ItemJournalClear.Next = 0;
            end;
        end;
    end;
    procedure RemoveInventoryCM()
    var
        lItem: Record Item;
    begin
        RemoveInventoryQty:=WOP."Pulled Quantity";
        if RemoveInventoryQty <> 0 then begin
            if WOP."Part Type" = WOP."Part Type"::Item then begin
                ItemJournalLine.Init;
                ItemJournalLine."Journal Template Name":='ITEM';
                ItemJournalLine.Validate(ItemJournalLine."Journal Template Name");
                ItemJournalLine."Journal Batch Name":='WARRANTY';
                ItemJournalLine.Validate(ItemJournalLine."Journal Batch Name");
                ItemJournalLine."Line No.":=LineNumber;
                ItemJournalLine."Entry Type":=ItemLedgEntryType::"Negative Adjmt.";
                ///--! Negative Adjustment
                ItemJournalLine."Document No.":="WOD UPDATE"."Work Order No.";
                // 20230801 v 1.0.0.69 Start
                lItem.Get(WOP."Part No.");
                //ItemJournalLine."Item No." := WOP."Part No.";
                //ItemJournalLine.Validate(ItemJournalLine."Item No.");
                ItemJournalLine.VALIDATE(ItemJournalLine."Item No.", lItem."No.");
                ItemJournalLine.Validate("Gen. Prod. Posting Group", lItem."Gen. Prod. Posting Group");
                // 20230801 v 1.0.0.69 End
                ItemJournalLine."Posting Date":=WorkDate;
                ItemJournalLine.Description:="WOD UPDATE"."Work Order No." + ' ' + 'CREDIT MEMO';
                ItemJournalLine."Location Code":='MAIN';
                ItemJournalLine.Quantity:=RemoveInventoryQty;
                ItemJournalLine.Validate(ItemJournalLine.Quantity);
                //>
                ///--! Serial No. issue
                 //if SerialNo <> '' then begin
                //    ItemJournalLine."Serial No." := SerialNo;
                //    ItemJournalLine."New Serial No." := SerialNo;
                //end;
                if SerialNo <> '' then begin
                    WOD.SetItemSerialNo_(Database::"Item Journal Line", ItemJournalLine, SerialNo);
                    //ItemJournalLine."Serial No." := SerialNo;
                    //ItemJournalLine."New Serial No." := SerialNo;
                    ItemJournalLine."Serial No.":=''; //ICE RSK 5/5/22
                    ItemJournalLine."New Serial No.":=''; //ICE RSK 5/5/22
                end;
                //<
                ItemJournalLine.Insert;
                PostLine.Run(ItemJournalLine);
                ItemJournalClear.SetRange(ItemJournalClear."Journal Template Name", ItemJournalLine."Journal Template Name");
                ItemJournalClear.SetRange(ItemJournalClear."Journal Batch Name", ItemJournalLine."Journal Batch Name");
                if ItemJournalClear.Find('-')then repeat ItemJournalClear.Delete;
                    until ItemJournalClear.Next = 0;
            end;
        end;
    end;
    procedure MoveInventoryCM()
    var
        lItem: Record Item;
    begin
        MoveInventoryQty:=WOP."Pulled Quantity";
        if MoveInventoryQty <> 0 then begin
            if WOP."Part Type" = WOP."Part Type"::Item then begin
                ItemJournalLine.Init;
                ItemJournalLine."Journal Template Name":='TRANSFER';
                ItemJournalLine.Validate(ItemJournalLine."Journal Template Name");
                ItemJournalLine."Journal Batch Name":='IN PROCESS';
                ItemJournalLine.Validate(ItemJournalLine."Journal Batch Name");
                ItemJournalLine."Line No.":=LineNumber;
                ItemJournalLine."Entry Type":=ItemLedgEntryType::Transfer;
                ///--! Transfer
                ItemJournalLine."Document No.":=WOP."Work Order No.";
                // 20230801 v 1.0.0.69 Start
                lItem.Get(WOP."Part No.");
                //ItemJournalLine."Item No." := WOP."Part No.";
                //ItemJournalLine.Validate(ItemJournalLine."Item No.");
                ItemJournalLine.VALIDATE(ItemJournalLine."Item No.", lItem."No.");
                ItemJournalLine.Validate("Gen. Prod. Posting Group", lItem."Gen. Prod. Posting Group");
                // 20230801 v 1.0.0.69 End
                ItemJournalLine."Posting Date":=WorkDate;
                ItemJournalLine.Description:=WOP."Work Order No." + ' ' + 'DEFECTIVE PARTS';
                ItemJournalLine."Location Code":='IN PROCESS';
                ItemJournalLine.Quantity:=MoveInventoryQty;
                ItemJournalLine.Validate(ItemJournalLine.Quantity);
                ItemJournalLine."New Location Code":='DEFECTIVE';
                ItemJournalLine.Validate(ItemJournalLine."New Location Code");
                //>
                ///--! Serial No. issue
                 //if SerialNo <> '' then begin
                //    ItemJournalLine."Serial No." := SerialNo;
                //    ItemJournalLine."New Serial No." := SerialNo;
                //end;
                if SerialNo <> '' then begin
                    WOD.SetItemSerialNo_(Database::"Item Journal Line", ItemJournalLine, SerialNo);
                    //ItemJournalLine."Serial No." := SerialNo;
                    //ItemJournalLine."New Serial No." := SerialNo;
                    ItemJournalLine."Serial No.":=''; //ICE RSK 5/5/22
                    ItemJournalLine."New Serial No.":=''; //ICE RSK 5/5/22
                end;
                //<
                ItemJournalLine.Insert;
                PostLine.Run(ItemJournalLine);
                ItemJournalClear.SetRange(ItemJournalClear."Journal Template Name", ItemJournalLine."Journal Template Name");
                ItemJournalClear.SetRange(ItemJournalClear."Journal Batch Name", ItemJournalLine."Journal Batch Name");
                if ItemJournalClear.Find('-')then repeat ItemJournalClear.Delete;
                    until ItemJournalClear.Next = 0;
            end;
        end;
    end;
    procedure MoveInventoryDefective()
    var
        lItem: Record Item;
    begin
        MoveInventoryQty:=WOP."Quoted Quantity";
        if MoveInventoryQty <> 0 then begin
            if WOP."Part Type" = WOP."Part Type"::Item then begin
                ItemJournalLine.Init;
                ItemJournalLine."Journal Template Name":='TRANSFER';
                ItemJournalLine.Validate(ItemJournalLine."Journal Template Name");
                ItemJournalLine."Journal Batch Name":='IN PROCESS';
                ItemJournalLine.Validate(ItemJournalLine."Journal Batch Name");
                ItemJournalLine."Line No.":=LineNumber;
                ItemJournalLine."Entry Type":=ItemLedgEntryType::Transfer;
                ///--! Transfer
                ItemJournalLine."Document No.":=WOP."Work Order No.";
                // 20230801 v 1.0.0.69 Start
                lItem.Get(WOP."Part No.");
                //ItemJournalLine."Item No." := WOP."Part No.";
                //ItemJournalLine.Validate(ItemJournalLine."Item No.");
                ItemJournalLine.VALIDATE(ItemJournalLine."Item No.", lItem."No.");
                ItemJournalLine.Validate("Gen. Prod. Posting Group", lItem."Gen. Prod. Posting Group");
                // 20230801 v 1.0.0.69 End
                ItemJournalLine."Posting Date":=WorkDate;
                ItemJournalLine.Description:=WOP."Work Order No." + ' ' + 'DEFECTIVE PARTS';
                ItemJournalLine."Location Code":='MAIN';
                ItemJournalLine.Quantity:=MoveInventoryQty;
                ItemJournalLine.Validate(ItemJournalLine.Quantity);
                ItemJournalLine."New Location Code":='DEFECTIVE';
                ItemJournalLine.Validate(ItemJournalLine."New Location Code");
                //>
                ///--! Serial No. issue
                 //if SerialNo <> '' then begin
                //    ItemJournalLine."Serial No." := SerialNo;
                //    ItemJournalLine."New Serial No." := SerialNo;
                //end;
                if SerialNo <> '' then begin
                    WOD.SetItemSerialNo_(Database::"Item Journal Line", ItemJournalLine, SerialNo);
                    //ItemJournalLine."Serial No." := SerialNo;
                    //ItemJournalLine."New Serial No." := SerialNo;
                    ItemJournalLine."Serial No.":=''; //ICE RSK 5/5/22
                    ItemJournalLine."New Serial No.":=''; //ICE RSK 5/5/22
                end;
                //<
                ItemJournalLine.Insert;
                PostLine.Run(ItemJournalLine);
                ItemJournalClear.SetRange(ItemJournalClear."Journal Template Name", ItemJournalLine."Journal Template Name");
                ItemJournalClear.SetRange(ItemJournalClear."Journal Batch Name", ItemJournalLine."Journal Batch Name");
                if ItemJournalClear.Find('-')then repeat ItemJournalClear.Delete;
                    until ItemJournalClear.Next = 0;
            end;
        end;
    end;
    procedure PrintBOL()
    begin
        if not Confirm('Is Bill of Lading loaded in Printer?', false)then begin
            if not Confirm('Last Chance, Is Bill of Lading loaded in Printer?', false)then begin
                exit;
            end
            else
            begin
                BOL2.Reset();
                BOL2.SetRange(BOL2."Bill of Lading", Rec."Bill of Lading");
                if BOL2.FindFirst()then begin
                    REPORT.RunModal(50140, false, false, BOL2); // BOL Document
                    BOL2."BOL Printed":=true;
                    BOL2.Modify;
                end
                else
                    Error('Cannot find BOL %1', Rec."Bill of Lading");
            end;
        end
        else
        begin
            BOL2.Reset();
            BOL2.SetRange(BOL2."Bill of Lading", Rec."Bill of Lading");
            if BOL2.FindFirst()then begin
                REPORT.RunModal(50140, false, false, BOL2); // BOL Document
                BOL2."BOL Printed":=true;
                BOL2.Modify;
            end
            else
                Error('Cannot find BOL %1', Rec."Bill of Lading");
        end;
    end;
    procedure PrintLabels()
    var
        Printed: Boolean;
    begin
        if not BOL2.Get(Rec."Bill of Lading")then Error('Cannot find BOL %1', Rec."Bill of Lading");
        if not Confirm('Are Address Labels loaded in Printers?', false)then begin
            if not Confirm('Last Chance, are Address Labels loaded in Printers loaded in Printers?', false)then begin
                exit;
            end
            else
            begin
                LabelCount:=LabelsToPrint;
                BOL2.Reset();
                BOL2.SetRange(BOL2."Bill of Lading", Rec."Bill of Lading");
                if BOL2.FindFirst()then begin
                    repeat begin
                        LabelCount:=LabelCount - 1;
                        REPORT.RunModal(50015, false, false, BOL2); // Shipping Label
                    end until LabelCount = 0;
                    Printed:=true;
                    BOL2.Get(Rec."Bill of Lading");
                    BOL2."Label Printed":=Printed;
                    BOL2.Modify;
                end;
            end end
        else
        begin
            BOL2.Reset();
            BOL2.SetRange(BOL2."Bill of Lading", Rec."Bill of Lading");
            if not BOL2.FindFirst()then begin
                Error('Cannot find BOL %1', Rec."Bill of Lading");
                exit;
            end;
            LabelCount:=LabelsToPrint;
            if LabelCount > 0 then begin
                repeat begin
                    LabelCount:=LabelCount - 1;
                    REPORT.RunModal(50015, false, false, BOL2); // Shipping Label
                end until LabelCount = 0;
                Printed:=true;
            end
            else
            begin
                Printed:=false;
            end;
            BOL2.Get(Rec."Bill of Lading");
            BOL2."Label Printed":=Printed;
            BOL2.Modify;
        end;
    end;
    procedure ShChrgToBOLShChrg(ShipCharge: Enum ShippingCharge; var BOLShCharge: Enum BOLShipCharge)
    var
        BOLShCrg: Enum BOLShipCharge;
        ShCharge: Integer;
    begin
        ShCharge:=ShipCharge.AsInteger();
        BOLShCharge:=BOLShipCharge.FromInteger(ShipCharge.AsInteger());
    end;
}
