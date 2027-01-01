--  All tests of the module that writes the predefined routes between
--  aerodromes as JSON.

with AUnit.Test_Suites;

package Routes_To_Json.Test_Suite is

   --  The tests of every package of the module, as one suite.
   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Routes_To_Json.Test_Suite;
