--  Reading lateral limits of airspace volumes from text written as in AIP.

with Aeronautical_Data;

package Aip_Reader.Lateral_Limit_Parser is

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
         when True  => Limit : Aeronautical_Data.Lateral_Limit_Type;
         when False => Error : Lateral_Limit_Error_Type;
      end case;
   end record;

   --  Reads a lateral limit written as "CIRCLE RADIUS <n> NM CENTRED ON
   --  <position>" or as corners separated by " - ", and returns it or the
   --  reason why it is not valid.
   function Parse_Lateral_Limit
     (Text : String) return Lateral_Limit_Result_Type;

end Aip_Reader.Lateral_Limit_Parser;
