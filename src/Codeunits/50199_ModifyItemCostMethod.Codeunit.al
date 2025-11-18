codeunit 50199 ModifyItemCostMethod
{
    Permissions = tabledata Item=rm;

    trigger OnRun()
    begin
        GetItemNo.SetDialogValueType(SetType::Item, false);
        if GetItemNo.RunModal() = Action::OK then GetItemNo.GetWorkOrderNo_(ItemCode)
        else
            exit;
        // ver 1.0.0.44    
        // Changed code to modify any method to Specific in case there is an "Item Tracking Code"
        if Item.Get(ItemCode)then begin
            if Item."Item Tracking Code" = 'SERIALNO' then if Item."Costing Method" <> Item."Costing Method"::Specific then begin
                    Item."Costing Method":=Item."Costing Method"::Specific;
                    Item.Modify(false);
                end end
        else
            Message('Item %1 not found', ItemCode);
    end;
    var Item: Record Item;
    GetItemNo: Page GetValueDialog;
    ItemCode: Code[20];
    SetType: Enum ValueType;
}
