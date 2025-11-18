table 50009 "Failure Codes"
{
    fields
    {
        field(1; Deptarment;Enum FailureDept)
        {
        //OptionMembers = " ","Production Assembly",Test,"Quality Control";
        }
        field(2; "Failure Item";Enum FailureItem)
        {
        //OptionMembers = " ",Pump,Motor,Assembly,Component,Finish,Hardware,Label,Cover,Base,"Belt Guard",Feet,Tubing,"Heat Exchanger",
        //                Pulley,Ballast,"Oil Prep.","Line Cord",Documentation;
        }
        field(3; "Code";Enum FailureCode)
        {
        //OptionMembers = " ",Missing,Wrong,Loose,"Broken/Cracked","Not Clean","Defective/Damaged",Contaiminated,"Out of Dim","Mis-Alignment",
        //                Peeling,"Surface Damage","Vacuum Leak","Poor Vacuum","Poor Pumping Speed","Leaks Oil","Seal Leak","Case Gasket Leaks",
        //                "Window Leaks","Tubing Leaks",Seized,Noise,"Defective Bearings","High Vibration",Configuration;
        }
        field(10; "Failure Code"; Code[5])
        {
        }
        field(20; Description; Text[30])
        {
        }
        field(100; "Date Filter"; Date)
        {
            FieldClass = FlowFilter;
        }
    }
    keys
    {
        key(Key1; "Failure Code")
        {
        }
    }
    fieldgroups
    {
    }
}
