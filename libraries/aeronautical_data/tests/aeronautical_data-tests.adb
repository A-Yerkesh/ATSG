with Ada.Characters.Latin_1;
with AUnit.Assertions; use AUnit.Assertions;

package body Aeronautical_Data.Tests is

   One_Second_Deg : constant Degrees_Type := 1.0 / 3_600.0;

   Surface_Limit    : constant Vertical_Limit_Type := (Surface, 0);
   Feet_9500        : constant Vertical_Limit_Type := (Feet_Amsl, 9_500);
   Flight_Level_95  : constant Vertical_Limit_Type := (Flight_Level, 9_500);
   Flight_Level_245 : constant Vertical_Limit_Type := (Flight_Level, 24_500);
   Unlimited_Limit  : constant Vertical_Limit_Type := (Unlimited, 66_000);

   --  Accepts names made of upper-case letters, digits and hyphens, and
   --  rejects empty names, lower case, spaces and other characters.
   procedure Test_Is_Valid_Identifier
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Is_Valid_Identifier
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_Valid_Identifier ("CTA-W-UPPER"), "volume name");
      Assert (Is_Valid_Identifier ("APTW"), "aerodrome name");
      Assert (Is_Valid_Identifier ("ANSP-WEST"), "ANSP name");
      Assert (Is_Valid_Identifier ("TMA2"), "name with a digit");
      Assert (not Is_Valid_Identifier (""), "empty name");
      Assert (not Is_Valid_Identifier ("Cta-W"), "lower case");
      Assert (not Is_Valid_Identifier ("CTA W"), "space");
      Assert (not Is_Valid_Identifier ("CTA_W"), "underscore");
      Assert
        (not Is_Valid_Identifier
               (Ada.Characters.Latin_1.UC_O_Diaeresis & "LAND"),
         "letter outside A to Z");
   end Test_Is_Valid_Identifier;

   --  Name made of any text, which may break the rule for names.
   function Make_Name (Text : String) return Name_Type is
     (Names.To_Bounded_String (Text));

   --  Makes a name in lower case, which the rule for names forbids.
   procedure Make_Lower_Case_Name;

   procedure Make_Lower_Case_Name is
      Lower_Case_Name : constant Name_Type := Make_Name ("cta-w-lower");
   begin
      Assert (False, "made the name " & Names.To_String (Lower_Case_Name));
   end Make_Lower_Case_Name;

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

   --  Treats equal positions, the longitudes 180 deg E and 180 deg W, and a
   --  pole with any longitude, as the same point.
   procedure Test_Same_Point
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Same_Point
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_Same_Point ((60.0, 17.0), (60.0, 17.0)), "equal positions");
      Assert
        (Is_Same_Point ((60.0, 180.0), (60.0, -180.0)),
         "180 deg E and 180 deg W");
      Assert
        (Is_Same_Point ((90.0, 17.0), (90.0, -120.0)),
         "north pole with different longitudes");
      Assert
        (Is_Same_Point ((-90.0, 17.0), (-90.0, -74.5)),
         "south pole with different longitudes");
   end Test_Same_Point;

   --  Treats positions one second apart, and the two poles, as different
   --  points.
   procedure Test_Different_Points
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Different_Points
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert
        (not Is_Same_Point ((60.0, 17.0), (60.0 + One_Second_Deg, 17.0)),
         "latitudes one second apart");
      Assert
        (not Is_Same_Point ((60.0, 17.0), (60.0, 17.0 + One_Second_Deg)),
         "longitudes one second apart");
      Assert
        (not Is_Same_Point ((60.0, 180.0 - One_Second_Deg), (60.0, -180.0)),
         "longitudes one second apart at 180 deg");
      Assert
        (not Is_Same_Point ((90.0, 17.0), (-90.0, 17.0)), "the two poles");
   end Test_Different_Points;

   --  Lateral limit made of any number of corners, which may break the rule
   --  for polygons.
   function Make_Polygon
     (Corner_Count : Corner_Count_Type) return Lateral_Limit_Type
   is ((Shape        => Polygon,
        Corner_Count => Corner_Count,
        Corners      => [for Number in 1 .. Corner_Count => (60.0, 17.0)]));

   --  Makes a polygon with 2 corners, which the rule forbids.
   procedure Make_Polygon_With_2_Corners;

   procedure Make_Polygon_With_2_Corners is
      Limit : constant Lateral_Limit_Type := Make_Polygon (2);
   begin
      Assert (False, "made a polygon with" & Limit.Corner_Count'Image);
   end Make_Polygon_With_2_Corners;

   --  Accepts polygons with 3 corners and rejects those with fewer.
   procedure Test_Lateral_Limit_Rule
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Lateral_Limit_Rule
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Triangle : constant Lateral_Limit_Type := Make_Polygon (3);
   begin
      Assert (Triangle.Corner_Count = 3, "polygon with 3 corners made");
      Assert_Exception
        (Make_Polygon_With_2_Corners'Access,
         "polygon with 2 corners was not rejected");
   end Test_Lateral_Limit_Rule;

   --  Vertical limit made of any reference and altitude, which may break
   --  the rule that ties them together.
   function Make_Limit
     (Reference   : Limit_Reference_Type;
      Altitude_Ft : Altitude_Ft_Type) return Vertical_Limit_Type
   is ((Reference => Reference, Altitude_Ft => Altitude_Ft));

   --  Makes a surface limit at 3000 ft, which the rule forbids.
   procedure Make_Surface_At_3000_Ft;

   procedure Make_Surface_At_3000_Ft is
      Limit : constant Vertical_Limit_Type := Make_Limit (Surface, 3_000);
   begin
      Assert (False, "made " & Limit_Reference_Type'Image (Limit.Reference));
   end Make_Surface_At_3000_Ft;

   --  Rejects vertical limits whose altitude does not fit their reference.
   procedure Test_Vertical_Limit_Rule
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Vertical_Limit_Rule
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Exception
        (Make_Surface_At_3000_Ft'Access,
         "surface at 3000 ft was not rejected");
   end Test_Vertical_Limit_Rule;

   --  A limit is below another only if its altitude is strictly lower.
   procedure Test_Is_Below (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Is_Below (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_Below (Surface_Limit, Unlimited_Limit), "SFC below UNL");
      Assert (Is_Below (Surface_Limit, Flight_Level_95), "SFC below FL 95");
      Assert
        (not Is_Below (Unlimited_Limit, Surface_Limit), "UNL not below SFC");
      Assert
        (not Is_Below (Feet_9500, Flight_Level_95),
         "9500 FT AMSL not below FL 95, they are equal");
   end Test_Is_Below;

   --  Fails the test unless the limit is written as the expected text.
   procedure Assert_Text
     (Limit         : Vertical_Limit_Type;
      Expected_Text : String);

   procedure Assert_Text
     (Limit         : Vertical_Limit_Type;
      Expected_Text : String)
   is
      Written : constant String := Limit_Text (Limit);
   begin
      Assert
        (Written = Expected_Text,
         "wrong text for " & Expected_Text & ": got " & Written);
   end Assert_Text;

   --  Writes every form of vertical limit as AIP text.
   procedure Test_Limit_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Limit_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Text (Surface_Limit, "SFC");
      Assert_Text (Unlimited_Limit, "UNL");
      Assert_Text (Flight_Level_245, "FL 245");
      Assert_Text (Flight_Level_95, "FL 95");
      Assert_Text ((Flight_Level, 0), "FL 0");
      Assert_Text ((Feet_Amsl, 2_500), "2500 FT AMSL");
      Assert_Text ((Feet_Amsl, 66_000), "66000 FT AMSL");
   end Test_Limit_Text;

   --  Airspace volume with the given vertical limits, which may break the
   --  rule that the lower limit is below the upper limit.
   function Make_Volume
     (Lower_Limit : Vertical_Limit_Type;
      Upper_Limit : Vertical_Limit_Type) return Airspace_Volume_Type
   is ((Name          => Make_Name ("CTA-W-LOWER"),
        Kind          => CTA,
        Class         => Class_C,
        Ansp          => Make_Name ("ANSP-WEST"),
        Unit          => ACC,
        Lateral_Limit =>
          (Shape        => Circle,
           Corner_Count => 0,
           Centre       => (Latitude_Deg => 60.0, Longitude_Deg => 17.0),
           Radius_NM    => 50),
        Upper_Limit   => Upper_Limit,
        Lower_Limit   => Lower_Limit));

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
      Register_Routine
        (Test, Test_Is_Valid_Identifier'Access, "is valid identifier");
      Register_Routine (Test, Test_Name_Rule'Access, "name rule");
      Register_Routine (Test, Test_Same_Point'Access, "same point");
      Register_Routine
        (Test, Test_Different_Points'Access, "different points");
      Register_Routine
        (Test, Test_Lateral_Limit_Rule'Access, "lateral limit rule");
      Register_Routine
        (Test, Test_Vertical_Limit_Rule'Access, "vertical limit rule");
      Register_Routine (Test, Test_Is_Below'Access, "is below");
      Register_Routine (Test, Test_Limit_Text'Access, "limit text");
      Register_Routine (Test, Test_Volume_Rule'Access, "volume rule");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Aeronautical data");
   end Name;

end Aeronautical_Data.Tests;
