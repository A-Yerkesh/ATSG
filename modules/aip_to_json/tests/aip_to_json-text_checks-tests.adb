with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Text_Checks.Tests is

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

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Is_All_Digits'Access, "is all digits");
      Register_Routine (Test, Test_Starts_With'Access, "starts with");
      Register_Routine (Test, Test_Ends_With'Access, "ends with");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Text checks");
   end Name;

end Aip_To_Json.Text_Checks.Tests;
