codeunit 50299 "Test Unified Cert List"
{
    trigger OnRun()
    var
        TaxExemptCert: Record "Tax Exempt Certificate";
        UnifiedPage: Page "Unified Tax Exempt Cert. List";
    begin
        Message('Testing Document Upload Functionality...');
        // Test if we can find certificates with documents
        TaxExemptCert.Reset();
        if TaxExemptCert.FindSet()then repeat if TaxExemptCert."Certificate Document".HasValue then Message('Found certificate %1 with document: %2', TaxExemptCert."Certificate No.", TaxExemptCert."Document File Name");
            until TaxExemptCert.Next() = 0;
        Message('Opening Unified Certificate List...');
        UnifiedPage.Run();
        Message('Test completed.');
    end;
}
