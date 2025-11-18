table 50022 "Item Link"
{
    DataClassification = ToBeClassified;

    fields
    {
        field(1; "Parent Item"; Code[20])
        {
            DataClassification = ToBeClassified;
            Caption = 'Parent Item';
            NotBlank = true;
            TableRelation = Item."No.";
        }
        field(2; "Parent Name"; Text[100])
        {
            //DataClassification = ToBeClassified;
            FieldClass = FlowField;
            CalcFormula = Lookup(Item.Description WHERE("No."=FIELD("Parent Item")));
        }
        // 0 - Parent; 1- Child
        field(3; "Rec. Type"; Integer)
        {
            DataClassification = ToBeClassified;
        }
        field(4; Blocked; Boolean)
        {
            DataClassification = ToBeClassified;

            trigger OnValidate()
            begin
                if Blocked then begin
                    Rec."Date blocked":=Today;
                    Rec."Blocked by":=UserId;
                end
                else
                Begin
                    Rec."Date blocked":=0D;
                    Rec."Blocked by":='';
                end;
            end;
        }
        field(6; "Date Blocked"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(8; "Blocked by"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(10; "Child Item"; Code[20])
        {
            DataClassification = ToBeClassified;
            TableRelation = Item."No.";

            trigger OnValidate()
            begin
                if Rec."Child Item" <> xRec."Child Item" then Rec."Child Name":=GetItemName(Rec."Child Item");
            end;
        }
        field(11; "Child Name"; Text[100])
        {
            //DataClassification = ToBeClassified;
            Caption = 'Child Item';
            FieldClass = FlowField;
            CalcFormula = Lookup(Item.Description WHERE("No."=FIELD("Child Item")));
        }
        // ------------------ Parent Group -----------------
        field(30; decParent_Inventory; Decimal)
        {
            CalcFormula = Sum("Item Ledger Entry".Quantity WHERE("Item No."=FIELD("Parent Item"), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Unit of Measure Code"=FIELD("Unit of Measure Filter")));
            Caption = 'Inventory';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(31; decParent_OpenPOQty; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Purchase Line"."Outstanding Qty. (Base)" WHERE("Document Type"=CONST(Order), Type=CONST(Item), "No."=FIELD("Parent Item"), "Shortcut Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Shortcut Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Expected Receipt Date"=FIELD("Date Filter"), "Unit of Measure Code"=FIELD("Unit of Measure Filter")));
            Caption = 'Parent Qty. on Purch. Order';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(32; decParent_ResQtyOnPurchOrders; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Reservation Entry"."Quantity (Base)" WHERE("Item No."=FIELD("Parent Item"), "Source Type"=CONST(39), "Source Subtype"=CONST("1"), "Reservation Status"=CONST(Reservation), "Location Code"=FIELD("Location Filter"), "Variant Code"=FIELD("Variant Filter"), "Expected Receipt Date"=FIELD("Date Filter")));
            Caption = 'Parent Reserved Qty. on Purch. Orders';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(33; decParent_QtyOnPurchOrder; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Purchase Line"."Outstanding Qty. (Base)" WHERE("Document Type"=CONST(Order), Type=CONST(Item), "No."=FIELD("Child Item"), "Shortcut Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Shortcut Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Expected Receipt Date"=FIELD("Date Filter"), "Unit of Measure Code"=FIELD("Unit of Measure Filter")));
            Caption = 'Parent Qty. on Purch. Order';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(34; decParent_ResevedQtyOnInv; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Reservation Entry"."Quantity (Base)" WHERE("Item No."=FIELD("Parent Item"), "Source Type"=CONST(32), "Source Subtype"=CONST("0"), "Reservation Status"=CONST(Reservation), "Location Code"=FIELD("Location Filter"), "Variant Code"=FIELD("Variant Filter")));
            Caption = 'Parent Reserved Qty. on Inventory';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        // ------------------ Child Group -----------------
        field(40; decChild_Inventory; Decimal)
        {
            CalcFormula = Sum("Item Ledger Entry".Quantity WHERE("Item No."=FIELD("Parent Item"), "Global Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Global Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Unit of Measure Code"=FIELD("Unit of Measure Filter")));
            Caption = 'Inventory';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(41; decChild_OpenPOQty; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Purchase Line"."Outstanding Qty. (Base)" WHERE("Document Type"=CONST(Order), Type=CONST(Item), "No."=FIELD("Parent Item"), "Shortcut Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Shortcut Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Expected Receipt Date"=FIELD("Date Filter"), "Unit of Measure Code"=FIELD("Unit of Measure Filter")));
            Caption = 'Parent Qty. on Purch. Order';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(42; decChild_ResQtyOnPurchOrders; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Reservation Entry"."Quantity (Base)" WHERE("Item No."=FIELD("Parent Item"), "Source Type"=CONST(39), "Source Subtype"=CONST("1"), "Reservation Status"=CONST(Reservation), "Location Code"=FIELD("Location Filter"), "Variant Code"=FIELD("Variant Filter"), "Expected Receipt Date"=FIELD("Date Filter")));
            Caption = 'Parent Reserved Qty. on Purch. Orders';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(43; decChild_QtyOnPurchOrder; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Purchase Line"."Outstanding Qty. (Base)" WHERE("Document Type"=CONST(Order), Type=CONST(Item), "No."=FIELD("Child Item"), "Shortcut Dimension 1 Code"=FIELD("Global Dimension 1 Filter"), "Shortcut Dimension 2 Code"=FIELD("Global Dimension 2 Filter"), "Location Code"=FIELD("Location Filter"), "Drop Shipment"=FIELD("Drop Shipment Filter"), "Variant Code"=FIELD("Variant Filter"), "Expected Receipt Date"=FIELD("Date Filter"), "Unit of Measure Code"=FIELD("Unit of Measure Filter")));
            Caption = 'Parent Qty. on Purch. Order';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        field(44; decChild_ResevedQtyOnInv; Decimal)
        {
            AccessByPermission = TableData "Purch. Rcpt. Header"=R;
            CalcFormula = Sum("Reservation Entry"."Quantity (Base)" WHERE("Item No."=FIELD("Parent Item"), "Source Type"=CONST(32), "Source Subtype"=CONST("0"), "Reservation Status"=CONST(Reservation), "Location Code"=FIELD("Location Filter"), "Variant Code"=FIELD("Variant Filter")));
            Caption = 'Parent Reserved Qty. on Inventory';
            DecimalPlaces = 0: 5;
            Editable = false;
            FieldClass = FlowField;
        }
        //--------------- Filter Group ---------------
        field(64; "Date Filter"; Date)
        {
            Caption = 'Date Filter';
            FieldClass = FlowFilter;
        }
        field(65; "Global Dimension 1 Filter"; Code[20])
        {
            CaptionClass = '1,3,1';
            Caption = 'Global Dimension 1 Filter';
            FieldClass = FlowFilter;
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No."=CONST(1));
        }
        field(66; "Global Dimension 2 Filter"; Code[20])
        {
            CaptionClass = '1,3,2';
            Caption = 'Global Dimension 2 Filter';
            FieldClass = FlowFilter;
            TableRelation = "Dimension Value".Code WHERE("Global Dimension No."=CONST(2));
        }
        field(67; "Location Filter"; Code[10])
        {
            Caption = 'Location Filter';
            FieldClass = FlowFilter;
            TableRelation = Location;
        }
        field(68; "Drop Shipment Filter"; Boolean)
        {
            AccessByPermission = TableData "Drop Shpt. Post. Buffer"=R;
            Caption = 'Drop Shipment Filter';
            FieldClass = FlowFilter;
        }
        field(69; "Variant Filter"; Code[10])
        {
            Caption = 'Variant Filter';
            FieldClass = FlowFilter;
            TableRelation = "Item Variant".Code WHERE("Item No."=FIELD("Child Item"));
        }
        field(70; "Unit of Measure Filter"; Code[10])
        {
            Caption = 'Unit of Measure Filter';
            FieldClass = FlowFilter;
            TableRelation = "Unit of Measure";
        }
        //----------- Log Group --------------------------- 
        field(115; "Date Created"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(116; "Created by"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
        field(117; "Date Modified"; Date)
        {
            DataClassification = ToBeClassified;
        }
        field(118; "Modified by"; Code[20])
        {
            DataClassification = ToBeClassified;
        }
    }
    keys
    {
        key(PK; "Parent Item", "Child Item")
        {
            Clustered = true;
        }
    }
    trigger OnInsert()
    begin
        Rec."Parent Name":=GetItemName(Rec."Parent Item");
        Rec."Child Name":=GetItemName(Rec."Child Item");
        Rec."Date Created":=Today;
        Rec."Created By":=UserId;
        Blocked:=false;
    end;
    trigger OnModify()
    begin
        Rec."Date Modified":=Today;
        Rec."Modified By":=UserId;
    end;
    trigger OnDelete()
    begin
    end;
    trigger OnRename()
    begin
    end;
    var PItemCode: Code[20];
    PItem: Record Item;
    CItem: Record Item;
    GItem: Record Item;
    local procedure GetItemName(ItemNo: Code[20]): Text[100]begin
        GItem.Reset();
        if GItem.Get(ItemNo)then exit(GItem.Description)
        else
            exit('');
    end;
}
