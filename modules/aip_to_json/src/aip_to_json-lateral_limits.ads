--  Lateral limits of airspace volumes and reading them from text written
--  as in AIP.

with Aip_To_Json.Coordinates;

package Aip_To_Json.Lateral_Limits is

   Min_Corners   : constant := 3;
   Max_Corners   : constant := 20;
   Min_Radius_NM : constant := 1;
   Max_Radius_NM : constant := 500;

   type Shape_Type is (Circle, Polygon);

   --  Radius of a circle in whole nautical miles.
   type Radius_NM_Type is range Min_Radius_NM .. Max_Radius_NM;

   --  Number of corners: none for a circle, 3 to 20 for a polygon.
   type Corner_Count_Type is range 0 .. Max_Corners;
   subtype Corner_Index_Type is Corner_Count_Type range 1 .. Max_Corners;

   --  Corners of a polygon, in the order of the text.
   type Corners_Type is
     array (Corner_Index_Type range <>) of Coordinates.Position_Type;

   --  A lateral limit, e.g. a circle of 10 NM centred on 600000N 0170000E,
   --  or a polygon with 4 corners. The defaults of shape and corner count
   --  let lateral limits of any shape be stored side by side in a list.
   type Lateral_Limit_Type
     (Shape        : Shape_Type        := Circle;
      Corner_Count : Corner_Count_Type := 0)
   is record
      case Shape is
         when Circle =>
            Centre    : Coordinates.Position_Type;
            Radius_NM : Radius_NM_Type;
         when Polygon =>
            Corners   : Corners_Type (1 .. Corner_Count);
      end case;
   end record
     with Dynamic_Predicate =>
       (case Lateral_Limit_Type.Shape is
          when Circle  => Lateral_Limit_Type.Corner_Count = 0,
          when Polygon => Lateral_Limit_Type.Corner_Count >= Min_Corners);

   --  Reasons why a text is not a valid lateral limit.
   type Lateral_Limit_Error_Type is
     (Unknown_Form,
      Wrong_Circle_Form,
      Radius_Not_A_Number,
      Radius_Out_Of_Range,
      Invalid_Position,
      Too_Few_Corners,
      Too_Many_Corners,
      First_Corner_Repeated,
      Unexpected_Error);

   --  A lateral limit, or the reason why it could not be read.
   type Lateral_Limit_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Limit : Lateral_Limit_Type;
         when False => Error : Lateral_Limit_Error_Type;
      end case;
   end record;

   --  Reads a lateral limit written as "CIRCLE RADIUS <n> NM CENTRED ON
   --  <position>" or as corners separated by " - ", and returns it or the
   --  reason why it is not valid.
   function Parse_Lateral_Limit
     (Text : String) return Lateral_Limit_Result_Type;

end Aip_To_Json.Lateral_Limits;
