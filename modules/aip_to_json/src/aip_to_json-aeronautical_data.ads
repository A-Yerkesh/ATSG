--  Aerodromes, airspace volumes and significant points defined by a
--  pseudo-AIP airspace description, as read from one file.

with Ada.Strings.Bounded;
with Aip_To_Json.Coordinates;
with Aip_To_Json.Enumeration_Texts;
with Aip_To_Json.Lateral_Limits;
with Aip_To_Json.Text_Utilities;
with Aip_To_Json.Vertical_Limits;

package Aip_To_Json.Aeronautical_Data is

   Max_Name_Length              : constant := 24;
   Max_Aerodromes_Count         : constant := 10;
   Max_Airspace_Volumes_Count   : constant := 100;
   Max_Significant_Points_Count : constant := 10;

   package Names is new Ada.Strings.Bounded.Generic_Bounded_Length
     (Max => Max_Name_Length);

   --  An identifier such as APTW or CTA-W-UPPER.
   subtype Name_Type is Names.Bounded_String
     with Dynamic_Predicate =>
       Text_Utilities.Is_Valid_Identifier (Names.To_String (Name_Type));

   type Airspace_Kind_Type is (CTR, TMA, CTA);

   type Airspace_Class_Type is
     (Class_A, Class_B, Class_C, Class_D, Class_E, Class_F, Class_G);

   type Control_Unit_Type is (TWR, APP, ACC);

   --  An aerodrome, e.g. APTW at 600000N 0170000E.
   type Aerodrome_Type is record
      Name               : Name_Type;
      Reference_Position : Coordinates.Position_Type;
   end record;

   --  An airspace volume, e.g. CTR-W: a class D control zone of ANSP-WEST,
   --  controlled by the tower, a circle of 10 NM from SFC to 2500 FT AMSL.
   type Airspace_Volume_Type is record
      Name          : Name_Type;
      Kind          : Airspace_Kind_Type;
      Class         : Airspace_Class_Type;
      Ansp          : Name_Type;
      Unit          : Control_Unit_Type;
      Lateral_Limit : Lateral_Limits.Lateral_Limit_Type;
      Upper_Limit   : Vertical_Limits.Vertical_Limit_Type;
      Lower_Limit   : Vertical_Limits.Vertical_Limit_Type;
   end record
     with Dynamic_Predicate =>
       Vertical_Limits.Is_Below
         (Airspace_Volume_Type.Lower_Limit, Airspace_Volume_Type.Upper_Limit);

   --  A named position that routes pass through, e.g. CORDA at
   --  602000N 0250000E.
   type Significant_Point_Type is record
      Name     : Name_Type;
      Position : Coordinates.Position_Type;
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

   --  All aerodromes, airspace volumes and significant points of one file.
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

   package Airspace_Kind_Texts is
     new Enumeration_Texts (Airspace_Kind_Type, Airspace_Kind_Text);
   package Airspace_Class_Texts is
     new Enumeration_Texts (Airspace_Class_Type, Airspace_Class_Text);
   package Control_Unit_Texts is
     new Enumeration_Texts (Control_Unit_Type, Control_Unit_Text);

end Aip_To_Json.Aeronautical_Data;
