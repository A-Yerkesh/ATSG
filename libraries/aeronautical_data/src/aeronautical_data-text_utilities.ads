--  Small tools for writing values as text.

with Ada.Strings;
with Ada.Strings.Fixed;

package Aeronautical_Data.Text_Utilities with Preelaborate is

   --  A whole number in decimal digits, without leading zeros or spaces,
   --  e.g. "95" for 95.
   function Whole_Number_Text (Value : Natural) return String is
     (Ada.Strings.Fixed.Trim (Natural'Image (Value), Ada.Strings.Left));

end Aeronautical_Data.Text_Utilities;
