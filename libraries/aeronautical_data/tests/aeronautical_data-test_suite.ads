--  All tests of the library of types for aeronautical data.

with AUnit.Test_Suites;

package Aeronautical_Data.Test_Suite is

   --  The tests of every package of the library, as one suite.
   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Aeronautical_Data.Test_Suite;
