--  Geographic positions and reading them from coordinate text written as
--  in AIP.

with Interfaces;

package Aip_To_Json.Coordinates is

   --  An angle in decimal degrees, as a 64-bit floating number.
   type Degrees_Type is new Interfaces.IEEE_Float_64;

   subtype Latitude_Deg_Type is Degrees_Type range -90.0 .. 90.0;
   subtype Longitude_Deg_Type is Degrees_Type range -180.0 .. 180.0;

   --  A point on the Earth's surface. North and east are positive.
   type Position_Type is record
      Latitude_Deg  : Latitude_Deg_Type;
      Longitude_Deg : Longitude_Deg_Type;
   end record;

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
         when True  => Position : Position_Type;
         when False => Error    : Position_Error_Type;
      end case;
   end record;

   --  Reads a position written as "DDMMSSN DDDMMSSE"
   --  and outputs parsed position or a failure reason.
   function Parse_Position (Text : String) return Position_Result_Type;

   --  True if two positions read from text are the same point on the Earth,
   --  also when written differently: e.g. 0 deg N and 0 deg S, 180 deg E
   --  and 180 deg W, or a pole with any longitude.
   function Is_Same_Point (First, Second : Position_Type) return Boolean;

end Aip_To_Json.Coordinates;
