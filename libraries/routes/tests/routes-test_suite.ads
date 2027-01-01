--  All tests of the library of predefined routes between aerodromes.

with AUnit.Test_Suites;

package Routes.Test_Suite is

   --  The tests of every package of the library, as one suite.
   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Routes.Test_Suite;
