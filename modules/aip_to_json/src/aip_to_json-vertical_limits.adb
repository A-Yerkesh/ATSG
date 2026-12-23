with Ada.Strings;
with Ada.Strings.Fixed;
with Ada.Strings.Maps;
with Aip_To_Json.Text_Checks;

package body Aip_To_Json.Vertical_Limits is

   Surface_Text        : constant String := "SFC";
   Unlimited_Text      : constant String := "UNL";
   Flight_Level_Prefix : constant String := "FL ";
   Feet_Amsl_Suffix    : constant String := " FT AMSL";

   --  Most digits a valid number can have after its leading zeros, as many
   --  as the highest altitude has:
   --    Altitude_Ft_Type'Image (66000) = " 66000"   (space for the sign)
   --    Altitude_Ft_Type'Width         = 6
   --    Max_Significant_Digits         = 6 - 1 = 5
   Max_Significant_Digits : constant Positive := Altitude_Ft_Type'Width - 1;

   --  A whole number, or the reason why it could not be read.
   type Number_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Value : Natural;
         when False => Error : Vertical_Limit_Error_Type;
      end case;
   end record;

   --  Number written in decimal digits, e.g. "095" gives 95, or the reason
   --  why the text is not a number small enough for an altitude.
   function Parse_Number (Text : String) return Number_Result_Type;

   function Parse_Number (Text : String) return Number_Result_Type is
      Zero_Digit_Set : constant Ada.Strings.Maps.Character_Set :=
        Ada.Strings.Maps.To_Set ('0');
      First_Significant_Digit  : constant Natural :=
        Ada.Strings.Fixed.Index
          (Text, Zero_Digit_Set, Test => Ada.Strings.Outside);
      Significant_Digits : constant Natural :=
        (if First_Significant_Digit = 0 then 0
         else Text'Last - First_Significant_Digit + 1);

      Is_Number       : constant Boolean :=
        Text'Length > 0 and then Text_Checks.Is_All_Digits (Text);
      Is_Short_Enough : constant Boolean :=
        Significant_Digits <= Max_Significant_Digits;
   begin
      return
        (if Is_Number and then Is_Short_Enough then
           (Parsed_Successfully => True, Value => Natural'Value (Text))
         elsif not Is_Number then
           (Parsed_Successfully => False, Error => Not_A_Number)
         elsif not Is_Short_Enough then
           (Parsed_Successfully => False, Error => Altitude_Out_Of_Range)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Number;

   --  References whose limits are written with a number: FT AMSL and FL.
   subtype Numeric_Limit_Reference_Type is Limit_Reference_Type
     with Static_Predicate =>
       Numeric_Limit_Reference_Type in Feet_Amsl | Flight_Level;

   --  Limit from the number in its text, e.g. 95 as a flight level gives
   --  9500 ft, or the reason why it is above the highest altitude.
   function To_Limit
     (Number    : Natural;
      Reference : Numeric_Limit_Reference_Type)
      return Vertical_Limit_Result_Type;

   function To_Limit
     (Number    : Natural;
      Reference : Numeric_Limit_Reference_Type)
      return Vertical_Limit_Result_Type
   is
      Feet_Per_Unit : constant Positive :=
        (case Reference is
           when Flight_Level => Feet_Per_Flight_Level,
           when Feet_Amsl    => 1);
      Altitude_Ft   : constant Natural := Number * Feet_Per_Unit;
      Is_In_Range   : constant Boolean := Altitude_Ft <= Unlimited_Altitude_Ft;
   begin
      return
        (if Is_In_Range then
           (Parsed_Successfully => True,
            Limit               =>
              (Reference   => Reference,
               Altitude_Ft => Altitude_Ft_Type (Altitude_Ft)))
         else
           (Parsed_Successfully => False, Error => Altitude_Out_Of_Range));
   end To_Limit;

   --  Limit from the number part of its text, e.g. "095" as a flight level
   --  gives 9500 ft, or the reason why the number is not valid.
   function Parse_Number_Limit
     (Number_Text : String;
      Reference   : Numeric_Limit_Reference_Type)
      return Vertical_Limit_Result_Type;

   function Parse_Number_Limit
     (Number_Text : String;
      Reference   : Numeric_Limit_Reference_Type)
      return Vertical_Limit_Result_Type
   is
      Number : constant Number_Result_Type := Parse_Number (Number_Text);
   begin
      return
        (if Number.Parsed_Successfully then
           To_Limit (Number.Value, Reference)
         else
           (Parsed_Successfully => False, Error => Number.Error));
   end Parse_Number_Limit;

   function Parse_Vertical_Limit
     (Text : String) return Vertical_Limit_Result_Type
   is
      Is_Surface      : constant Boolean := Text = Surface_Text;
      Is_Unlimited    : constant Boolean := Text = Unlimited_Text;
      Is_Flight_Level : constant Boolean :=
        Text_Checks.Starts_With (Text, Flight_Level_Prefix);
      Is_Feet_Amsl    : constant Boolean :=
        Text_Checks.Ends_With (Text, Feet_Amsl_Suffix);
      Is_Known_Form   : constant Boolean :=
        Is_Surface or else Is_Unlimited or else Is_Flight_Level
        or else Is_Feet_Amsl;
   begin
      return
        (if Is_Surface then
           (Parsed_Successfully => True,
            Limit               =>
              (Reference => Surface, Altitude_Ft => Altitude_Ft_Type'First))
         elsif Is_Unlimited then
           (Parsed_Successfully => True,
            Limit               =>
              (Reference => Unlimited, Altitude_Ft => Altitude_Ft_Type'Last))
         elsif Is_Flight_Level then
           Parse_Number_Limit
             (Number_Text =>
                Text (Text'First + Flight_Level_Prefix'Length .. Text'Last),
              Reference   => Flight_Level)
         elsif Is_Feet_Amsl then
           Parse_Number_Limit
             (Number_Text =>
                Text (Text'First .. Text'Last - Feet_Amsl_Suffix'Length),
              Reference   => Feet_Amsl)
         elsif not Is_Known_Form then
           (Parsed_Successfully => False, Error => Unknown_Form)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Vertical_Limit;

end Aip_To_Json.Vertical_Limits;
