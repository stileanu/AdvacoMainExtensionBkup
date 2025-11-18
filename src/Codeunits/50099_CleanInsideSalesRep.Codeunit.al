codeunit 50099 CleanInsideSalesRep
{
    //InherentEntitlements = X;
    //InherentPermissions = X;
    Permissions = tabledata "Ship-to Address"=RM;
    EventSubscriberInstance = Manual;

    trigger OnRun()
    begin
        ShipToAddr.Reset();
        ShipToAddr.SetRange("Inside Sales", 'JHS');
        if ShipToAddr.FindSet()then begin
            Message('Found %1 records with Inside Sales set to JHS', ShipToAddr.Count());
            repeat ShipToAddr.Validate("Inside Sales", '');
                ShipToAddr.Modify(true);
            until ShipToAddr.Next() = 0;
        end;
    end;
    var ShipToAddr: Record "Ship-to Address";
}
