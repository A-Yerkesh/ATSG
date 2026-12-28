--  Small tools for writing values as JSON text, e.g. a name as "CTR-W"
--  with its quotes.

with Interfaces;

package Aip_To_Json.Json_Utilities is

   subtype Decimal_Count_Type is Positive range 1 .. 15;

   --  A text as a JSON string: in quotes, with the characters that JSON
   --  does not allow written as escapes, e.g. "FL 245" for FL 245.
   function Json_String (Text : String) return String;

   --  A number with the given number of decimals, e.g. 60.202222 for
   --  60.2022222 with 6 decimals.
   function Json_Decimal
     (Value    : Interfaces.IEEE_Float_64;
      Decimals : Decimal_Count_Type) return String;

   --  A whole number, e.g. 10.
   function Json_Whole_Number (Value : Natural) return String;

end Aip_To_Json.Json_Utilities;
