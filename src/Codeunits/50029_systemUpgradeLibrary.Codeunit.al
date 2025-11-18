codeunit 50029 systemUpgradeLibrary
{
    //ver.24.0 - new codeunit
    trigger OnRun()
    begin
    end;
    procedure InitSalesHeaderRecord(var SalesHeader: Record "Sales Header");
    //ver.24.0 - new function
    begin
        SalesSetup.Get();
        if(SalesHeader."No. Series" <> '') and (SalesSetup."Invoice Nos." = SalesSetup."Posted Invoice Nos.")then SalesHeader."Posting No. Series":=SalesHeader."No. Series"
        else if NoSeriesMgt.IsAutomatic(SalesSetup."Posted Invoice Nos.")then SalesHeader."Posting No. Series":=SalesSetup."Posted Invoice Nos.";
        if SalesSetup."Shipment on Invoice" then if NoSeriesMgt.IsAutomatic(SalesSetup."Posted Shipment Nos.")then SalesHeader."Shipping No. Series":=SalesSetup."Posted Shipment Nos.";
    //Ver.24.0 - not needed/creates error
    //SalesHeader.Modify();
    end;
    var SalesLine: Record "Sales Line";
    //ver.24.0
    //NoSeriesMgt: Codeunit NoSeriesManagement;
    NoSeriesMgt: Codeunit "No. Series";
    SalesSetup: Record "Sales & Receivables Setup";
}
