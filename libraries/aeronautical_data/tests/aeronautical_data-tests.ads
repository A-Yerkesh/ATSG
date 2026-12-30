--  Tests of the rules on aerodromes, airspace volumes and significant
--  points, and of comparing and writing their positions and limits.

with AUnit;
with AUnit.Test_Cases;

package Aeronautical_Data.Tests is

   type Test_Case_Type is new AUnit.Test_Cases.Test_Case with null record;

   --  Registers every test of this test case.
   overriding procedure Register_Tests (Test : in out Test_Case_Type);

   --  Name of this test case in test reports.
   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String;

end Aeronautical_Data.Tests;
