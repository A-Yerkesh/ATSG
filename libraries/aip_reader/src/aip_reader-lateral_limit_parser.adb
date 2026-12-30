with Ada.Characters.Handling;
with Ada.Strings.Fixed;
with Aip_Reader.Coordinate_Parser;
with Aip_Reader.Text_Utilities;

package body Aip_Reader.Lateral_Limit_Parser is

   Circle_Prefix    : constant String := "CIRCLE RADIUS ";
   Centre_Separator : constant String := " NM CENTRED ON ";
   Corner_Separator : constant String := " - ";

   --  Error of a lateral limit for the reason why its radius could not be
   --  read.
   function To_Radius_Error
     (Error : Text_Utilities.Whole_Number_Error_Type)
      return Lateral_Limit_Error_Type
   is (case Error is
         when Text_Utilities.Not_A_Number     => Radius_Not_A_Number,
         when Text_Utilities.Too_Many_Digits  => Radius_Out_Of_Range,
         when Text_Utilities.Unexpected_Error => Unexpected_Error);

   --  Circle from the radius and centre parts of its text, e.g. "10" and
   --  "600000N 0170000E", or the reason why they are not valid.
   function To_Circle
     (Radius_Text : String;
      Centre_Text : String) return Lateral_Limit_Result_Type;

   --  Circle from its text, e.g. "CIRCLE RADIUS 10 NM CENTRED ON 600000N
   --  0170000E", or the reason why the text is not a valid circle.
   function Parse_Circle (Text : String) return Lateral_Limit_Result_Type
     with Pre => Text_Utilities.Starts_With (Text, Circle_Prefix);

   --  Number of corners in a polygon text, e.g. 3 for
   --  "623000N 0150000E - 623000N 0250000E - 573000N 0250000E".
   function Number_Of_Corners (Text : String) return Positive is
     (Ada.Strings.Fixed.Count (Text, Corner_Separator) + 1);

   --  Text of the corner with the given number, e.g. corner 2 of
   --  "623000N 0150000E - 623000N 0250000E - 573000N 0250000E" is
   --  "623000N 0250000E".
   function Corner_Text (Text : String; Number : Positive) return String
     with Pre => Number <= Number_Of_Corners (Text);

   --  Position of the corner with the given number, or the reason why its
   --  text is not a valid position.
   function Parse_Corner
     (Text   : String;
      Number : Positive) return Coordinate_Parser.Position_Result_Type
   is (Coordinate_Parser.Parse_Position (Corner_Text (Text, Number)))
     with Pre => Number <= Number_Of_Corners (Text);

   --  Polygon from its text, e.g. "623000N 0150000E - 623000N 0250000E -
   --  573000N 0250000E", or the reason why the text is not a valid
   --  polygon.
   function Parse_Polygon (Text : String) return Lateral_Limit_Result_Type;

   function To_Circle
     (Radius_Text : String;
      Centre_Text : String) return Lateral_Limit_Result_Type
   is
      Radius : constant Text_Utilities.Whole_Number_Result_Type :=
        Text_Utilities.Parse_Whole_Number (Radius_Text);
      Centre : constant Coordinate_Parser.Position_Result_Type :=
        Coordinate_Parser.Parse_Position (Centre_Text);

      Radius_Is_In_Range : constant Boolean :=
        Radius.Parsed_Successfully
        and then Radius.Value in
                   Aeronautical_Data.Min_Radius_NM
                   .. Aeronautical_Data.Max_Radius_NM;
      Centre_Is_Valid    : constant Boolean := Centre.Parsed_Successfully;
   begin
      return
        (if Radius_Is_In_Range and then Centre_Is_Valid then
           (Parsed_Successfully => True,
            Limit               =>
              (Shape        => Aeronautical_Data.Circle,
               Corner_Count => 0,
               Centre       => Centre.Position,
               Radius_NM    =>
                 Aeronautical_Data.Radius_NM_Type (Radius.Value)))
         elsif not Radius.Parsed_Successfully then
           (Parsed_Successfully => False,
            Error               => To_Radius_Error (Radius.Error))
         elsif not Radius_Is_In_Range then
           (Parsed_Successfully => False, Error => Radius_Out_Of_Range)
         elsif not Centre_Is_Valid then
           (Parsed_Successfully => False, Error => Invalid_Position)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end To_Circle;

   function Parse_Circle (Text : String) return Lateral_Limit_Result_Type is
      After_Prefix : String renames
        Text (Text'First + Circle_Prefix'Length .. Text'Last);
      Separator_First      : constant Natural :=
        Ada.Strings.Fixed.Index (After_Prefix, Centre_Separator);
      Has_Centre_Separator : constant Boolean := Separator_First /= 0;
   begin
      return
        (if Has_Centre_Separator then
           To_Circle
             (Radius_Text =>
                After_Prefix (After_Prefix'First .. Separator_First - 1),
              Centre_Text =>
                After_Prefix
                  (Separator_First + Centre_Separator'Length
                   .. After_Prefix'Last))
         else
           (Parsed_Successfully => False, Error => Wrong_Circle_Form));
   end Parse_Circle;

   function Corner_Text (Text : String; Number : Positive) return String is
      Corner_First : Positive := Text'First;
   begin
      for Skipped_Corner in 1 .. Number - 1 loop
         Corner_First :=
           Ada.Strings.Fixed.Index
             (Text (Corner_First .. Text'Last), Corner_Separator)
           + Corner_Separator'Length;
      end loop;

      declare
         Rest           : String renames Text (Corner_First .. Text'Last);
         Next_Separator : constant Natural :=
           Ada.Strings.Fixed.Index (Rest, Corner_Separator);
         Corner_Last    : constant Natural :=
           (if Next_Separator = 0 then Rest'Last else Next_Separator - 1);
      begin
         return Rest (Rest'First .. Corner_Last);
      end;
   end Corner_Text;

   function Parse_Polygon (Text : String) return Lateral_Limit_Result_Type is
      Corner_Count_In_Text : constant Positive := Number_Of_Corners (Text);

      Has_Enough_Corners        : constant Boolean :=
        Corner_Count_In_Text >= Aeronautical_Data.Min_Corners;
      Has_Few_Enough_Corners    : constant Boolean :=
        Corner_Count_In_Text <= Aeronautical_Data.Max_Corners;
      Corners_Are_Valid         : constant Boolean :=
        Has_Enough_Corners and then Has_Few_Enough_Corners
        and then
          (for all Number in 1 .. Corner_Count_In_Text =>
             Parse_Corner (Text, Number).Parsed_Successfully);
      Last_Corner_Repeats_First : constant Boolean :=
        Corners_Are_Valid
        and then Aeronautical_Data.Is_Same_Point
                   (Parse_Corner (Text, 1).Position,
                    Parse_Corner (Text, Corner_Count_In_Text).Position);
   begin
      return
        (if Corners_Are_Valid and then not Last_Corner_Repeats_First then
           (Parsed_Successfully => True,
            Limit               =>
              (Shape        => Aeronautical_Data.Polygon,
               Corner_Count =>
                 Aeronautical_Data.Corner_Count_Type (Corner_Count_In_Text),
               Corners      =>
                 [for Number in
                    1 .. Aeronautical_Data.Corner_Count_Type
                           (Corner_Count_In_Text)
                    => Parse_Corner (Text, Positive (Number)).Position]))
         elsif not Has_Enough_Corners then
           (Parsed_Successfully => False, Error => Too_Few_Corners)
         elsif not Has_Few_Enough_Corners then
           (Parsed_Successfully => False, Error => Too_Many_Corners)
         elsif not Corners_Are_Valid then
           (Parsed_Successfully => False, Error => Invalid_Position)
         elsif Last_Corner_Repeats_First then
           (Parsed_Successfully => False, Error => First_Corner_Repeated)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Polygon;

   function Parse_Lateral_Limit
     (Text : String) return Lateral_Limit_Result_Type
   is
      Starts_As_Circle  : constant Boolean :=
        Text_Utilities.Starts_With (Text, Circle_Prefix);
      Starts_As_Polygon : constant Boolean :=
        Text'Length > 0
        and then Ada.Characters.Handling.Is_Digit (Text (Text'First));
   begin
      return
        (if Starts_As_Circle then
           Parse_Circle (Text)
         elsif Starts_As_Polygon then
           Parse_Polygon (Text)
         elsif not Starts_As_Circle and then not Starts_As_Polygon then
           (Parsed_Successfully => False, Error => Unknown_Form)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Lateral_Limit;

end Aip_Reader.Lateral_Limit_Parser;
