with Routes_To_Json.Error_Messages.Tests;

package body Routes_To_Json.Test_Suite is

   Error_Messages_Tests : aliased
     Routes_To_Json.Error_Messages.Tests.Test_Case_Type;
   All_Tests_Suite      : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Error_Messages_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Routes_To_Json.Test_Suite;
