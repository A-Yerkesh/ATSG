--  All tests of the library that writes aeronautical data as JSON.

with AUnit.Test_Suites;

package Json_Writer.Test_Suite is

   --  The tests of every package of the library, as one suite.
   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Json_Writer.Test_Suite;
