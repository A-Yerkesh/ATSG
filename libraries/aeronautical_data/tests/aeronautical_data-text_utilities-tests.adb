with AUnit.Assertions; use AUnit.Assertions;

package body Aeronautical_Data.Text_Utilities.Tests is

   --  Writes whole numbers without leading zeros or spaces.
   procedure Test_Whole_Number_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Whole_Number_Text
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Whole_Number_Text (95) = "95", "number as text");
      Assert (Whole_Number_Text (0) = "0", "zero as text");
      Assert
        (Whole_Number_Text (999_999_999) = "999999999",
         "large number as text");
   end Test_Whole_Number_Text;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine
        (Test, Test_Whole_Number_Text'Access, "whole number text");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Text utilities");
   end Name;

end Aeronautical_Data.Text_Utilities.Tests;
