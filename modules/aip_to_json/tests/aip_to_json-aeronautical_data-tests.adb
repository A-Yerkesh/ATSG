with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Aeronautical_Data.Tests is

   Flight_Level_95  : constant Vertical_Limits.Vertical_Limit_Type :=
     (Reference => Vertical_Limits.Flight_Level, Altitude_Ft => 9_500);
   Flight_Level_245 : constant Vertical_Limits.Vertical_Limit_Type :=
     (Reference => Vertical_Limits.Flight_Level, Altitude_Ft => 24_500);

   --  Name made of any text, which may break the rule for names.
   function Make_Name (Text : String) return Name_Type is
     (Names.To_Bounded_String (Text));

   --  Airspace volume with the given vertical limits, which may break the
   --  rule that the lower limit is below the upper limit.
   function Make_Volume
     (Lower_Limit : Vertical_Limits.Vertical_Limit_Type;
      Upper_Limit : Vertical_Limits.Vertical_Limit_Type)
      return Airspace_Volume_Type
   is ((Name          => Make_Name ("CTA-W-LOWER"),
        Kind          => CTA,
        Class         => Class_C,
        Ansp          => Make_Name ("ANSP-WEST"),
        Unit          => ACC,
        Lateral_Limit =>
          (Shape        => Lateral_Limits.Circle,
           Corner_Count => 0,
           Centre       =>
             Coordinates.Parse_Position ("600000N 0170000E").Position,
           Radius_NM    => 50),
        Upper_Limit   => Upper_Limit,
        Lower_Limit   => Lower_Limit));

   --  Makes a name in lower case, which the rule for names forbids.
   procedure Make_Lower_Case_Name;

   procedure Make_Lower_Case_Name is
      Lower_Case_Name : constant Name_Type := Make_Name ("cta-w-lower");
   begin
      Assert (False, "made the name " & Names.To_String (Lower_Case_Name));
   end Make_Lower_Case_Name;

   --  Makes a volume whose lower limit is above its upper limit, which the
   --  rule for volumes forbids.
   procedure Make_Upside_Down_Volume;

   procedure Make_Upside_Down_Volume is
      Volume : constant Airspace_Volume_Type :=
        Make_Volume
          (Lower_Limit => Flight_Level_245, Upper_Limit => Flight_Level_95);
   begin
      Assert (False, "made the volume " & Names.To_String (Volume.Name));
   end Make_Upside_Down_Volume;

   --  Accepts identifiers as names and rejects other texts.
   procedure Test_Name_Rule (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Name_Rule (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Valid_Name : constant Name_Type := Make_Name ("CTA-W-UPPER");
   begin
      Assert
        (Names.To_String (Valid_Name) = "CTA-W-UPPER", "identifier kept");
      Assert_Exception
        (Make_Lower_Case_Name'Access, "lower case name was not rejected");
   end Test_Name_Rule;

   --  Accepts volumes whose lower limit is below the upper limit and
   --  rejects the others.
   procedure Test_Volume_Rule
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Volume_Rule
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Volume : constant Airspace_Volume_Type :=
        Make_Volume
          (Lower_Limit => Flight_Level_95, Upper_Limit => Flight_Level_245);
   begin
      Assert (Volume.Kind = CTA, "valid volume made");
      Assert_Exception
        (Make_Upside_Down_Volume'Access,
         "volume with lower limit above upper limit was not rejected");
   end Test_Volume_Rule;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Name_Rule'Access, "name rule");
      Register_Routine (Test, Test_Volume_Rule'Access, "volume rule");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Aeronautical data");
   end Name;

end Aip_To_Json.Aeronautical_Data.Tests;
