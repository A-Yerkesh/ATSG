with Aip_Reader.Coordinate_Parser.Tests;
with Aip_Reader.Lateral_Limit_Parser.Tests;
with Aip_Reader.Tests;
with Aip_Reader.Text_Utilities.Tests;
with Aip_Reader.Vertical_Limit_Parser.Tests;

package body Aip_Reader.Test_Suite is

   Text_Utilities_Tests        : aliased
     Aip_Reader.Text_Utilities.Tests.Test_Case_Type;
   Coordinate_Parser_Tests     : aliased
     Aip_Reader.Coordinate_Parser.Tests.Test_Case_Type;
   Vertical_Limit_Parser_Tests : aliased
     Aip_Reader.Vertical_Limit_Parser.Tests.Test_Case_Type;
   Lateral_Limit_Parser_Tests  : aliased
     Aip_Reader.Lateral_Limit_Parser.Tests.Test_Case_Type;
   Reader_Tests                : aliased
     Aip_Reader.Tests.Test_Case_Type;
   All_Tests_Suite             : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Text_Utilities_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Coordinate_Parser_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Vertical_Limit_Parser_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Lateral_Limit_Parser_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Reader_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Aip_Reader.Test_Suite;
