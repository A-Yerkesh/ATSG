--  Runs all tests of the library that reads aeronautical data from a
--  pseudo-AIP airspace description, and exits with success only if all of
--  them pass.

with Ada.Command_Line;
with AUnit;
with AUnit.Reporter.Text;
with AUnit.Run;

procedure Aip_Reader.Test_Suite.Run is

   use type AUnit.Status;

   function Run_All_Tests is new AUnit.Run.Test_Runner_With_Status (Suite);

   Reporter         : AUnit.Reporter.Text.Text_Reporter;
   All_Tests_Passed : constant Boolean :=
     Run_All_Tests (Reporter) = AUnit.Success;
begin
   Ada.Command_Line.Set_Exit_Status
     (if All_Tests_Passed then Ada.Command_Line.Success
      else Ada.Command_Line.Failure);
end Aip_Reader.Test_Suite.Run;
