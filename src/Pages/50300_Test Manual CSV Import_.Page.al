page 50300 "Test Manual CSV Import"
{
    PageType = Card;
    ApplicationArea = All;
    UsageCategory = Tasks;
    Caption = 'Test Manual CSV Import';

    layout
    {
        area(Content)
        {
            group(General)
            {
                Caption = 'Import Options';

                field(SkipFirstLine; SkipFirstLine)
                {
                    Caption = 'Skip First Line (Header)';
                    ApplicationArea = All;
                }
                field(ValidateOnly; ValidateOnly)
                {
                    Caption = 'Validate Only (Don''t Insert)';
                    ApplicationArea = All;
                }
            }
        }
    }
    actions
    {
        area(Processing)
        {
            action(ImportCSV)
            {
                Caption = 'Import CSV File';
                ApplicationArea = All;

                trigger OnAction()
                var
                    ManualImport: XmlPort "Manual Ship-to CSV Import";
                    InStr: InStream;
                    FileUpload: File;
                    FileName: Text;
                begin
                    if UploadIntoStream('Select CSV File', '', 'CSV Files (*.csv)|*.csv', FileName, InStr)then begin
                        ManualImport.SetSkipFirstLine(SkipFirstLine);
                        ManualImport.SetValidateOnly(ValidateOnly);
                        ManualImport.SetSource(InStr);
                        ManualImport.Import();
                        Message('Import completed. Check messages for results.');
                    end;
                end;
            }
        }
    }
    var SkipFirstLine: Boolean;
    ValidateOnly: Boolean;
}
