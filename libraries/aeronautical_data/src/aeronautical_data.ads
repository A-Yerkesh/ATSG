--  Aerodromes, airspace volumes and significant points, with their
--  positions and limits.

with Ada.Strings.Bounded;
with Interfaces;

package Aeronautical_Data with Preelaborate is

   Max_Name_Length              : constant := 24;
   Max_Aerodromes_Count         : constant := 10;
   Max_Airspace_Volumes_Count   : constant := 100;
   Max_Significant_Points_Count : constant := 10;

   Min_Corners   : constant := 3;
   Max_Corners   : constant := 20;
   Min_Radius_NM : constant := 1;
   Max_Radius_NM : constant := 500;

   Feet_Per_Flight_Level : constant := 100;

   --  Highest altitude of the model, used for UNL: FL 660.
   Unlimited_Altitude_Ft : constant := 66_000;

   package Names is new Ada.Strings.Bounded.Generic_Bounded_Length
     (Max => Max_Name_Length);

   --  An identifier such as APTW or CTA-W-UPPER.
   subtype Name_Type is Names.Bounded_String
     with Dynamic_Predicate =>
       Is_Valid_Identifier (Names.To_String (Name_Type));

   --  An angle in decimal degrees, as a 64-bit floating number.
   type Degrees_Type is new Interfaces.IEEE_Float_64;

   subtype Latitude_Deg_Type is Degrees_Type range -90.0 .. 90.0;
   subtype Longitude_Deg_Type is Degrees_Type range -180.0 .. 180.0;

   --  A point on the Earth's surface. North and east are positive.
   type Position_Type is record
      Latitude_Deg  : Latitude_Deg_Type;
      Longitude_Deg : Longitude_Deg_Type;
   end record;

   type Shape_Type is (Circle, Polygon);

   --  Radius of a circle in whole nautical miles.
   type Radius_NM_Type is range Min_Radius_NM .. Max_Radius_NM;

   --  Number of corners: none for a circle, 3 to 20 for a polygon.
   type Corner_Count_Type is range 0 .. Max_Corners;
   subtype Corner_Index_Type is Corner_Count_Type range 1 .. Max_Corners;

   --  Corners of a polygon, in the order of the text.
   type Corners_Type is array (Corner_Index_Type range <>) of Position_Type;

   --  A lateral limit, e.g. a circle of 10 NM centred on 600000N 0170000E,
   --  or a polygon with 4 corners. The defaults of shape and corner count
   --  let lateral limits of any shape be stored side by side in a list.
   type Lateral_Limit_Type
     (Shape        : Shape_Type        := Circle;
      Corner_Count : Corner_Count_Type := 0)
   is record
      case Shape is
         when Circle =>
            Centre    : Position_Type;
            Radius_NM : Radius_NM_Type;
         when Polygon =>
            Corners   : Corners_Type (1 .. Corner_Count);
      end case;
   end record
     with Dynamic_Predicate =>
       (case Lateral_Limit_Type.Shape is
          when Circle  => Lateral_Limit_Type.Corner_Count = 0,
          when Polygon => Lateral_Limit_Type.Corner_Count >= Min_Corners);

   --  Altitude in whole feet. In this model, feet above mean sea level
   --  and flight_level*100 are the same.
   type Altitude_Ft_Type is range 0 .. Unlimited_Altitude_Ft;

   --  How a limit is written: SFC, 2500 FT AMSL, FL 95 or UNL.
   type Limit_Reference_Type is (Surface, Feet_Amsl, Flight_Level, Unlimited);

   --  A vertical limit
   --  e.g. "FL 95":
   --  Reference: Flight_Level,
   --  Altitude_Ft: 9500
   type Vertical_Limit_Type is record
      Reference   : Limit_Reference_Type;
      Altitude_Ft : Altitude_Ft_Type;
   end record
     with Dynamic_Predicate =>
       (case Vertical_Limit_Type.Reference is
          when Surface      =>
            Vertical_Limit_Type.Altitude_Ft = Altitude_Ft_Type'First,
          when Unlimited    =>
            Vertical_Limit_Type.Altitude_Ft = Altitude_Ft_Type'Last,
          when Flight_Level =>
            Vertical_Limit_Type.Altitude_Ft mod Feet_Per_Flight_Level = 0,
          when Feet_Amsl    => True);

   type Airspace_Kind_Type is (CTR, TMA, CTA);

   type Airspace_Class_Type is
     (Class_A, Class_B, Class_C, Class_D, Class_E, Class_F, Class_G);

   type Control_Unit_Type is (TWR, APP, ACC);

   --  An aerodrome, e.g. APTW at 600000N 0170000E.
   type Aerodrome_Type is record
      Name               : Name_Type;
      Reference_Position : Position_Type;
   end record;

   --  An airspace volume, e.g. CTR-W: a class D control zone of ANSP-WEST,
   --  controlled by the tower, a circle of 10 NM from SFC to 2500 FT AMSL.
   type Airspace_Volume_Type is record
      Name          : Name_Type;
      Kind          : Airspace_Kind_Type;
      Class         : Airspace_Class_Type;
      Ansp          : Name_Type;
      Unit          : Control_Unit_Type;
      Lateral_Limit : Lateral_Limit_Type;
      Upper_Limit   : Vertical_Limit_Type;
      Lower_Limit   : Vertical_Limit_Type;
   end record
     with Dynamic_Predicate =>
       Is_Below
         (Airspace_Volume_Type.Lower_Limit, Airspace_Volume_Type.Upper_Limit);

   --  A named position that routes pass through, e.g. CORDA at
   --  602000N 0250000E.
   type Significant_Point_Type is record
      Name     : Name_Type;
      Position : Position_Type;
   end record;

   type Aerodrome_Count_Type is range 0 .. Max_Aerodromes_Count;
   subtype Aerodrome_Index_Type is Aerodrome_Count_Type
     range 1 .. Max_Aerodromes_Count;

   type Aerodromes_Array_Type is
     array (Aerodrome_Index_Type range <>) of Aerodrome_Type;

   type Airspace_Volume_Count_Type is range 0 .. Max_Airspace_Volumes_Count;
   subtype Airspace_Volume_Index_Type is Airspace_Volume_Count_Type
     range 1 .. Max_Airspace_Volumes_Count;

   type Airspace_Volumes_Array_Type is
     array (Airspace_Volume_Index_Type range <>) of Airspace_Volume_Type;

   type Significant_Point_Count_Type is
     range 0 .. Max_Significant_Points_Count;
   subtype Significant_Point_Index_Type is Significant_Point_Count_Type
     range 1 .. Max_Significant_Points_Count;

   type Significant_Points_Array_Type is
     array (Significant_Point_Index_Type range <>) of Significant_Point_Type;

   --  All aerodromes, airspace volumes and significant points of one
   --  airspace description.
   type Aeronautical_Data_Type
     (Aerodrome_Count         : Aerodrome_Count_Type;
      Airspace_Volume_Count   : Airspace_Volume_Count_Type;
      Significant_Point_Count : Significant_Point_Count_Type)
   is record
      Aerodromes         : Aerodromes_Array_Type (1 .. Aerodrome_Count);
      Airspace_Volumes   :
        Airspace_Volumes_Array_Type (1 .. Airspace_Volume_Count);
      Significant_Points :
        Significant_Points_Array_Type (1 .. Significant_Point_Count);
   end record;

   --  Parts of the text of a vertical limit in AIP.
   Surface_Text        : constant String := "SFC";
   Unlimited_Text      : constant String := "UNL";
   Flight_Level_Prefix : constant String := "FL ";
   Feet_Amsl_Suffix    : constant String := " FT AMSL";

   --  True if the text is a name made only of upper-case letters A to Z,
   --  digits and hyphens, e.g. "CTA-W-UPPER". The empty text is not one.
   function Is_Valid_Identifier (Text : String) return Boolean is
     (Text'Length > 0
      and then
        (for all Symbol of Text => Symbol in 'A' .. 'Z' | '0' .. '9' | '-'));

   --  True if two positions read from text are the same point on the Earth,
   --  also when written differently: e.g. 0 deg N and 0 deg S, 180 deg E
   --  and 180 deg W, or a pole with any longitude.
   function Is_Same_Point (First, Second : Position_Type) return Boolean;

   --  True if the first limit is lower than the second, e.g. 2500 FT AMSL
   --  is below FL 95.
   function Is_Below (Lower, Upper : Vertical_Limit_Type) return Boolean is
     (Lower.Altitude_Ft < Upper.Altitude_Ft);

   --  How a limit is written in AIP text, always in the same form, e.g.
   --  "FL 95" for flight level 95, also when it was read as "FL 095".
   function Limit_Text (Limit : Vertical_Limit_Type) return String;

   --  How an airspace kind is written in AIP text, e.g. "CTA".
   function Airspace_Kind_Text (Kind : Airspace_Kind_Type) return String is
     (case Kind is
        when CTR => "CTR",
        when TMA => "TMA",
        when CTA => "CTA");

   --  How an airspace class is written in AIP text, e.g. "C".
   function Airspace_Class_Text (Class : Airspace_Class_Type) return String is
     (case Class is
        when Class_A => "A",
        when Class_B => "B",
        when Class_C => "C",
        when Class_D => "D",
        when Class_E => "E",
        when Class_F => "F",
        when Class_G => "G");

   --  How a control unit is written in AIP text, e.g. "ACC".
   function Control_Unit_Text (Unit : Control_Unit_Type) return String is
     (case Unit is
        when TWR => "TWR",
        when APP => "APP",
        when ACC => "ACC");

end Aeronautical_Data;
