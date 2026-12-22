with Aip_To_Json.Coordinates.Tests;

package body Aip_To_Json.Tests is

   Coordinates_Tests : aliased Aip_To_Json.Coordinates.Tests.Test_Case_Type;
   All_Tests_Suite   : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Coordinates_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Aip_To_Json.Tests;
