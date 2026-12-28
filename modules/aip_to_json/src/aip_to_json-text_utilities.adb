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

   Comment_Marker : constant String := "#";
   Space          : constant String := " ";

   function Content_Of (Line : String) return String is
      Comment_First      : constant Natural :=
        Ada.Strings.Fixed.Index (Line, Comment_Marker);
      Last_Before_Comment : constant Natural :=
        (if Comment_First = 0 then Line'Last else Comment_First - 1);
   begin
      return
        Ada.Strings.Fixed.Trim
          (Line (Line'First .. Last_Before_Comment), Ada.Strings.Both);
   end Content_Of;

   function Keyword_Of (Statement : String) return String is
      First_Space  : constant Natural :=
        Ada.Strings.Fixed.Index (Statement, Space);
      Keyword_Last : constant Natural :=
        (if First_Space = 0 then Statement'Last else First_Space - 1);
   begin
      return Statement (Statement'First .. Keyword_Last);
   end Keyword_Of;

   function Value_Of (Statement : String) return String is
      First_Space : constant Natural :=
        Ada.Strings.Fixed.Index (Statement, Space);
   begin
      return
        (if First_Space = 0 then ""
         else
           Ada.Strings.Fixed.Trim
             (Statement (First_Space .. Statement'Last), Ada.Strings.Left));
   end Value_Of;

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
