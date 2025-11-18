page 50271 "Ship-To Tax Exempt Admin Edit"
{
    ApplicationArea = All;
    Caption = 'Ship-To Tax Exempt Certificates - Full Admin Edit';
    PageType = List;
    SourceTable = "Ship-to Tax Exempt Certificate";
    UsageCategory = Administration;
    CardPageID = "Ship-to Tax Exempt Cert. Card";

    layout
    {
        area(content)
        {
            repeater(General)
            {
                field("Entry No."; Rec."Entry No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Unique entry number for the tax exempt certificate';
                }
                field("Customer No."; Rec."Customer No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Customer number associated with the certificate';
                }
                field("Ship-to Code"; Rec."Ship-to Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Ship-to address code';
                }
                field("Certificate No."; Rec."Certificate No.")
                {
                    ApplicationArea = All;
                    ToolTip = 'Certificate number';
                }
                field("Issuing Authority"; Rec."Issuing Authority")
                {
                    ApplicationArea = All;
                    ToolTip = 'Tax authority that issued the certificate';
                }
                field("Authority State"; Rec."Authority State")
                {
                    ApplicationArea = All;
                    ToolTip = 'State where the certificate was issued';
                }
                field("Issue Date"; Rec."Issue Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Date when the certificate was issued';
                }
                field("Expiration Date"; Rec."Expiration Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Date when the certificate expires';
                }
                field("Status"; Rec."Status")
                {
                    ApplicationArea = All;
                    ToolTip = 'Current status of the certificate';
                }
                field("Verification Date"; Rec."Verification Date")
                {
                    ApplicationArea = All;
                    ToolTip = 'Date when the certificate was verified';
                }
                field("Verified By"; Rec."Verified By")
                {
                    ApplicationArea = All;
                    ToolTip = 'User who verified the certificate';
                }
                field("Document File Name"; Rec."Document File Name")
                {
                    ApplicationArea = All;
                    ToolTip = 'Name of the uploaded certificate document';
                }
                field("Is Expired"; Rec."Is Expired")
                {
                    ApplicationArea = All;
                    ToolTip = 'Indicates if the certificate has expired';
                }
                field("Certificate Type"; Rec."Certificate Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Type of tax exempt certificate';
                }
                field("Exemption Type"; Rec."Exemption Type")
                {
                    ApplicationArea = All;
                    ToolTip = 'Type of tax exemption';
                }
                field("Tax Area Code"; Rec."Tax Area Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Tax area code';
                }
                field("Tax Jurisdiction Code"; Rec."Tax Jurisdiction Code")
                {
                    ApplicationArea = All;
                    ToolTip = 'Tax jurisdiction code';
                }
            }
        }
    }
    actions
    {
        area(processing)
        {
            group(Documents)
            {
                Caption = 'Document Management';

                action(UploadDocument)
                {
                    ApplicationArea = All;
                    Caption = 'Upload Certificate Document';
                    ToolTip = 'Upload a certificate document file.';
                    Image = Import;

                    trigger OnAction()
                    var
                        FileFilter: Text;
                        FileName: Text;
                        TempBlob: Codeunit "Temp Blob";
                        InStream: InStream;
                        OutStream: OutStream;
                    begin
                        FileFilter:='PDF Files (*.pdf)|*.pdf|Image Files (*.jpg;*.jpeg;*.png;*.gif;*.bmp)|*.jpg;*.jpeg;*.png;*.gif;*.bmp|All Files (*.*)|*.*';
                        if UploadIntoStream('Select Certificate Document', '', FileFilter, FileName, InStream)then begin
                            TempBlob.CreateOutStream(OutStream);
                            CopyStream(OutStream, InStream);
                            TempBlob.CreateInStream(InStream);
                            Rec."Certificate Document".ImportStream(InStream, FileName);
                            Rec."Document File Name":=FileName;
                            Rec.Modify(true);
                            Message('Document uploaded successfully.');
                        end;
                    end;
                }
                action(DownloadDocument)
                {
                    ApplicationArea = All;
                    Caption = 'Download Certificate Document';
                    ToolTip = 'Download the uploaded certificate document.';
                    Image = Export;
                    Enabled = (Rec."Document File Name" <> '');

                    trigger OnAction()
                    var
                        TempBlob: Codeunit "Temp Blob";
                        OutStream: OutStream;
                        InStream: InStream;
                    begin
                        if Rec."Document File Name" = '' then begin
                            Message('No document is available for download.');
                            exit;
                        end;
                        TempBlob.CreateOutStream(OutStream);
                        Rec."Certificate Document".ExportStream(OutStream);
                        TempBlob.CreateInStream(InStream);
                        DownloadFromStream(InStream, '', '', '', Rec."Document File Name");
                    end;
                }
                action(DeleteDocument)
                {
                    ApplicationArea = All;
                    Caption = 'Delete Certificate Document';
                    ToolTip = 'Delete the uploaded certificate document.';
                    Image = Delete;
                    Enabled = (Rec."Document File Name" <> '');

                    trigger OnAction()
                    begin
                        if Confirm('Are you sure you want to delete the certificate document?')then begin
                            Clear(Rec."Certificate Document");
                            Rec."Document File Name":='';
                            Rec.Modify(true);
                            Message('Document deleted successfully.');
                        end;
                    end;
                }
            }
            group(StatusMgmt)
            {
                Caption = 'Status Management';

                action(MarkVerified)
                {
                    ApplicationArea = All;
                    Caption = 'Mark as Verified';
                    ToolTip = 'Mark the certificate as verified.';
                    Image = Approve;

                    trigger OnAction()
                    begin
                        Rec.Status:=Rec.Status::Verified;
                        Rec."Verification Date":=Today;
                        Rec."Verified By":=UserId;
                        Rec.Modify(true);
                        Message('Certificate marked as verified.');
                    end;
                }
                action(MarkPending)
                {
                    ApplicationArea = All;
                    Caption = 'Mark as Pending';
                    ToolTip = 'Mark the certificate as pending verification.';
                    Image = Process;

                    trigger OnAction()
                    begin
                        Rec.Status:=Rec.Status::Pending;
                        Clear(Rec."Verification Date");
                        Clear(Rec."Verified By");
                        Rec.Modify(true);
                        Message('Certificate marked as pending verification.');
                    end;
                }
                action(MarkExpired)
                {
                    ApplicationArea = All;
                    Caption = 'Mark as Expired';
                    ToolTip = 'Mark the certificate as expired.';
                    Image = Cancel;

                    trigger OnAction()
                    begin
                        Rec.Status:=Rec.Status::Expired;
                        Clear(Rec."Verification Date");
                        Clear(Rec."Verified By");
                        Rec.Modify(true);
                        Message('Certificate marked as expired.');
                    end;
                }
            }
            group(NavActions)
            {
                Caption = 'Navigation';

                action(OpenCustomer)
                {
                    ApplicationArea = All;
                    Caption = 'Open Customer Card';
                    ToolTip = 'Open the customer card for this certificate.';
                    Image = Customer;
                    Enabled = (Rec."Customer No." <> '');

                    trigger OnAction()
                    var
                        Customer: Record Customer;
                    begin
                        if Customer.Get(Rec."Customer No.")then Page.RunModal(Page::"Customer Card", Customer);
                    end;
                }
                action(OpenShipToAddress)
                {
                    ApplicationArea = All;
                    Caption = 'Open Ship-to Address';
                    ToolTip = 'Open the ship-to address for this certificate.';
                    Image = Shipment;
                    Enabled = (Rec."Customer No." <> '') and (Rec."Ship-to Code" <> '');

                    trigger OnAction()
                    var
                        ShipToAddress: Record "Ship-to Address";
                    begin
                        if ShipToAddress.Get(Rec."Customer No.", Rec."Ship-to Code")then Page.RunModal(Page::"Ship-to Address", ShipToAddress);
                    end;
                }
            }
            group(Cleanup)
            {
                Caption = 'Data Cleanup';

                action(DeleteExpiredRecords)
                {
                    ApplicationArea = All;
                    Caption = 'Delete Expired Records';
                    ToolTip = 'Delete all expired certificate records.';
                    Image = DeleteAllBreakpoints;

                    trigger OnAction()
                    var
                        ShipToTaxExempt: Record "Ship-to Tax Exempt Certificate";
                        DeleteCount: Integer;
                    begin
                        if not Confirm('This will delete ALL expired ship-to certificate records. Continue?')then exit;
                        ShipToTaxExempt.SetRange(Status, ShipToTaxExempt.Status::Expired);
                        DeleteCount:=ShipToTaxExempt.Count;
                        if DeleteCount > 0 then begin
                            ShipToTaxExempt.DeleteAll(true);
                            Message('%1 expired records deleted.', DeleteCount);
                        end
                        else
                            Message('No expired records found.');
                    end;
                }
                action(CleanupOrphaned)
                {
                    ApplicationArea = All;
                    Caption = 'Clean Orphaned Records';
                    ToolTip = 'Delete records with invalid customer or ship-to codes.';
                    Image = RemoveFilterLines;

                    trigger OnAction()
                    var
                        ShipToTaxExempt: Record "Ship-to Tax Exempt Certificate";
                        Customer: Record Customer;
                        ShipToAddress: Record "Ship-to Address";
                        DeleteCount: Integer;
                    begin
                        if not Confirm('This will delete records with invalid customer or ship-to codes. Continue?')then exit;
                        if ShipToTaxExempt.FindSet()then repeat if not Customer.Get(ShipToTaxExempt."Customer No.")then begin
                                    ShipToTaxExempt.Delete(true);
                                    DeleteCount+=1;
                                end
                                else if not ShipToAddress.Get(ShipToTaxExempt."Customer No.", ShipToTaxExempt."Ship-to Code")then begin
                                        ShipToTaxExempt.Delete(true);
                                        DeleteCount+=1;
                                    end;
                            until ShipToTaxExempt.Next() = 0;
                        Message('%1 orphaned records deleted.', DeleteCount);
                    end;
                }
            }
        }
    }
}
