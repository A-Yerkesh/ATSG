--  Reading vertical limits of airspace volumes from text written as in AIP.

with Aeronautical_Data;

package Aip_Reader.Vertical_Limit_Parser is

   --  Reasons why a text is not a valid vertical limit.
   type Vertical_Limit_Error_Type is
     (Unknown_Form,
      Not_A_Number,
      Altitude_Out_Of_Range,
      Unexpected_Error);

   --  A vertical limit, or the reason why it could not be read.
   type Vertical_Limit_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Limit : Aeronautical_Data.Vertical_Limit_Type;
         when False => Error : Vertical_Limit_Error_Type;
      end case;
   end record;

   --  Reads a vertical limit written as SFC, "<n> FT AMSL", "FL <n>" or UNL,
   --  and returns it or the reason why it is not valid.
   function Parse_Vertical_Limit
     (Text : String) return Vertical_Limit_Result_Type;

end Aip_Reader.Vertical_Limit_Parser;
