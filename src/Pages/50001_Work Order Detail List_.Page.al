page 50001 "Work Order Detail List"
{
    // 2011_06_09 ADV
    //   Added "Tool ID" field to the form.
    // 2011_08_25 ADV
    //   Added "Order Adjustment" and "Quote Price" controls
    // 2011_09_01 ADV
    //   Allow only sales to see those two fields
    // 2011_11_25 ADV
    //   Added "Labor Hours Quoted" and "Current Reg Hours Used" fields to the form. (Warren's Req.)
    // 2012_02_13 ADV
    //   Created a second Tablebox for power users (Kaye, Admin) to display certain fields.
    // 2012_02_29 ADV
    //   Eliminated second box. It do not allow Copy and Paste from second TableBox.
    //   Rewritten the code to use one TableBox and hide the columns.
    // 2012_08_26 ADV
    //   Made Diagnosis field visible for everyone.
    // 2016_02_27 ADV
    //   Added new column - <Initial Order Type> to show the original Order Type field.
    DeleteAllowed = false;
    Editable = false;
    InsertAllowed = false;
    ModifyAllowed = false;
    PageType = List;
    CardPageId = "Work Order Detail";
    SourceTable = WorkOrderDetail;

    layout
    {
        area(content)
        {
            repeater(Group)
            {
                field("Work Order No."; Rec."Work Order No.")
                {
                    ApplicationArea = All;
                //TableRelation = WorkOrderDetail."Work Order No.";
                }
                field("Customer ID"; Rec."Customer ID")
                {
                    ApplicationArea = All;
                }
                field("Work Order Master No."; Rec."Work Order Master No.")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Model No."; Rec."Model No.")
                {
                    ApplicationArea = All;
                }
                field("Serial No."; Rec."Serial No.")
                {
                    ApplicationArea = All;
                }
                field("Customer Part No."; Rec."Customer Part No.")
                {
                    ApplicationArea = All;
                }
                field("Customer PO No."; Rec."Customer PO No.")
                {
                    ApplicationArea = All;
                }
                field("Work Order Date"; Rec."Work Order Date")
                {
                    ApplicationArea = All;
                }
                field("Order Type"; Rec."Order Type")
                {
                    ApplicationArea = All;
                }
                field("Initial Order Type"; Rec."Initial Order Type")
                {
                    ApplicationArea = All;
                }
                field("REC Date In"; Rec."Receive Date")
                {
                    ApplicationArea = All;
                    Caption = 'Receive Date In';
                    Lookup = false;
                    DrillDown = false;
                }
                field("Ship Date"; Rec."Ship Date")
                {
                    ApplicationArea = All;
                }
                field("Tool ID"; Rec."Tool ID")
                {
                    ApplicationArea = All;
                }
                field(QuotePrice; QuotePrice)
                {
                    ApplicationArea = All;
                    Caption = 'Quote Price';
                    Visible = QuotePriceVisible;
                }
                field("Order Adj."; Rec."Order Adj.")
                {
                    ApplicationArea = All;
                    Visible = OrderAdjVisible;
                }
                field("Labor Hours Quoted"; Rec."Labor Hours Quoted")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field("Current Reg Hours Used"; Rec."Current Reg Hours Used")
                {
                    ApplicationArea = All;
                    Visible = false;
                }
                field(Notes; Rec.Notes)
                {
                    ApplicationArea = All;
                    Visible = NotesVisible;
                }
                field(Diagnosis; Rec.Diagnosis)
                {
                    ApplicationArea = All;
                    Visible = DiagnVisible;
                }
                // 2025_06_17 ver.1.0.0.102 Advaco PO Value
                field("PO Value"; Rec."PO Value")
                {
                    ApplicationArea = All;
                    Caption = 'PO Value';
                    Visible = false; // Set to false if you want to hide it by default
                }
                // ver.1.0.0.116 - ITDEV 11/17/2025 Adding PO Date field
                field("PO Date"; Rec."PO Date")
                {
                    ApplicationArea = All;
                    Caption = 'PO Date';
                    Visible = true; // Made visible by default
                }
                // ver.1.0.0.115 - IT 11122025 Adding PO Due Date field
                field("PO Due Date"; Rec."PO Due Date")
                {
                    ApplicationArea = All;
                    Caption = 'PO Due Date';
                    Visible = false; // Set to false if you want to hide it by default
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action("Current &Status")
            {
                ApplicationArea = All;
                Caption = 'Current &Status';

                trigger OnAction()
                begin
                    WOD.SetRange(WOD."Work Order No.", Rec."Work Order No.");
                    PAGE.Run(50007, WOD);
                end;
            }
            action("&Parts List")
            {
                ApplicationArea = All;
                Caption = '&Parts List';

                trigger OnAction()
                begin
                    Parts.SetRange(Parts."Work Order No.", Rec."Work Order No.");
                    PAGE.Run(50005, Parts);
                end;
            }
        }
    }
    trigger OnAfterGetCurrRecord()
    var
        AccessControl: Record "Access Control";
        Ok: Boolean;
        User: Record User;
    begin
        lADminIT:=false;
    ///--! Permission level check code. 
     //User.Get(UserSecurityId);
    //User.SetRange("User Security ID", User."User Security ID");
    //Member.SetRange("User Security ID", User."User Security ID");
    //lAdminIT := SysFunctions.getIfSingleGroupId(AcctCode, txtAnswer);
    //if not lAdminIT then
    //    lAdminIT := SysFunctions.getIfSingleRoleId(Permiss, txtAnswer);
    //IF NOT ((USERID = 'KAYE') OR (USERID = 'ADMIN')) THEN BEGIN
    /*if not (UserId = 'KAYE') then begin
            NotesVisible := false;
            // 2013_08_26 Start
            //CurrForm.Diagnosis.VISIBLE := FALSE;
            // 2013_08_26 End
        end;
       
        if not lAdminIT then begin
            NotesVisible := false;
            DiagnVisible := false;
            QuotePriceVisible := false;
            OrderAdjVisible := false;
        end;
         */
    /*
        // 2011_09_01 - Start
        if OK then begin
            QuotePriceVisible := false;
            OrderAdjVisible := false;
        end;
        // 2011_08_25 ADV: Start
        */
    end;
    trigger OnAfterGetRecord()
    var
        AccessControl: Record "Access Control";
        Ok: Boolean;
        User: Record User;
    begin
        /*
        lADminIT := false;

        ///--! Permission level check code. 
        User.Get(UserSecurityId);
        User.SetRange("User Security ID", User."User Security ID");
        //Member.SetRange("User Security ID", User."User Security ID");

        lAdminIT := SysFunctions.getIfSingleGroupId(AcctCode, txtAnswer);
        if not lAdminIT then
            lAdminIT := SysFunctions.getIfSingleRoleId(Permiss, txtAnswer);

        //IF NOT ((USERID = 'KAYE') OR (USERID = 'ADMIN')) THEN BEGIN
        /*
        if not (UserId = 'KAYE') then begin
            NotesVisible := false;
            // 2013_08_26 Start
            //CurrForm.Diagnosis.VISIBLE := FALSE; 
            // 2013_08_26 End
        end;
        
        // 2011_09_01 - Start
        if not lAdminIT then begin
            NotesVisible := false;
            DiagnVisible := false;
            QuotePriceVisible := false;
            OrderAdjVisible := false;
        end else begin
            */
        // 2011_08_25 ADV: Start
        QuotePrice:=0;
        Rec.CalcFields("Original Parts Price", "Original Labor Price");
        if Rec.Quote = Rec.Quote::Accepted then begin
            QuotePrice:=Rec."Original Parts Price" + Rec."Original Labor Price" + Rec."Order Adj.";
            Rec."PO Value":=QuotePrice;
        end;
        if Rec.Quote = Rec.Quote::"Not Repairable" then begin
            QuotePrice:=Rec."Unrepairable Charge";
            Rec."PO Value":=QuotePrice;
        end;
    // 2011_08_25 ADV: End
    //end;
    // 2011_09_01 - End
    end;
    trigger OnOpenPage()
    var
        AccessControl: Record "Access Control";
        Ok: Boolean;
        User: Record User;
    begin
        lADminIT:=false;
        //lSalesGroup := false;
        //lShipGroup := false;
        ///--! Permission level check code. 
        User.Get(UserSecurityId);
        User.SetRange("User Security ID", User."User Security ID");
        //Member.SetRange("User Security ID", User."User Security ID");
        lAdminIT:=SysFunctions.getIfSingleGroupId(AcctCode, txtAnswer);
        if not lAdminIT then lAdminIT:=SysFunctions.getIfSingleRoleId(Permiss, txtAnswer);
        lSalesCode:=SysFunctions.getIfSingleGroupId(SalesCode, txtAnswer);
        if lAdminIT then begin
            NotesVisible:=true;
            DiagnVisible:=true;
            OrderAdjVisible:=true;
            QuotePriceVisible:=true;
        end
        else if lSalesCode then begin
                NotesVisible:=false;
                DiagnVisible:=false;
                OrderAdjVisible:=true;
                QuotePriceVisible:=true;
            end
            else
            begin
                NotesVisible:=false;
                DiagnVisible:=false;
                OrderAdjVisible:=false;
                QuotePriceVisible:=false;
            end;
    // 2011_09_01 - Start 
    /*
        OK := true;
        Member.CalcFields("User Name");
        Member.SetRange(Member."User Name", UserId);

        if Member.Find('-') then begin
            repeat
                if (Member."Role ID" = 'ADV-SALES') or (Member."Role ID" = 'SUPER') then
                    OK := false;
            until Member.Next = 0;
        end;

        //IF NOT ((USERID = 'KAYE') OR (USERID = 'ADMIN')) THEN BEGIN
        if not (UserId = 'KAYE') then begin
            NotesVisible := false;
            // 2013_08_26 Start
            //CurrForm.Diagnosis.VISIBLE := FALSE;
            // 2013_08_26 End
        end;

        if not OK then begin
            OrderAdjVisible := true;
            QuotePriceVisible := true;
        end;
        // 2011_09_01 - End
        */
    end;
    var Parts: Record Parts;
    WOD: Record WorkOrderDetail;
    QuotePrice: Decimal;
    Member: Record "Access Control";
    OK: Boolean;
    NotesVisible: Boolean;
    OrderAdjVisible: Boolean;
    QuotePriceVisible: Boolean;
    DiagnVisible: Boolean;
    SysFunctions: Codeunit systemFunctionalLibrary;
    txtAnswer: Text[120];
    lAdminIT: Boolean;
    AcctCode: Label 'ADVACO IT ADMIN';
    SalesCode: Label 'ADVACO SALES';
    lSalesCode: Boolean;
    Permiss: Label 'SUPER';
}
