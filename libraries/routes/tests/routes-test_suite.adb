with Routes.Tests;

package body Routes.Test_Suite is

   Routes_Tests    : aliased Routes.Tests.Test_Case_Type;
   All_Tests_Suite : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test (All_Tests_Suite'Access, Routes_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Routes.Test_Suite;
