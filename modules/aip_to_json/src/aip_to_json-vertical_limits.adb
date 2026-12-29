with Aip_To_Json.Text_Utilities;

package body Aip_To_Json.Vertical_Limits is

   --  References whose limits are written with a number: FT AMSL and FL.
   subtype Numeric_Limit_Reference_Type is Limit_Reference_Type
     with Static_Predicate =>
       Numeric_Limit_Reference_Type in Feet_Amsl | Flight_Level;

   Surface_Text        : constant String := "SFC";
   Unlimited_Text      : constant String := "UNL";
   Flight_Level_Prefix : constant String := "FL ";
   Feet_Amsl_Suffix    : constant String := " FT AMSL";

   --  Error of a vertical limit for the reason why its number could not be
   --  read.
   function To_Limit_Error
     (Error : Text_Utilities.Whole_Number_Error_Type)
      return Vertical_Limit_Error_Type
   is (case Error is
         when Text_Utilities.Not_A_Number     => Not_A_Number,
         when Text_Utilities.Too_Many_Digits  => Altitude_Out_Of_Range,
         when Text_Utilities.Unexpected_Error => Unexpected_Error);

   --  Limit from the number in its text, e.g. 95 as a flight level gives
   --  9500 ft, or the reason why it is above the highest altitude.
   function To_Limit
     (Number    : Natural;
      Reference : Numeric_Limit_Reference_Type)
      return Vertical_Limit_Result_Type;

   --  Limit from the number part of its text, e.g. "095" as a flight level
   --  gives 9500 ft, or the reason why the number is not valid.
   function Parse_Number_Limit
     (Number_Text : String;
      Reference   : Numeric_Limit_Reference_Type)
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
      Is_In_Range   : constant Boolean :=
        Number <= Unlimited_Altitude_Ft / Feet_Per_Unit;
   begin
      return
        (if Is_In_Range then
           (Parsed_Successfully => True,
            Limit               =>
              (Reference   => Reference,
               Altitude_Ft => Altitude_Ft_Type (Number * Feet_Per_Unit)))
         else
           (Parsed_Successfully => False, Error => Altitude_Out_Of_Range));
   end To_Limit;

   function Parse_Number_Limit
     (Number_Text : String;
      Reference   : Numeric_Limit_Reference_Type)
      return Vertical_Limit_Result_Type
   is
      Number : constant Text_Utilities.Whole_Number_Result_Type :=
        Text_Utilities.Parse_Whole_Number (Number_Text);
   begin
      return
        (if Number.Parsed_Successfully then
           To_Limit (Number.Value, Reference)
         else
           (Parsed_Successfully => False,
            Error               => To_Limit_Error (Number.Error)));
   end Parse_Number_Limit;

   function Parse_Vertical_Limit
     (Text : String) return Vertical_Limit_Result_Type
   is
      Is_Surface      : constant Boolean := Text = Surface_Text;
      Is_Unlimited    : constant Boolean := Text = Unlimited_Text;
      Is_Flight_Level : constant Boolean :=
        Text_Utilities.Starts_With (Text, Flight_Level_Prefix);
      Is_Feet_Amsl    : constant Boolean :=
        Text_Utilities.Ends_With (Text, Feet_Amsl_Suffix);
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

   function Limit_Text (Limit : Vertical_Limit_Type) return String is
      Altitude_Ft : constant Natural := Natural (Limit.Altitude_Ft);
   begin
      return
        (case Limit.Reference is
           when Surface      => Surface_Text,
           when Unlimited    => Unlimited_Text,
           when Feet_Amsl    =>
             Text_Utilities.Whole_Number_Text (Altitude_Ft)
             & Feet_Amsl_Suffix,
           when Flight_Level =>
             Flight_Level_Prefix
             & Text_Utilities.Whole_Number_Text
                 (Altitude_Ft / Feet_Per_Flight_Level));
   end Limit_Text;

end Aip_To_Json.Vertical_Limits;
