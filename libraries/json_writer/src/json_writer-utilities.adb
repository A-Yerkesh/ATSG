with Ada.Characters.Latin_1;
with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with Aeronautical_Data.Text_Utilities;

package body Json_Writer.Utilities is

   package Real_Text_IO is new Ada.Text_IO.Float_IO (Interfaces.IEEE_Float_64);

   Hex_Base : constant := 16;

   --  Room for the longest number written: a sign, the 309 digits of the
   --  largest 64-bit number before its point, the point and the decimals:
   --    1 + 309 + 1 + 15 = 326
   Longest_Number_Length : constant :=
     1 + 309 + 1 + Decimal_Count_Type'Last;

   Quote      : constant Character := '"';
   Hex_Digits : constant String := "0123456789ABCDEF";

   --  The two hexadecimal digits of a number below 256, e.g. "E9" for 233:
   --    233 / 16 = 14, which is E;  233 mod 16 = 9, which is 9.
   function Two_Hex_Digits (Value : Natural) return String is
     [Hex_Digits (Hex_Digits'First + Value / Hex_Base),
      Hex_Digits (Hex_Digits'First + Value mod Hex_Base)]
     with Pre => Value < Hex_Base * Hex_Base;

   --  How a character is written inside a JSON string, e.g. \" for a quote,
   --  \n for a line feed and \u00E9 for an e with an acute accent.
   function Escaped (Symbol : Character) return String is
     (case Symbol is
        when '"'                        => "\""",
        when '\'                        => "\\",
        when Ada.Characters.Latin_1.LF  => "\n",
        when Ada.Characters.Latin_1.CR  => "\r",
        when Ada.Characters.Latin_1.HT  => "\t",
        when ' ' | '!' | '#' .. '[' | ']' .. '~' =>
          [Symbol],
        when others                     =>
          "\u00" & Two_Hex_Digits (Character'Pos (Symbol)));

   function Json_String (Text : String) return String is
      Escaped_Length : constant Natural :=
        [for Symbol of Text => Escaped (Symbol)'Length]'Reduce ("+", 0);
      Result         : String (1 .. Escaped_Length + 2);
      Next_Free      : Positive := Result'First + 1;
   begin
      Result (Result'First) := Quote;
      for Symbol of Text loop
         declare
            Escape : constant String := Escaped (Symbol);
         begin
            Result (Next_Free .. Next_Free + Escape'Length - 1) := Escape;
            Next_Free := Next_Free + Escape'Length;
         end;
      end loop;
      Result (Result'Last) := Quote;
      return Result;
   end Json_String;

   function Json_Decimal
     (Value    : Interfaces.IEEE_Float_64;
      Decimals : Decimal_Count_Type) return String
   is
      Buffer : String (1 .. Longest_Number_Length);
   begin
      Real_Text_IO.Put
        (To => Buffer, Item => Value, Aft => Decimals, Exp => 0);
      return Ada.Strings.Fixed.Trim (Buffer, Ada.Strings.Left);
   end Json_Decimal;

   function Json_Whole_Number (Value : Natural) return String is
     (Aeronautical_Data.Text_Utilities.Whole_Number_Text (Value));

end Json_Writer.Utilities;
