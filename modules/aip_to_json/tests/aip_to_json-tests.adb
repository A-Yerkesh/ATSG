with Aip_To_Json.Aeronautical_Data.Tests;
with Aip_To_Json.Coordinates.Tests;
with Aip_To_Json.Error_Messages.Tests;
with Aip_To_Json.Json_Utilities.Tests;
with Aip_To_Json.Json_Writer.Tests;
with Aip_To_Json.Lateral_Limits.Tests;
with Aip_To_Json.Reader.Tests;
with Aip_To_Json.Text_Utilities.Tests;
with Aip_To_Json.Vertical_Limits.Tests;

package body Aip_To_Json.Tests is

   Text_Utilities_Tests    : aliased
     Aip_To_Json.Text_Utilities.Tests.Test_Case_Type;
   Coordinates_Tests       : aliased
     Aip_To_Json.Coordinates.Tests.Test_Case_Type;
   Vertical_Limits_Tests   : aliased
     Aip_To_Json.Vertical_Limits.Tests.Test_Case_Type;
   Lateral_Limits_Tests    : aliased
     Aip_To_Json.Lateral_Limits.Tests.Test_Case_Type;
   Aeronautical_Data_Tests : aliased
     Aip_To_Json.Aeronautical_Data.Tests.Test_Case_Type;
   Reader_Tests            : aliased
     Aip_To_Json.Reader.Tests.Test_Case_Type;
   Json_Utilities_Tests    : aliased
     Aip_To_Json.Json_Utilities.Tests.Test_Case_Type;
   Json_Writer_Tests       : aliased
     Aip_To_Json.Json_Writer.Tests.Test_Case_Type;
   Error_Messages_Tests    : aliased
     Aip_To_Json.Error_Messages.Tests.Test_Case_Type;
   All_Tests_Suite         : aliased AUnit.Test_Suites.Test_Suite;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
   begin
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Text_Utilities_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Coordinates_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Vertical_Limits_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Lateral_Limits_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Aeronautical_Data_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Reader_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Json_Utilities_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Json_Writer_Tests'Access);
      AUnit.Test_Suites.Add_Test
        (All_Tests_Suite'Access, Error_Messages_Tests'Access);
      return All_Tests_Suite'Access;
   end Suite;

end Aip_To_Json.Tests;
