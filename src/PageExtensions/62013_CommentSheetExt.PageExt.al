pageextension 62013 CommentSheetExt extends "Comment Sheet"
{
    layout
    {
        // Add changes to page layout here
        Addafter(Comment)
        {
            field("User ID"; Rec."User ID")
            {
                ApplicationArea = all;
            }
        }
    }
    var myInt: Integer;
}
