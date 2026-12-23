with Aip_To_Json.Text_Checks;

package body Aip_To_Json.Coordinates is

   Seconds_Per_Minute         : constant := 60;
   Minutes_Per_Degree         : constant := 60;
   Seconds_Per_Degree         : constant :=
     Seconds_Per_Minute * Minutes_Per_Degree;
   --    6 0 | 1 2 | 0 8 | N     latitude
   --  0 1 7 | 0 0 | 0 0 | E     longitude
   --    deg | min | sec | hemisphere
   Latitude_Degree_Digits     : constant := 2;
   Longitude_Degree_Digits    : constant := 3;
   Minutes_Digits             : constant := 2;
   Seconds_Digits             : constant := 2;
   Hemisphere_Digits          : constant := 1;
   Separator                  : constant String := " ";

   type Hemisphere_Type is (North, South, East, West);

   --  Letter that marks each hemisphere in AIP text.
   Hemisphere_Letters : constant array (Hemisphere_Type) of Character :=
     [North => 'N', South => 'S', East => 'E', West => 'W'];

   --  What differs between latitude and longitude text, for example
   --  2 or 3 degree digits, N/S or E/W, at most 90 or 180 degrees.
   type Angle_Format_Type is record
      Degree_Digits       : Positive;
      Positive_Hemisphere : Hemisphere_Type;
      Negative_Hemisphere : Hemisphere_Type;
      Max_Degrees         : Degrees_Type;
   end record;

   --  Latitude, e.g. 601208N.
   Latitude_Format : constant Angle_Format_Type :=
     (Degree_Digits       => Latitude_Degree_Digits,
      Positive_Hemisphere => North,
      Negative_Hemisphere => South,
      Max_Degrees         => Latitude_Deg_Type'Last);

   --  Longitude, e.g. 0170000E.
   Longitude_Format : constant Angle_Format_Type :=
     (Degree_Digits       => Longitude_Degree_Digits,
      Positive_Hemisphere => East,
      Negative_Hemisphere => West,
      Max_Degrees         => Longitude_Deg_Type'Last);

   --  Number of characters of an angle written in the AIP format.
   --  7 for latitude (2 deg + 2 min + 2 sec + 1 hem)
   --  8 for longitude (3 deg + 2 min + 2 sec + 1 hem)
   function Angle_Length (Format : Angle_Format_Type) return Positive is
     (Format.Degree_Digits + Minutes_Digits + Seconds_Digits
      + Hemisphere_Digits);

   Latitude_Length  : constant Positive := Angle_Length (Latitude_Format);
   Longitude_Length : constant Positive := Angle_Length (Longitude_Format);
   Position_Length  : constant Positive :=
     Latitude_Length + Separator'Length + Longitude_Length;

   --  An angle in degrees, or the reason why it could not be read.
   type Angle_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Angle_Deg : Degrees_Type;
         when False => Error     : Position_Error_Type;
      end case;
   end record;

   --  Angle from its parts, e.g. 60 deg 12 min 08 sec south gives -60.2022,
   --  or the reason why the parts are out of range for the format.
   function To_Angle
     (Degrees     : Natural;
      Minutes     : Natural;
      Seconds     : Natural;
      Is_Negative : Boolean;
      Format      : Angle_Format_Type) return Angle_Result_Type;

   function To_Angle
     (Degrees     : Natural;
      Minutes     : Natural;
      Seconds     : Natural;
      Is_Negative : Boolean;
      Format      : Angle_Format_Type) return Angle_Result_Type
   is
      Total_Seconds : constant Natural :=
        Degrees * Seconds_Per_Degree + Minutes * Seconds_Per_Minute + Seconds;
      Angle_Deg     : constant Degrees_Type :=
        Degrees_Type (Total_Seconds) / Degrees_Type (Seconds_Per_Degree);
      Signed_Angle_Deg : constant Degrees_Type :=
        (if Is_Negative then -Angle_Deg else Angle_Deg);

      Minutes_Are_Valid : constant Boolean := Minutes < Minutes_Per_Degree;
      Seconds_Are_Valid : constant Boolean := Seconds < Seconds_Per_Minute;
      Angle_Is_Valid    : constant Boolean := Angle_Deg <= Format.Max_Degrees;
   begin
      return
        (if Minutes_Are_Valid and then Seconds_Are_Valid
           and then Angle_Is_Valid
         then
           (Parsed_Successfully => True, Angle_Deg => Signed_Angle_Deg)
         elsif not Minutes_Are_Valid then
           (Parsed_Successfully => False, Error => Minutes_Out_Of_Range)
         elsif not Seconds_Are_Valid then
           (Parsed_Successfully => False, Error => Seconds_Out_Of_Range)
         elsif not Angle_Is_Valid then
           (Parsed_Successfully => False, Error => Degrees_Out_Of_Range)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end To_Angle;

   --  Angle from its text in the AIP format, e.g. latitude "601208N"
   --  gives 60.2022, or the reason why the text is not a valid angle.
   function Parse_Angle
     (Text   : String;
      Format : Angle_Format_Type) return Angle_Result_Type
     with Pre => Text'Length = Angle_Length (Format);

   function Parse_Angle
     (Text   : String;
      Format : Angle_Format_Type) return Angle_Result_Type
   is
      Degrees_Last : constant Positive :=
        Text'First + Format.Degree_Digits - 1;
      Minutes_Last : constant Positive := Degrees_Last + Minutes_Digits;
      Seconds_Last : constant Positive := Minutes_Last + Seconds_Digits;

      Degrees_Text : String renames Text (Text'First .. Degrees_Last);
      Minutes_Text : String renames Text (Degrees_Last + 1 .. Minutes_Last);
      Seconds_Text : String renames Text (Minutes_Last + 1 .. Seconds_Last);
      Number_Text  : String renames Text (Text'First .. Seconds_Last);
      Letter       : constant Character := Text (Text'Last);

      Is_Positive_Hemisphere : constant Boolean :=
        Letter = Hemisphere_Letters (Format.Positive_Hemisphere);
      Is_Negative_Hemisphere : constant Boolean :=
        Letter = Hemisphere_Letters (Format.Negative_Hemisphere);

      Digits_Are_Valid    : constant Boolean :=
        Text_Checks.Is_All_Digits (Number_Text);
      Hemisphere_Is_Valid : constant Boolean :=
        Is_Positive_Hemisphere or else Is_Negative_Hemisphere;
   begin
      return
        (if Digits_Are_Valid and then Hemisphere_Is_Valid then
           To_Angle
             (Degrees     => Natural'Value (Degrees_Text),
              Minutes     => Natural'Value (Minutes_Text),
              Seconds     => Natural'Value (Seconds_Text),
              Is_Negative => Is_Negative_Hemisphere,
              Format      => Format)
         elsif not Digits_Are_Valid then
           (Parsed_Successfully => False, Error => Not_A_Digit)
         elsif not Hemisphere_Is_Valid then
           (Parsed_Successfully => False, Error => Wrong_Hemisphere)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Angle;

   --  Position from a latitude and a longitude, or the reason why the
   --  first of them that failed is not valid.
   function To_Position
     (Latitude  : Angle_Result_Type;
      Longitude : Angle_Result_Type) return Position_Result_Type;

   function To_Position
     (Latitude  : Angle_Result_Type;
      Longitude : Angle_Result_Type) return Position_Result_Type
   is
   begin
      return
        (if Latitude.Parsed_Successfully
           and then Longitude.Parsed_Successfully
         then
           (Parsed_Successfully => True,
            Position            =>
              (Latitude_Deg  => Latitude.Angle_Deg,
               Longitude_Deg => Longitude.Angle_Deg))
         elsif not Latitude.Parsed_Successfully then
           (Parsed_Successfully => False, Error => Latitude.Error)
         elsif not Longitude.Parsed_Successfully then
           (Parsed_Successfully => False, Error => Longitude.Error)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end To_Position;

   --  Position from a text of the right length, e.g. "601208N 0170000E",
   --  or the reason why the text is not a valid position.
   function Parse_Position_Of_Valid_Length
     (Text : String) return Position_Result_Type
     with Pre => Text'Length = Position_Length;

   function Parse_Position_Of_Valid_Length
     (Text : String) return Position_Result_Type
   is
      Latitude_Last  : constant Positive := Text'First + Latitude_Length - 1;
      Separator_Last : constant Positive := Latitude_Last + Separator'Length;

      Latitude_Text  : String renames Text (Text'First .. Latitude_Last);
      Separator_Text : String renames
        Text (Latitude_Last + 1 .. Separator_Last);
      Longitude_Text : String renames Text (Separator_Last + 1 .. Text'Last);

      Separator_Is_Valid : constant Boolean := Separator_Text = Separator;
   begin
      return
        (if Separator_Is_Valid then
           To_Position
             (Latitude  => Parse_Angle (Latitude_Text, Latitude_Format),
              Longitude => Parse_Angle (Longitude_Text, Longitude_Format))
         else
           (Parsed_Successfully => False, Error => Wrong_Separator));
   end Parse_Position_Of_Valid_Length;

   function Parse_Position (Text : String) return Position_Result_Type is
      Length_Is_Valid : constant Boolean := Text'Length = Position_Length;
   begin
      return
        (if Length_Is_Valid then
           Parse_Position_Of_Valid_Length (Text)
         else
           (Parsed_Successfully => False, Error => Wrong_Length));
   end Parse_Position;

   --  Largest difference between two angles that still counts as the same
   --  angle: half a second of arc.
   Same_Angle_Tolerance_Deg : constant Degrees_Type :=
     0.5 / Degrees_Type (Seconds_Per_Degree);

   --  360 degrees: the longitudes 180 deg E and 180 deg W are this far apart
   --  in numbers, but are the same meridian.
   Full_Circle_Deg : constant Degrees_Type :=
     Longitude_Deg_Type'Last - Longitude_Deg_Type'First;

   function Is_Same_Point (First, Second : Position_Type) return Boolean is
      Latitude_Difference_Deg  : constant Degrees_Type :=
        abs (First.Latitude_Deg - Second.Latitude_Deg);
      Longitude_Difference_Deg : constant Degrees_Type :=
        abs (First.Longitude_Deg - Second.Longitude_Deg);

      Is_Same_Latitude  : constant Boolean :=
        Latitude_Difference_Deg < Same_Angle_Tolerance_Deg;
      Is_Same_Longitude : constant Boolean :=
        Longitude_Difference_Deg < Same_Angle_Tolerance_Deg
        or else Full_Circle_Deg - Longitude_Difference_Deg
                  < Same_Angle_Tolerance_Deg;
      Is_At_Pole        : constant Boolean :=
        abs First.Latitude_Deg
          > Latitude_Deg_Type'Last - Same_Angle_Tolerance_Deg;
   begin
      return Is_Same_Latitude and then (Is_Same_Longitude or else Is_At_Pole);
   end Is_Same_Point;

end Aip_To_Json.Coordinates;
