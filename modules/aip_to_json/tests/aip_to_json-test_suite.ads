--  All tests of the module that converts the pseudo-AIP airspace
--  description to JSON.

with AUnit.Test_Suites;

package Aip_To_Json.Test_Suite is

   --  The tests of every package of the module, as one suite.
   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Aip_To_Json.Test_Suite;
