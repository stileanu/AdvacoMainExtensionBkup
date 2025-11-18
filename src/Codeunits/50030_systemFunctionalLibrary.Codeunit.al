codeunit 50030 systemFunctionalLibrary
{
    /*
    Procedures Library for System Functionality
    A) Determine if a user is part of a group or has a certain roll
    Procedures:
        1.  procedure setRollArray(aRoll: Code[20]; bRoll: Code[20]; cRoll: Code[20]; dRoll: Code[20]): Text
            upload an array with up to four user rolls to be tested against. aRoll..dRoll are code[20]
            OBSOLETE - Cancelled

        2.  procedure setGroupArray(aGroup: Code[20]; bGroup: Code[20]; cGroup: Code[20]; dGroup: Code[20]): Text
            upload an array with up to four user user groups to be tested against. aGroup..dGroup are code[20]

        3.  procedure getIfRoleId(orAnd: Boolean): Text
            orAnd is set as fasle for or-ed operation, and true for and-ed multiple rols setup in textRoll array.

    */
    trigger OnRun()
    begin
    end;
    local procedure getAccessControl(userSecurityId: Guid): Text;
    var
        // v 25.0 start
        Member: Record "Security Group Member Buffer";
        SecurityGroup: Codeunit "Security Group";
    // v 25.0 end
    begin
        // Clear pointer
        // v 25.0 start
        Clear(Member);
        SecurityGroup.GetMembers(Member);
        //Member.Reset();
        // v 25.0 end
        if not User.Get(userSecurityId)then begin
            exit(notSuchUser);
        end;
        Member.SetRange("User Security ID", User."User Security ID");
        if Member.Find('-')then exit(yesSuccess)
        else
            exit(notAccesCtrlRec);
    end;
    /*
    procedure setRollArray(aRoll: Code[20]; bRoll: Code[20]; cRoll: Code[20]; dRoll: Code[20]): Text
    var
        index: Integer;
    begin
        if (aRoll = '') and (bRoll = '') and (cRoll = '') and (dRoll = '') then
            exit(noElementsArray);
        index := 1;
        repeat
            case index of
                1:
                    textRoll[index] := aRoll;
                2:
                    textRoll[index] := bRoll;
                3:
                    textRoll[index] := cRoll;
                4:
                    textRoll[index] := dRoll;
            end;
            index += 1;
        until index > 4;

        CompressArray(textRoll);
        if ArrayLen(textRoll) = 0 then
            exit(noElementsArray);
    end;
    */
    procedure setGroupRollArray(aGroup: Code[20]; bGroup: Code[20]; cGroup: Code[20]; dGroup: Code[20]): Text var
        index: Integer;
    begin
        if(aGroup = '') and (bGroup = '') and (cGroup = '') and (dGroup = '')then exit(noElementsArray);
        index:=1;
        repeat case index of 1: textGroup[index]:=aGroup;
            2: textGroup[index]:=bGroup;
            3: textGroup[index]:=cGroup;
            4: textGroup[index]:=dGroup;
            end;
            index+=1;
        until index > 4;
        CompressArray(textGroup);
        if ArrayLen(textGroup) = 0 then exit(noElementsArray);
        exit(yesSuccess);
    end;
    procedure getIfRoleId(orAnd: Boolean): Text;
    // orAnd is set as fasle for or-ed operation, 
    // and true for and-ed multiple rols setup in textRoll array. 
    var
        locIndex: Integer;
        locResult: Boolean;
        locContFlag: Boolean;
    begin
        if orAnd then locResult:=true
        else
            locResult:=false;
        locIndex:=System.ArrayLen(textGroup);
        if locIndex = 0 then exit(noElementsArray);
        locIndex:=1;
        User.Get(UserSecurityId);
        Role.SetRange("User Security ID", User."User Security ID");
        if not Role.FindFirst()then exit(noRoleFound);
        repeat Role.FindFirst();
            case orAnd of true: begin
                if locResult then repeat if textGroup[locIndex] = Role."Role ID" then begin
                            locContFlag:=false;
                            locResult:=true;
                        end;
                        if Role.Next() = 0 then begin
                            locResult:=false;
                            locContFlag:=false;
                        end;
                    until not locContFlag;
            end;
            false: begin
                if not locResult then repeat if textGroup[locIndex] = Role."Role ID" then begin
                            locContFlag:=false;
                            locResult:=true;
                        end;
                        if Role.Next() = 0 then begin
                            locResult:=false;
                            locContFlag:=false;
                        end;
                    until locContFlag;
            end;
            end;
            locIndex+=1;
        //review  
        until locIndex = 0;
    /*
        User.Get(UserSecurityId);  
        //Member.CalcFields("User Name");  
        Ok2 := true; 
        Member.SetRange("User Security ID", User."User Security ID");
        if Member.Find('-') then begin 
            repeat
                if (Member."Role ID" = 'ADV-SALES') or (Member."Role ID" = 'SUPER') then
                    Ok2 := false; 
            until Member.Next = 0;
        end;
        */
    end;
    procedure getIfSingleRoleId(RoleId: Code[20]; var txtAnswer: Text): Boolean begin
        User.Get(UserSecurityId);
        Role.SetRange("User Security ID", User."User Security ID");
        if not Role.FindFirst()then begin
            txtAnswer:=StrSubstNo(notAccesCtrlRec, RoleId);
            exit(false);
        end;
        repeat if RoleId = Role."Role ID" then begin
                txtAnswer:=yesSuccess;
                exit(true);
            end;
        until Role.Next() = 0;
        txtAnswer:=StrSubstNo(noRoleFound, RoleId);
        exit(false);
    end;
    procedure getIfSingleGroupId(GroupId: Code[20]; var txtAnswer: Text): Boolean var
        // v 25.0 start
        Member: Record "Security Group Member Buffer";
        SecurityGroup: Codeunit "Security Group";
    // v 25.0 end
    begin
        User.Get(UserSecurityId);
        // v 25.0 start
        SecurityGroup.GetMembers(Member);
        // v 25.0 end
        Member.SetRange("User Security ID", User."User Security ID");
        // v 25.0 start
        //Member.Setrange("User Group Code", GroupId); //ICE RSK 12/3/20
        Member.Setrange("Security Group Code", GroupId);
        // v 25.0 end    
        if not Member.FindFirst()then begin
            txtAnswer:=StrSubstNo(notAccesGroupRec, GroupId);
            exit(false);
        end;
        repeat // v 25.0 start
            //if GroupId = Member."User Group Code" then begin
            if GroupId = Member."Security Group Code" then begin
                // v 25.0 end
                txtAnswer:=yesSuccess;
                exit(true);
            end;
        until Role.Next() = 0;
        txtAnswer:=StrSubstNo(noRoleFound, GroupId);
        exit(false);
    end;
    var // v 25.0 start
    //Member: Record "Security Group Member Buffer";
    //Member: Record "User Group Member";
    // v 25.0 end
    Role: Record "Access Control";
    User: Record User;
    //textRoll: array[4] of Code[20];
    textGroup: array[4]of Code[20];
    notSuchUser: Label 'No such user (%1).';
    notAccesCtrlRec: Label 'User access not setup (%1).';
    notAccesGroupRec: Label 'User group not setup (%1).';
    noElementsArray: Label 'Group/Rolls Array empty.';
    noRoleFound: Label 'User is not set for the role %1.';
    noGroupFound: Label 'User is not set for the group %1.';
    yesSuccess: Label 'OK';
//tRetValue: enum eRet;
/*
        procedure ClearSerialNo_(DocType: Integer; SourceRefNo: Integer; ItemNo: Code[20]): Boolean
        var
            ReservEntry: Record "Reservation Entry";

        begin
            ReservEntry.Reset();
            ReservEntry.SetRange("Source Type", DocType);
            ReservEntry.SetRange("Source Ref. No.", SourceRefNo);
            ReservEntry.SetRange("Item No.", ItemNo);

            if ReservEntry.FindSet() then begin
                // if entries found, delete them
                ReservEntry.DeleteAll();
                exit(true);
            end;

            // did not find entries
            exit(false);

        end;

        procedure SetSerialNo_(DocType: Integer; SalesDoc: Record "Sales Line"; PurchDoc: Record "Purchase Line"; var SerialNo: Code[20]): Boolean
        var
            entryNo: Integer;
            ReservEntry: Record "Reservation Entry";
            PurchMessage: Label 'Purcase Reservation Entry not implemented. Contact Intelice.';

        begin
            Clear(ReservEntry);
            ReservEntry.Reset();
            ReservEntry.FindLast();
            entryNo := ReservEntry."Entry No." + 1;
            ReservEntry.Init();
            ReservEntry."Entry No." := entryNo;

            case DocType of

                Database::"Sales Line":
                    begin
                        ReservEntry.Positive := false;
                        ReservEntry."Item No." := SalesDoc."No.";
                        ReservEntry."Location Code" := SalesDoc."Location Code";
                        ReservEntry.Validate("Quantity (Base)", SalesDoc."Quantity (Base)");
                        //??? - should be simple Quantity??
                        ReservEntry."Reservation Status" := ReservEntry."Reservation Status"::Surplus;
                        ReservEntry."Creation Date" := WorkDate();
                        ReservEntry."Shipment Date" := SalesDoc."Shipment Date";
                        ReservEntry."Source Type" := DocType;
                        ReservEntry."Source Subtype" := 1;
                        ReservEntry."Source ID" := SalesDoc."Document No.";
                        ReservEntry."Source Ref. No." := SalesDoc."Line No.";
                        ReservEntry."Created By" := UserId;
                        //ReservEntry.Quantity := SalesDoc.Quantity;
                        ReservEntry."Qty. per Unit of Measure" := SalesDoc."Qty. per Unit of Measure";
                        ReservEntry."Disallow Cancellation" := false;
                        ReservEntry.Correction := false;
                        ReservEntry."Item Tracking" := ReservEntry."Item Tracking"::"Serial No.";
                        ReservEntry."Untracked Surplus" := false;

                        ReservEntry.Insert();
                    end;

                Database::"Purchase Line":
                    begin
                        Error(PurchMessage);
                    end;


            end;
        end;
        */
}
