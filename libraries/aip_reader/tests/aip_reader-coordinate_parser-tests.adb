with Ada.Characters.Latin_1;
with AUnit.Assertions; use AUnit.Assertions;

package body Aip_Reader.Coordinate_Parser.Tests is

   use Aeronautical_Data;

   --  Largest difference between two angles that still counts as equal,
   --  about 0.1 mm on the ground.
   Tolerance_Deg : constant Degrees_Type := 1.0E-9;

   --  True if two angles differ by no more than the tolerance.
   function Is_Close (Actual, Expected : Degrees_Type) return Boolean is
     (abs (Actual - Expected) <= Tolerance_Deg);

   --  Fails the test unless the text is read as the expected position.
   procedure Assert_Position
     (Text               : String;
      Expected_Latitude  : Degrees_Type;
      Expected_Longitude : Degrees_Type);

   procedure Assert_Position
     (Text               : String;
      Expected_Latitude  : Degrees_Type;
      Expected_Longitude : Degrees_Type)
   is
      Reference_Point : constant Position_Result_Type := Parse_Position (Text);
   begin
      if Reference_Point.Parsed_Successfully then
         Assert
           (Is_Close
              (Reference_Point.Position.Latitude_Deg, Expected_Latitude),
            "wrong latitude for " & Text);
         Assert
           (Is_Close
              (Reference_Point.Position.Longitude_Deg, Expected_Longitude),
            "wrong longitude for " & Text);
      else
         Assert
           (False,
            "could not read " & Text & ": "
            & Position_Error_Type'Image (Reference_Point.Error));
      end if;
   end Assert_Position;

   --  Reads a position north of the equator and east of the prime
   --  meridian.
   procedure Test_North_East (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_North_East (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Position
        ("601208N 0170000E",
         Expected_Latitude  => 60.0 + 12.0 / 60.0 + 8.0 / 3600.0,
         Expected_Longitude => 17.0);
   end Test_North_East;

   --  Reads a position south of the equator and west of the prime
   --  meridian, which gives negative angles.
   procedure Test_South_West (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_South_West (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Position
        ("300000S 0743000W",
         Expected_Latitude  => -30.0,
         Expected_Longitude => -74.5);
   end Test_South_West;

   --  Reads the largest angles in every hemisphere.
   procedure Test_Limits (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Limits (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert_Position
        ("900000N 1800000E",
         Expected_Latitude  => 90.0,
         Expected_Longitude => 180.0);
      Assert_Position
        ("900000S 1800000W",
         Expected_Latitude  => -90.0,
         Expected_Longitude => -180.0);
   end Test_Limits;

   --  Reads the position where the equator crosses the prime meridian.
   procedure Test_Zero (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Zero (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert_Position
        ("000000N 0000000E",
         Expected_Latitude  => 0.0,
         Expected_Longitude => 0.0);
   end Test_Zero;

   --  Reads a position from a part of a longer text, whose first character
   --  is not at index 1.
   procedure Test_Part_Of_Longer_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Part_Of_Longer_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Keyword : constant String := "POSITION  ";
      Line    : constant String := Keyword & "601208N 0170000E";
   begin
      Assert_Position
        (Line (Keyword'Length + 1 .. Line'Last),
         Expected_Latitude  => 60.0 + 12.0 / 60.0 + 8.0 / 3600.0,
         Expected_Longitude => 17.0);
   end Test_Part_Of_Longer_Text;

   --  Fails the test unless reading the text fails for the expected reason.
   procedure Assert_Error
     (Text           : String;
      Expected_Error : Position_Error_Type);

   procedure Assert_Error
     (Text           : String;
      Expected_Error : Position_Error_Type)
   is
      Reference_Point : constant Position_Result_Type := Parse_Position (Text);
   begin
      if Reference_Point.Parsed_Successfully then
         Assert (False, "read invalid text " & Text);
      else
         Assert
           (Reference_Point.Error = Expected_Error,
            "wrong error for " & Text & ": got "
            & Position_Error_Type'Image (Reference_Point.Error)
            & ", expected " & Position_Error_Type'Image (Expected_Error));
      end if;
   end Assert_Error;

   --  Rejects texts that are too short, empty or too long.
   procedure Test_Wrong_Length
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Wrong_Length
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("601208N 017000E", Wrong_Length);
      Assert_Error ("", Wrong_Length);
      Assert_Error ("601208N  0170000E", Wrong_Length);
   end Test_Wrong_Length;

   --  Rejects anything but one space between latitude and longitude.
   procedure Test_Wrong_Separator
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Wrong_Separator
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("601208N-0170000E", Wrong_Separator);
      Assert_Error
        ("601208N" & Ada.Characters.Latin_1.HT & "0170000E",
         Wrong_Separator);
   end Test_Wrong_Separator;

   --  Rejects characters other than digits in degrees, minutes and seconds.
   procedure Test_Not_A_Digit
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Not_A_Digit
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("6A1208N 0170000E", Not_A_Digit);
      Assert_Error ("60 208N 0170000E", Not_A_Digit);
      Assert_Error ("601208N 01700O0E", Not_A_Digit);
   end Test_Not_A_Digit;

   --  Rejects hemisphere letters that do not belong to the angle, and
   --  lower case letters.
   procedure Test_Wrong_Hemisphere
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Wrong_Hemisphere
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("601208E 0170000E", Wrong_Hemisphere);
      Assert_Error ("601208N 0170000N", Wrong_Hemisphere);
      Assert_Error ("601208n 0170000E", Wrong_Hemisphere);
   end Test_Wrong_Hemisphere;

   --  Rejects 60 or more minutes.
   procedure Test_Minutes_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Minutes_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("606000N 0170000E", Minutes_Out_Of_Range);
      Assert_Error ("601208N 0176000E", Minutes_Out_Of_Range);
   end Test_Minutes_Out_Of_Range;

   --  Rejects 60 or more seconds.
   procedure Test_Seconds_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Seconds_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("601260N 0170000E", Seconds_Out_Of_Range);
      Assert_Error ("601208N 0170060E", Seconds_Out_Of_Range);
   end Test_Seconds_Out_Of_Range;

   --  Rejects angles above 90 degrees of latitude or 180 of longitude, even
   --  by one second.
   procedure Test_Degrees_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Degrees_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("910000N 0170000E", Degrees_Out_Of_Range);
      Assert_Error ("900001N 0170000E", Degrees_Out_Of_Range);
      Assert_Error ("601208N 1810000E", Degrees_Out_Of_Range);
      Assert_Error ("601208N 1800001E", Degrees_Out_Of_Range);
   end Test_Degrees_Out_Of_Range;

   --  Reports the error of the latitude when both angles are invalid.
   procedure Test_Latitude_Error_First
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Latitude_Error_First
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("606000N 0170060E", Minutes_Out_Of_Range);
   end Test_Latitude_Error_First;

   --  Fails the test unless the two texts are, or are not, the same point.
   procedure Assert_Same_Point
     (First_Text    : String;
      Second_Text   : String;
      Expected_Same : Boolean);

   procedure Assert_Same_Point
     (First_Text    : String;
      Second_Text   : String;
      Expected_Same : Boolean)
   is
      First  : constant Position_Result_Type := Parse_Position (First_Text);
      Second : constant Position_Result_Type := Parse_Position (Second_Text);
   begin
      if First.Parsed_Successfully and then Second.Parsed_Successfully then
         Assert
           (Is_Same_Point (First.Position, Second.Position) = Expected_Same,
            First_Text & " and " & Second_Text
            & (if Expected_Same then " should be the same point"
               else " should be different points"));
      else
         Assert (False, "could not read " & First_Text & " or " & Second_Text);
      end if;
   end Assert_Same_Point;

   --  Treats equal positions, and the different texts of one point on the
   --  equator, a meridian of 0 or 180 degrees, or a pole, as the same point.
   procedure Test_Same_Point
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Same_Point
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Same_Point ("601208N 0170000E", "601208N 0170000E", True);
      Assert_Same_Point ("000000N 0170000E", "000000S 0170000E", True);
      Assert_Same_Point ("601208N 0000000E", "601208N 0000000W", True);
      Assert_Same_Point ("601208N 1800000E", "601208N 1800000W", True);
      Assert_Same_Point ("900000N 0170000E", "900000N 1200000W", True);
      Assert_Same_Point ("900000S 0170000E", "900000S 0743000W", True);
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
      Assert_Same_Point ("601208N 0170000E", "601209N 0170000E", False);
      Assert_Same_Point ("601208N 0170000E", "601208N 0170001E", False);
      Assert_Same_Point ("601208N 1795959E", "601208N 1800000W", False);
      Assert_Same_Point ("900000N 0170000E", "900000S 0170000E", False);
   end Test_Different_Points;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine
        (Test, Test_North_East'Access, "north and east");
      Register_Routine
        (Test, Test_South_West'Access, "south and west");
      Register_Routine
        (Test, Test_Limits'Access, "largest angles");
      Register_Routine
        (Test, Test_Zero'Access, "zero angles");
      Register_Routine
        (Test, Test_Part_Of_Longer_Text'Access, "part of a longer text");
      Register_Routine
        (Test, Test_Wrong_Length'Access, "wrong length");
      Register_Routine
        (Test, Test_Wrong_Separator'Access, "wrong separator");
      Register_Routine
        (Test, Test_Not_A_Digit'Access, "not a digit");
      Register_Routine
        (Test, Test_Wrong_Hemisphere'Access, "wrong hemisphere");
      Register_Routine
        (Test, Test_Minutes_Out_Of_Range'Access, "minutes out of range");
      Register_Routine
        (Test, Test_Seconds_Out_Of_Range'Access, "seconds out of range");
      Register_Routine
        (Test, Test_Degrees_Out_Of_Range'Access, "degrees out of range");
      Register_Routine
        (Test, Test_Latitude_Error_First'Access, "latitude error first");
      Register_Routine
        (Test, Test_Same_Point'Access, "same point");
      Register_Routine
        (Test, Test_Different_Points'Access, "different points");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Coordinate parser");
   end Name;

end Aip_Reader.Coordinate_Parser.Tests;
