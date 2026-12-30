with Json_Writer.Tests;
with Json_Writer.Utilities.Tests;

package body Json_Writer.Test_Suite is

   Utilities_Tests   : aliased
     Json_Writer.Utilities.Tests.Test_Case_Type;
   Json_Writer_Tests : aliased
     Json_Writer.Tests.Test_Case_Type;
   All_Tests_Suite   : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Utilities_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Json_Writer_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Json_Writer.Test_Suite;
