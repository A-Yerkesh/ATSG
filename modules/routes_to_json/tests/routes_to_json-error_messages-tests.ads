--  Tests of the messages for people about problems in writing the
--  predefined routes as JSON.

with AUnit;
with AUnit.Test_Cases;

package Routes_To_Json.Error_Messages.Tests is

   type Test_Case_Type is new AUnit.Test_Cases.Test_Case with null record;

   --  Registers every test of this test case.
   overriding procedure Register_Tests (Test : in out Test_Case_Type);

   --  Name of this test case in test reports.
   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String;

end Routes_To_Json.Error_Messages.Tests;
