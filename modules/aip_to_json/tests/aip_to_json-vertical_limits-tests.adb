with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Vertical_Limits.Tests is

   --  Fails the test unless the text is read as the expected limit.
   procedure Assert_Limit
     (Text                 : String;
      Expected_Reference   : Limit_Reference_Type;
      Expected_Altitude_Ft : Altitude_Ft_Type);

   procedure Assert_Limit
     (Text                 : String;
      Expected_Reference   : Limit_Reference_Type;
      Expected_Altitude_Ft : Altitude_Ft_Type)
   is
      Boundary : constant Vertical_Limit_Result_Type :=
        Parse_Vertical_Limit (Text);
   begin
      if Boundary.Parsed_Successfully then
         Assert
           (Boundary.Limit.Reference = Expected_Reference,
            "wrong reference for " & Text & ": got "
            & Limit_Reference_Type'Image (Boundary.Limit.Reference));
         Assert
           (Boundary.Limit.Altitude_Ft = Expected_Altitude_Ft,
            "wrong altitude for " & Text & ": got "
            & Altitude_Ft_Type'Image (Boundary.Limit.Altitude_Ft));
      else
         Assert
           (False,
            "could not read " & Text & ": "
            & Vertical_Limit_Error_Type'Image (Boundary.Error));
      end if;
   end Assert_Limit;

   --  Fails the test unless reading the text fails for the expected reason.
   procedure Assert_Error
     (Text           : String;
      Expected_Error : Vertical_Limit_Error_Type);

   procedure Assert_Error
     (Text           : String;
      Expected_Error : Vertical_Limit_Error_Type)
   is
      Boundary : constant Vertical_Limit_Result_Type :=
        Parse_Vertical_Limit (Text);
   begin
      if Boundary.Parsed_Successfully then
         Assert (False, "read invalid text " & Text);
      else
         Assert
           (Boundary.Error = Expected_Error,
            "wrong error for " & Text & ": got "
            & Vertical_Limit_Error_Type'Image (Boundary.Error)
            & ", expected "
            & Vertical_Limit_Error_Type'Image (Expected_Error));
      end if;
   end Assert_Error;

   --  Reads the surface and the unlimited upper limit.
   procedure Test_Words (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Words (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert_Limit ("SFC", Surface, 0);
      Assert_Limit ("UNL", Unlimited, 66_000);
   end Test_Words;

   --  Reads flight levels, which are hundreds of feet.
   procedure Test_Flight_Level
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Flight_Level
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Limit ("FL 95", Flight_Level, 9_500);
      Assert_Limit ("FL 245", Flight_Level, 24_500);
   end Test_Flight_Level;

   --  Reads altitudes in feet above mean sea level.
   procedure Test_Feet_Amsl (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Feet_Amsl (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Limit ("2500 FT AMSL", Feet_Amsl, 2_500);
      Assert_Limit ("0 FT AMSL", Feet_Amsl, 0);
   end Test_Feet_Amsl;

   --  Reads numbers with leading zeros, however many there are.
   procedure Test_Leading_Zeros
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Leading_Zeros
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Limit ("FL 095", Flight_Level, 9_500);
      Assert_Limit ("FL 0000095", Flight_Level, 9_500);
      Assert_Limit ("FL 000", Flight_Level, 0);
      Assert_Limit ("02500 FT AMSL", Feet_Amsl, 2_500);
   end Test_Leading_Zeros;

   --  Reads the highest altitude written as a number.
   procedure Test_Highest (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Highest (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert_Limit ("FL 660", Flight_Level, 66_000);
      Assert_Limit ("66000 FT AMSL", Feet_Amsl, 66_000);
   end Test_Highest;

   --  Rejects texts that are none of the four forms, including lower case
   --  and extra spaces.
   procedure Test_Unknown_Form
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Unknown_Form
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("", Unknown_Form);
      Assert_Error ("sfc", Unknown_Form);
      Assert_Error ("SFC ", Unknown_Form);
      Assert_Error ("UNLIMITED", Unknown_Form);
      Assert_Error ("FL95", Unknown_Form);
      Assert_Error ("2500 FT", Unknown_Form);
   end Test_Unknown_Form;

   --  Rejects number parts that are empty or not made of digits.
   procedure Test_Not_A_Number
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Not_A_Number
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("FL ", Not_A_Number);
      Assert_Error ("FL 9A", Not_A_Number);
      Assert_Error ("FL -5", Not_A_Number);
      Assert_Error (" FT AMSL", Not_A_Number);
      Assert_Error ("25 00 FT AMSL", Not_A_Number);
      Assert_Error ("FL 95 FT AMSL", Not_A_Number);
   end Test_Not_A_Number;

   --  Rejects altitudes above the highest one, also numbers with too many
   --  digits to be read.
   procedure Test_Altitude_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Altitude_Out_Of_Range
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("FL 661", Altitude_Out_Of_Range);
      Assert_Error ("66001 FT AMSL", Altitude_Out_Of_Range);
      Assert_Error ("FL 100000", Altitude_Out_Of_Range);
      Assert_Error ("FL 999999999", Altitude_Out_Of_Range);
      Assert_Error ("999999999999 FT AMSL", Altitude_Out_Of_Range);
   end Test_Altitude_Out_Of_Range;

   --  A limit is below another only if its altitude is strictly lower.
   procedure Test_Is_Below (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Is_Below (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Surface_Limit   : constant Vertical_Limit_Type := (Surface, 0);
      Feet_Limit      : constant Vertical_Limit_Type := (Feet_Amsl, 9_500);
      Level_Limit     : constant Vertical_Limit_Type := (Flight_Level, 9_500);
      Unlimited_Limit : constant Vertical_Limit_Type := (Unlimited, 66_000);
   begin
      Assert (Is_Below (Surface_Limit, Unlimited_Limit), "SFC below UNL");
      Assert (Is_Below (Surface_Limit, Level_Limit), "SFC below FL 95");
      Assert
        (not Is_Below (Unlimited_Limit, Surface_Limit), "UNL not below SFC");
      Assert
        (not Is_Below (Feet_Limit, Level_Limit),
         "9500 FT AMSL not below FL 95, they are equal");
   end Test_Is_Below;

   --  Limit made of any reference and altitude, which may break the rule
   --  that ties them together.
   function Make_Limit
     (Reference   : Limit_Reference_Type;
      Altitude_Ft : Altitude_Ft_Type) return Vertical_Limit_Type
   is ((Reference => Reference, Altitude_Ft => Altitude_Ft));

   --  Makes a surface limit at 3000 ft, which the rule forbids.
   procedure Make_Surface_At_3000_Ft;

   procedure Make_Surface_At_3000_Ft is
      Limit : constant Vertical_Limit_Type := Make_Limit (Surface, 3_000);
   begin
      Assert (False, "made " & Limit_Reference_Type'Image (Limit.Reference));
   end Make_Surface_At_3000_Ft;

   --  The rule that ties reference and altitude together is checked.
   procedure Test_Predicate (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Predicate (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Exception
        (Make_Surface_At_3000_Ft'Access,
         "surface at 3000 ft was not rejected");
   end Test_Predicate;

   --  Fails the test unless the text is read and written back as the
   --  expected text, which is read as the same limit again.
   procedure Assert_Text
     (Text          : String;
      Expected_Text : String);

   procedure Assert_Text
     (Text          : String;
      Expected_Text : String)
   is
      Boundary : constant Vertical_Limit_Result_Type :=
        Parse_Vertical_Limit (Text);
   begin
      if Boundary.Parsed_Successfully then
         declare
            Written   : constant String := Limit_Text (Boundary.Limit);
            Read_Back : constant Vertical_Limit_Result_Type :=
              Parse_Vertical_Limit (Written);
         begin
            Assert
              (Written = Expected_Text,
               "wrong text for " & Text & ": got " & Written);
            Assert
              (Read_Back.Parsed_Successfully
               and then Read_Back.Limit = Boundary.Limit,
               "text " & Written & " is not read as the same limit");
         end;
      else
         Assert (False, "could not read " & Text);
      end if;
   end Assert_Text;

   --  Writes every form of limit as AIP text, in one form for each, so that
   --  it is read back as the same limit.
   procedure Test_Limit_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Limit_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Text ("SFC", "SFC");
      Assert_Text ("UNL", "UNL");
      Assert_Text ("FL 245", "FL 245");
      Assert_Text ("FL 095", "FL 95");
      Assert_Text ("FL 000", "FL 0");
      Assert_Text ("2500 FT AMSL", "2500 FT AMSL");
      Assert_Text ("02500 FT AMSL", "2500 FT AMSL");
      Assert_Text ("66000 FT AMSL", "66000 FT AMSL");
   end Test_Limit_Text;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Words'Access, "SFC and UNL");
      Register_Routine (Test, Test_Flight_Level'Access, "flight level");
      Register_Routine (Test, Test_Feet_Amsl'Access, "feet AMSL");
      Register_Routine (Test, Test_Leading_Zeros'Access, "leading zeros");
      Register_Routine (Test, Test_Highest'Access, "highest altitude");
      Register_Routine (Test, Test_Unknown_Form'Access, "unknown form");
      Register_Routine (Test, Test_Not_A_Number'Access, "not a number");
      Register_Routine
        (Test, Test_Altitude_Out_Of_Range'Access, "altitude out of range");
      Register_Routine (Test, Test_Is_Below'Access, "is below");
      Register_Routine (Test, Test_Predicate'Access, "predicate");
      Register_Routine (Test, Test_Limit_Text'Access, "limit text");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Vertical limits");
   end Name;

end Aip_To_Json.Vertical_Limits.Tests;
