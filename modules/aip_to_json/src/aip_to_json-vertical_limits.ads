--  Vertical limits of airspace volumes and reading them from text written
--  as in AIP.

package Aip_To_Json.Vertical_Limits with Preelaborate is

   Feet_Per_Flight_Level : constant := 100;

   --  Highest altitude of the model, used for UNL: FL 660.
   Unlimited_Altitude_Ft : constant := 66_000;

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

   --  Reasons why a text is not a valid vertical limit.
   type Vertical_Limit_Error_Type is
     (Unknown_Form,
      Not_A_Number,
      Altitude_Out_Of_Range,
      Unexpected_Error);

   --  A vertical limit, or the reason why it could not be read.
   type Vertical_Limit_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Limit : Vertical_Limit_Type;
         when False => Error : Vertical_Limit_Error_Type;
      end case;
   end record;

   --  Reads a vertical limit written as SFC, "<n> FT AMSL", "FL <n>" or UNL,
   --  and returns it or the reason why it is not valid.
   function Parse_Vertical_Limit
     (Text : String) return Vertical_Limit_Result_Type;

   --  How a limit is written in AIP text, always in the same form, e.g.
   --  "FL 95" for flight level 95, also when it was read as "FL 095".
   function Limit_Text (Limit : Vertical_Limit_Type) return String;

   --  True if the first limit is lower than the second, e.g. 2500 FT AMSL
   --  is below FL 95.
   function Is_Below (Lower, Upper : Vertical_Limit_Type) return Boolean is
     (Lower.Altitude_Ft < Upper.Altitude_Ft);

end Aip_To_Json.Vertical_Limits;
