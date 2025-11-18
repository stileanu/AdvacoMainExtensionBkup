codeunit 50034 Item_EventSubscriber
{
    trigger OnRun()
    begin
    end;
    [EventSubscriber(ObjectType::Page, Page::"Assembly BOM", 'OnBeforeCheckMandatoryRecFieldsBeforePageInsert', '', false, false)]
    // Ver. 1.0.0.88 ITDEV 8/28/2024
    local procedure OnBeforeCheckMandatoryRecFieldsBeforePageInsert(var BOMComponent: Record "BOM Component"; var IsHandled: Boolean)
    begin
        if BOMComponent."Quantity per" = 0 then IsHandled:=true;
    end;
    var myInt: Integer;
}
