--  Simple checks on text, shared by the packages that read the pseudo-AIP
--  airspace description.

with Ada.Characters.Handling;

package Aip_To_Json.Text_Checks with Pure is

   --  True if every character is a decimal digit, e.g. "601208".
   function Is_All_Digits (Text : String) return Boolean is
     (for all Symbol of Text => Ada.Characters.Handling.Is_Digit (Symbol));

   --  True if the text begins with the prefix, e.g. "FL 95" with "FL ".
   function Starts_With (Text, Prefix : String) return Boolean is
     (Text'Length >= Prefix'Length
      and then Text (Text'First .. Text'First + Prefix'Length - 1) = Prefix);

   --  True if the text ends with the suffix, e.g. "2500 FT AMSL" with
   --  " FT AMSL".
   function Ends_With (Text, Suffix : String) return Boolean is
     (Text'Length >= Suffix'Length
      and then Text (Text'Last - Suffix'Length + 1 .. Text'Last) = Suffix);

end Aip_To_Json.Text_Checks;
