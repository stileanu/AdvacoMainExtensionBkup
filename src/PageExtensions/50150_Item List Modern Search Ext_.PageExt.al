pageextension 50150 "Item List Modern Search Ext" extends 31
{
    layout
    {
        // Modify existing fields to be more search-friendly
        modify("No.")
        {
            // Make primary key field prominent in search
            QuickEntry = true;
        }
        modify(Description)
        {
            // Most searched field - ensure it's optimized
            QuickEntry = true;
        }
        modify("Search Description")
        {
            // Dedicated search field - make it visible and searchable
            Visible = true;
            QuickEntry = true;
        }
        modify("Vendor Item No.")
        {
            // Common search criteria - make it more prominent
            Visible = true;
        }
        // Add Advaco-specific searchable fields to the list
        addafter(Description)
        {
            field("Model Type"; Rec."Model Type")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the model type for equipment search';
                Visible = true;
            }
            field(Class; Rec.Class)
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the class (PUMP, MODEL, ITEM) for categorized search';
                Visible = true;
            }
        }
        addafter("Unit Price")
        {
            field("RIA Reference"; Rec."RIA Reference")
            {
                ApplicationArea = All;
                ToolTip = 'Specifies the RIA reference for document-based search';
                Visible = false; // Hidden by default but available for search
            }
        }
    }
    actions
    {
        addlast(navigation)
        {
            group("Advanced Search")
            {
                Caption = 'Advanced Search';
                Image = Find;

                action("Search by Model Type")
                {
                    ApplicationArea = All;
                    Caption = 'Search by Model Type';
                    Image = Find;
                    ToolTip = 'Filter items by model type (Blower, Cryo Pump, Turbo Pump, etc.)';

                    trigger OnAction()
                    begin
                        // Set a filter on Model Type and reopen the page
                        Rec.SetFilter("Model Type", '<>%1', Rec."Model Type"::" ");
                        CurrPage.Update(false);
                    end;
                }
                action("Search by Class")
                {
                    ApplicationArea = All;
                    Caption = 'Search by Class';
                    Image = ItemGroup;
                    ToolTip = 'Filter items by class (PUMP, MODEL, ITEM)';

                    trigger OnAction()
                    begin
                        // Set a filter on Class and update the page
                        Rec.SetFilter(Class, '<>%1', '');
                        CurrPage.Update(false);
                    end;
                }
                action("Clear All Filters")
                {
                    ApplicationArea = All;
                    Caption = 'Clear All Filters';
                    Image = ClearFilter;
                    ToolTip = 'Remove all applied filters to show all items';

                    trigger OnAction()
                    begin
                        Rec.Reset();
                        CurrPage.Update(false);
                    end;
                }
            }
        }
    }
}
