with Aeronautical_Data.Text_Utilities;

package body Aeronautical_Data is

   Seconds_Per_Minute : constant := 60;
   Minutes_Per_Degree : constant := 60;
   Seconds_Per_Degree : constant := Seconds_Per_Minute * Minutes_Per_Degree;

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

   function Limit_Text (Limit : Vertical_Limit_Type) return String is
      Altitude_Ft : constant Natural := Natural (Limit.Altitude_Ft);
   begin
      return
        (case Limit.Reference is
           when Surface      => Surface_Text,
           when Unlimited    => Unlimited_Text,
           when Feet_Amsl    =>
             Text_Utilities.Whole_Number_Text (Altitude_Ft)
             & Feet_Amsl_Suffix,
           when Flight_Level =>
             Flight_Level_Prefix
             & Text_Utilities.Whole_Number_Text
                 (Altitude_Ft / Feet_Per_Flight_Level));
   end Limit_Text;

end Aeronautical_Data;
