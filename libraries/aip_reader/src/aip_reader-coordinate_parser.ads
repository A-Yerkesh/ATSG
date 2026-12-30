--  Reading geographic positions from coordinate text written as in AIP.

with Aeronautical_Data;

package Aip_Reader.Coordinate_Parser is

   --  Reasons why a coordinate text is not a valid position.
   type Position_Error_Type is
     (Wrong_Length,
      Wrong_Separator,
      Not_A_Digit,
      Wrong_Hemisphere,
      Degrees_Out_Of_Range,
      Minutes_Out_Of_Range,
      Seconds_Out_Of_Range,
      Unexpected_Error);

   --  A position, or the reason why it could not be read.
   type Position_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Position : Aeronautical_Data.Position_Type;
         when False => Error    : Position_Error_Type;
      end case;
   end record;

   --  Reads a position written as "DDMMSSN DDDMMSSE"
   --  and outputs parsed position or a failure reason.
   function Parse_Position (Text : String) return Position_Result_Type;

end Aip_Reader.Coordinate_Parser;
