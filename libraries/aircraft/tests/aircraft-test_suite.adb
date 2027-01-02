with Aircraft.Tests;

package body Aircraft.Test_Suite is

   Aircraft_Tests  : aliased Aircraft.Tests.Test_Case_Type;
   All_Tests_Suite : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Aircraft_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Aircraft.Test_Suite;
