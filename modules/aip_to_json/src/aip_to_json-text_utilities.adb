with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Strings.Maps;

package body Aip_To_Json.Text_Utilities is

   --  Most digits a number can have after its leading zeros and still
   --  always fit:
   --    Natural'Image (Natural'Last) = " 2147483647"   (space for the sign)
   --    Natural'Width                = 11, so the largest has 10 digits
   --    Max_Significant_Digits       = 11 - 2 = 9, since not every
   --                                   10-digit number fits
   Max_Significant_Digits : constant := Natural'Width - 2;

   function Parse_Whole_Number
     (Text : String) return Whole_Number_Result_Type
   is
      Zero_Digit_Set : constant Ada.Strings.Maps.Character_Set :=
        Ada.Strings.Maps.To_Set ('0');
      First_Significant_Digit : constant Natural :=
        Ada.Strings.Fixed.Index
          (Text, Zero_Digit_Set, Test => Ada.Strings.Outside);
      Significant_Digits      : constant Natural :=
        (if First_Significant_Digit = 0 then 0
         else Text'Last - First_Significant_Digit + 1);

      Is_Number       : constant Boolean :=
        Text'Length > 0 and then Is_All_Digits (Text);
      Is_Short_Enough : constant Boolean :=
        Significant_Digits <= Max_Significant_Digits;
   begin
      return
        (if Is_Number and then Is_Short_Enough then
           (Parsed_Successfully => True, Value => Natural'Value (Text))
         elsif not Is_Number then
           (Parsed_Successfully => False, Error => Not_A_Number)
         elsif not Is_Short_Enough then
           (Parsed_Successfully => False, Error => Too_Many_Digits)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Whole_Number;

end Aip_To_Json.Text_Utilities;
