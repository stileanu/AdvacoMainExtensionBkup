codeunit 50198 ItemCheckLineSubscriber
{
    trigger OnRun()
    begin
    end;
    [EventSubscriber(ObjectType::Codeunit, Codeunit::"Item Jnl.-Check Line", 'OnAfterGetItem', '', true, true)]
    local procedure OnAfterGetItem(Item: Record Item; var ItemJournalLine: Record "Item Journal Line"; var IsHandled: Boolean)
    begin
        if ItemJournalLine."Gen. Prod. Posting Group" = '' then begin
            ItemJournalLine."Gen. Prod. Posting Group":=Item."Gen. Prod. Posting Group";
        end;
    end;
    var myInt: Integer;
}
