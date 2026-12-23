--  Tests of the small tools for checking and reading text, shared by the
--  packages that read the pseudo-AIP airspace description.

with AUnit;
with AUnit.Test_Cases;

package Aip_To_Json.Text_Utilities.Tests is

   type Test_Case_Type is new AUnit.Test_Cases.Test_Case with null record;

   --  Registers every test of this test case.
   overriding procedure Register_Tests (Test : in out Test_Case_Type);

   --  Name of this test case in test reports.
   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String;

end Aip_To_Json.Text_Utilities.Tests;
