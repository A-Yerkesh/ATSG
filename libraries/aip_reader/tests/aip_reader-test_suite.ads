--  All tests of the library that reads aeronautical data from a pseudo-AIP
--  airspace description.

with AUnit.Test_Suites;

package Aip_Reader.Test_Suite is

   --  The tests of every package of the library, as one suite.
   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Aip_Reader.Test_Suite;
