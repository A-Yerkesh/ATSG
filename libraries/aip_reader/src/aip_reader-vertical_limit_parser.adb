with Aip_Reader.Text_Utilities;

package body Aip_Reader.Vertical_Limit_Parser is

   --  References whose limits are written with a number: FT AMSL and FL.
   subtype Numeric_Limit_Reference_Type is
     Aeronautical_Data.Limit_Reference_Type
     with Static_Predicate =>
       Numeric_Limit_Reference_Type in
         Aeronautical_Data.Feet_Amsl | Aeronautical_Data.Flight_Level;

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
           when Aeronautical_Data.Flight_Level =>
             Aeronautical_Data.Feet_Per_Flight_Level,
           when Aeronautical_Data.Feet_Amsl    => 1);
      Is_In_Range   : constant Boolean :=
        Number <= Aeronautical_Data.Unlimited_Altitude_Ft / Feet_Per_Unit;
   begin
      return
        (if Is_In_Range then
           (Parsed_Successfully => True,
            Limit               =>
              (Reference   => Reference,
               Altitude_Ft =>
                 Aeronautical_Data.Altitude_Ft_Type (Number * Feet_Per_Unit)))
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
      Flight_Level_Prefix : String renames
        Aeronautical_Data.Flight_Level_Prefix;
      Feet_Amsl_Suffix    : String renames
        Aeronautical_Data.Feet_Amsl_Suffix;

      Is_Surface      : constant Boolean :=
        Text = Aeronautical_Data.Surface_Text;
      Is_Unlimited    : constant Boolean :=
        Text = Aeronautical_Data.Unlimited_Text;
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
              (Reference   => Aeronautical_Data.Surface,
               Altitude_Ft => Aeronautical_Data.Altitude_Ft_Type'First))
         elsif Is_Unlimited then
           (Parsed_Successfully => True,
            Limit               =>
              (Reference   => Aeronautical_Data.Unlimited,
               Altitude_Ft => Aeronautical_Data.Altitude_Ft_Type'Last))
         elsif Is_Flight_Level then
           Parse_Number_Limit
             (Number_Text =>
                Text (Text'First + Flight_Level_Prefix'Length .. Text'Last),
              Reference   => Aeronautical_Data.Flight_Level)
         elsif Is_Feet_Amsl then
           Parse_Number_Limit
             (Number_Text =>
                Text (Text'First .. Text'Last - Feet_Amsl_Suffix'Length),
              Reference   => Aeronautical_Data.Feet_Amsl)
         elsif not Is_Known_Form then
           (Parsed_Successfully => False, Error => Unknown_Form)
         else
           (Parsed_Successfully => False, Error => Unexpected_Error));
   end Parse_Vertical_Limit;

end Aip_Reader.Vertical_Limit_Parser;
