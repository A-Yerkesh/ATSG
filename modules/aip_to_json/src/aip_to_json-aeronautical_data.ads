--  Aerodromes and airspace volumes defined by a pseudo-AIP airspace
--  description, as read from one file.

with Ada.Strings.Bounded;
with Aip_To_Json.Coordinates;
with Aip_To_Json.Lateral_Limits;
with Aip_To_Json.Text_Utilities;
with Aip_To_Json.Vertical_Limits;

package Aip_To_Json.Aeronautical_Data is

   Max_Name_Length            : constant := 24;
   Max_Aerodromes_Count       : constant := 10;
   Max_Airspace_Volumes_Count : constant := 100;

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

   --  All aerodromes and airspace volumes of one file.
   type Aeronautical_Data_Type
     (Aerodrome_Count       : Aerodrome_Count_Type;
      Airspace_Volume_Count : Airspace_Volume_Count_Type)
   is record
      Aerodromes       : Aerodromes_Array_Type (1 .. Aerodrome_Count);
      Airspace_Volumes :
        Airspace_Volumes_Array_Type (1 .. Airspace_Volume_Count);
   end record;

end Aip_To_Json.Aeronautical_Data;
