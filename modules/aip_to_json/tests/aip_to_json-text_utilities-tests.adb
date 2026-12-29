with Ada.Characters.Latin_1;
with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Text_Utilities.Tests is

   --  Accepts texts made only of digits, including the empty text, and
   --  rejects any other character.
   procedure Test_Is_All_Digits
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Is_All_Digits
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_All_Digits ("601208"), "digits only");
      Assert (not Is_All_Digits ("6A1208"), "letter among digits");
      Assert (not Is_All_Digits ("60 208"), "space among digits");
      Assert (Is_All_Digits (""), "empty text");
   end Test_Is_All_Digits;

   --  Recognises a prefix, also in a text that does not start at index 1,
   --  and rejects texts shorter than the prefix.
   procedure Test_Starts_With
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Starts_With
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Keyword : constant String := "UPPER     ";
      Line    : constant String := Keyword & "FL 95";
   begin
      Assert (Starts_With ("FL 95", "FL "), "matching prefix");
      Assert (not Starts_With ("UNL", "FL "), "other text");
      Assert (not Starts_With ("FL", "FL "), "text shorter than prefix");
      Assert (Starts_With ("FL ", "FL "), "text equal to prefix");
      Assert (Starts_With ("FL 95", ""), "empty prefix");
      Assert
        (Starts_With (Line (Keyword'Length + 1 .. Line'Last), "FL "),
         "part of a longer text");
   end Test_Starts_With;

   --  Recognises a suffix, also in a text that does not end at the end of
   --  a longer text, and rejects texts shorter than the suffix.
   procedure Test_Ends_With
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Ends_With
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Value : constant String := "2500 FT AMSL";
      Line  : constant String := Value & "  # lower limit";
   begin
      Assert (Ends_With ("2500 FT AMSL", " FT AMSL"), "matching suffix");
      Assert (not Ends_With ("FL 95", " FT AMSL"), "other text");
      Assert
        (not Ends_With ("FT AMSL", " FT AMSL"), "text shorter than suffix");
      Assert (Ends_With (" FT AMSL", " FT AMSL"), "text equal to suffix");
      Assert (Ends_With ("2500 FT AMSL", ""), "empty suffix");
      Assert
        (Ends_With
           (Line (Line'First .. Line'First + Value'Length - 1), " FT AMSL"),
         "part of a longer text");
   end Test_Ends_With;

   --  Accepts names made of upper-case letters, digits and hyphens, and
   --  rejects empty names, lower case, spaces and other characters.
   procedure Test_Is_Valid_Identifier
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Is_Valid_Identifier
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_Valid_Identifier ("CTA-W-UPPER"), "volume name");
      Assert (Is_Valid_Identifier ("APTW"), "aerodrome name");
      Assert (Is_Valid_Identifier ("ANSP-WEST"), "ANSP name");
      Assert (Is_Valid_Identifier ("TMA2"), "name with a digit");
      Assert (not Is_Valid_Identifier (""), "empty name");
      Assert (not Is_Valid_Identifier ("Cta-W"), "lower case");
      Assert (not Is_Valid_Identifier ("CTA W"), "space");
      Assert (not Is_Valid_Identifier ("CTA_W"), "underscore");
      Assert
        (not Is_Valid_Identifier
               (Ada.Characters.Latin_1.UC_O_Diaeresis & "LAND"),
         "letter outside A to Z");
   end Test_Is_Valid_Identifier;

   --  Finds tab characters anywhere in a text.
   procedure Test_Has_Tab (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Has_Tab (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Tab : constant Character := Ada.Characters.Latin_1.HT;
   begin
      Assert (not Has_Tab ("  UPPER     FL 245"), "spaces only");
      Assert (Has_Tab (Tab & "UPPER FL 245"), "tab at the start");
      Assert (Has_Tab ("UPPER" & Tab & "FL 245"), "tab in the middle");
      Assert (not Has_Tab (""), "empty text");
   end Test_Has_Tab;

   --  Removes the comment and the spaces around the rest of a line.
   procedure Test_Content_Of
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Content_Of
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert
        (Content_Of ("  UPPER     FL 245   # top") = "UPPER     FL 245",
         "statement with comment");
      Assert (Content_Of ("  LOWER     SFC") = "LOWER     SFC", "no comment");
      Assert (Content_Of ("END") = "END", "nothing to remove");
      Assert
        (Content_Of ("# Aerodrome of western region.") = "",
         "comment only");
      Assert (Content_Of ("   ") = "", "spaces only");
      Assert (Content_Of ("") = "", "empty line");
   end Test_Content_Of;

   --  Splits a statement into its keyword and its value.
   procedure Test_Keyword_And_Value
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Keyword_And_Value
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Circle : constant String :=
        "LATERAL   CIRCLE RADIUS 10 NM CENTRED ON 600000N 0170000E";
   begin
      Assert (Keyword_Of ("UPPER     FL 245") = "UPPER", "keyword");
      Assert (Value_Of ("UPPER     FL 245") = "FL 245", "value");
      Assert (Keyword_Of ("AIRSPACE CTR-W") = "AIRSPACE", "one space");
      Assert (Value_Of ("AIRSPACE CTR-W") = "CTR-W", "value after one space");
      Assert (Keyword_Of ("END") = "END", "keyword without value");
      Assert (Value_Of ("END") = "", "no value");
      Assert (Keyword_Of (Circle) = "LATERAL", "keyword of long statement");
      Assert
        (Value_Of (Circle)
         = "CIRCLE RADIUS 10 NM CENTRED ON 600000N 0170000E",
         "value with spaces inside");
   end Test_Keyword_And_Value;

   --  Fails the test unless the text is read as the expected number.
   procedure Assert_Number (Text : String; Expected_Value : Natural);

   procedure Assert_Number (Text : String; Expected_Value : Natural) is
      Number : constant Whole_Number_Result_Type := Parse_Whole_Number (Text);
   begin
      if Number.Parsed_Successfully then
         Assert
           (Number.Value = Expected_Value,
            "wrong value for " & Text & ": got"
            & Natural'Image (Number.Value));
      else
         Assert
           (False,
            "could not read " & Text & ": "
            & Whole_Number_Error_Type'Image (Number.Error));
      end if;
   end Assert_Number;

   --  Fails the test unless reading the text fails for the expected reason.
   procedure Assert_Number_Error
     (Text           : String;
      Expected_Error : Whole_Number_Error_Type);

   procedure Assert_Number_Error
     (Text           : String;
      Expected_Error : Whole_Number_Error_Type)
   is
      Number : constant Whole_Number_Result_Type := Parse_Whole_Number (Text);
   begin
      if Number.Parsed_Successfully then
         Assert (False, "read invalid text " & Text);
      else
         Assert
           (Number.Error = Expected_Error,
            "wrong error for " & Text & ": got "
            & Whole_Number_Error_Type'Image (Number.Error)
            & ", expected " & Whole_Number_Error_Type'Image (Expected_Error));
      end if;
   end Assert_Number_Error;

   --  Reads whole numbers, with any number of leading zeros, up to the
   --  largest number of digits that always fits.
   procedure Test_Whole_Number
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Whole_Number
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Number ("95", 95);
      Assert_Number ("095", 95);
      Assert_Number ("0000000000000095", 95);
      Assert_Number ("0", 0);
      Assert_Number ("000", 0);
      Assert_Number ("999999999", 999_999_999);
      Assert (Whole_Number_Text (95) = "95", "number as text");
      Assert (Whole_Number_Text (0) = "0", "zero as text");
      Assert
        (Whole_Number_Text (999_999_999) = "999999999",
         "largest number as text");
   end Test_Whole_Number;

   --  Rejects texts that are empty or not made of digits, and numbers with
   --  too many digits to always fit.
   procedure Test_Whole_Number_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Whole_Number_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Number_Error ("", Not_A_Number);
      Assert_Number_Error ("9A", Not_A_Number);
      Assert_Number_Error ("-5", Not_A_Number);
      Assert_Number_Error ("1_000", Not_A_Number);
      Assert_Number_Error (" 95", Not_A_Number);
      Assert_Number_Error ("1000000000", Too_Many_Digits);
      Assert_Number_Error ("99999999999999999999", Too_Many_Digits);
   end Test_Whole_Number_Errors;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Is_All_Digits'Access, "is all digits");
      Register_Routine (Test, Test_Starts_With'Access, "starts with");
      Register_Routine (Test, Test_Ends_With'Access, "ends with");
      Register_Routine
        (Test, Test_Is_Valid_Identifier'Access, "is valid identifier");
      Register_Routine (Test, Test_Has_Tab'Access, "has tab");
      Register_Routine (Test, Test_Content_Of'Access, "content of a line");
      Register_Routine
        (Test, Test_Keyword_And_Value'Access, "keyword and value");
      Register_Routine (Test, Test_Whole_Number'Access, "whole number");
      Register_Routine
        (Test, Test_Whole_Number_Errors'Access, "whole number errors");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Text utilities");
   end Name;

end Aip_To_Json.Text_Utilities.Tests;
