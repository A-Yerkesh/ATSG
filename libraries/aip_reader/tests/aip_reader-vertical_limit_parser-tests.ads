--  Tests of reading vertical limits of airspace volumes from text written as
--  in AIP.

with AUnit;
with AUnit.Test_Cases;

package Aip_Reader.Vertical_Limit_Parser.Tests is

   type Test_Case_Type is new AUnit.Test_Cases.Test_Case with null record;

   --  Registers every test of this test case.
   overriding procedure Register_Tests (Test : in out Test_Case_Type);

   --  Name of this test case in test reports.
   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String;

end Aip_Reader.Vertical_Limit_Parser.Tests;
