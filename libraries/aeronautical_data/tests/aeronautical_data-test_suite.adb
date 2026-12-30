with Aeronautical_Data.Tests;
with Aeronautical_Data.Text_Utilities.Tests;

package body Aeronautical_Data.Test_Suite is

   Aeronautical_Data_Tests : aliased
     Aeronautical_Data.Tests.Test_Case_Type;
   Text_Utilities_Tests    : aliased
     Aeronautical_Data.Text_Utilities.Tests.Test_Case_Type;
   All_Tests_Suite         : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Aeronautical_Data_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Text_Utilities_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Aeronautical_Data.Test_Suite;
