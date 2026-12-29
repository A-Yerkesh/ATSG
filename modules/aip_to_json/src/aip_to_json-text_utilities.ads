--  Small tools for checking and reading text, shared by the packages that
--  read the pseudo-AIP airspace description.

with Ada.Characters.Handling;
with Ada.Characters.Latin_1;
with Ada.Strings;
with Ada.Strings.Fixed;

package Aip_To_Json.Text_Utilities with Preelaborate is

   --  Reasons why a text is not a whole number.
   type Whole_Number_Error_Type is
     (Not_A_Number,
      Too_Many_Digits,
      Unexpected_Error);

   --  A whole number, or the reason why it could not be read.
   type Whole_Number_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Value : Natural;
         when False => Error : Whole_Number_Error_Type;
      end case;
   end record;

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

   --  True if the text is a name made only of upper-case letters A to Z,
   --  digits and hyphens, e.g. "CTA-W-UPPER". The empty text is not one.
   function Is_Valid_Identifier (Text : String) return Boolean is
     (Text'Length > 0
      and then
        (for all Symbol of Text => Symbol in 'A' .. 'Z' | '0' .. '9' | '-'));

   --  True if the text contains a tab character.
   function Has_Tab (Text : String) return Boolean is
     (for some Symbol of Text => Symbol = Ada.Characters.Latin_1.HT);

   --  A line without its comment and without the spaces around the rest,
   --  e.g. "  UPPER     FL 245   # top" gives "UPPER     FL 245".
   function Content_Of (Line : String) return String;

   --  The keyword of a statement, e.g. "UPPER" of "UPPER     FL 245".
   function Keyword_Of (Statement : String) return String;

   --  The value of a statement after its keyword and the spaces that follow
   --  it, e.g. "FL 245" of "UPPER     FL 245", or "" of "END".
   function Value_Of (Statement : String) return String;

   --  Whole number written in decimal digits, with any number of leading
   --  zeros, e.g. "095" gives 95, or the reason why the text is not one.
   function Parse_Whole_Number
     (Text : String) return Whole_Number_Result_Type;

   --  A whole number in decimal digits, without leading zeros or spaces,
   --  e.g. "95" for 95.
   function Whole_Number_Text (Value : Natural) return String is
     (Ada.Strings.Fixed.Trim (Natural'Image (Value), Ada.Strings.Left));

end Aip_To_Json.Text_Utilities;
