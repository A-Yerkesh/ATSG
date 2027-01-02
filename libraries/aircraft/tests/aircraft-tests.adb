with Ada.Assertions;
with AUnit.Assertions; use AUnit.Assertions;

package body Aircraft.Tests is

   --  True if a callsign with this text can be created, and False if the
   --  type rejects it.
   function Is_Accepted (Text : String) return Boolean;

   function Is_Accepted (Text : String) return Boolean is
   begin
      declare
         Callsign : constant Callsign_Type :=
           Callsigns.To_Bounded_String (Text);
      begin
         return Callsigns.To_String (Callsign) = Text;
      end;
   exception
      when Ada.Assertions.Assertion_Error =>
         return False;
   end Is_Accepted;

   --  Accepts letters and digits, from one character to the longest text.
   procedure Test_Valid_Callsigns
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Valid_Callsigns
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_Valid_Callsign ("SIM101"), "SIM101 rejected");
      Assert (Is_Valid_Callsign ("A"), "one letter rejected");
      Assert (Is_Valid_Callsign ("7"), "one digit rejected");
      Assert (Is_Valid_Callsign ("AZ09AZ09"), "8 characters rejected");
   end Test_Valid_Callsigns;

   --  Rejects the empty text and every other kind of character, wherever it
   --  is in the text.
   procedure Test_Invalid_Callsigns
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Invalid_Callsigns
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (not Is_Valid_Callsign (""), "empty text accepted");
      Assert (not Is_Valid_Callsign ("sIM101"), "lower case accepted");
      Assert (not Is_Valid_Callsign ("SIM 101"), "space accepted");
      Assert (not Is_Valid_Callsign ("SIM101 "), "space at end accepted");
      Assert (not Is_Valid_Callsign ("SIM-101"), "hyphen accepted");
   end Test_Invalid_Callsigns;

   --  The type itself rejects an invalid callsign when it is assigned.
   procedure Test_Callsign_Type
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Callsign_Type
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Is_Accepted ("SIM101"), "SIM101 cannot be assigned");
      Assert (not Is_Accepted ("sim 101"), "invalid callsign assigned");
      Assert (not Is_Accepted (""), "empty callsign assigned");
   end Test_Callsign_Type;

   --  An address has 24 bits.
   procedure Test_Address_Limits
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Address_Limits
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Aircraft_Address_Type'First = 0, "wrong first address");
      Assert
        (Aircraft_Address_Type'Last = 16#FFFFFF#, "wrong last address");
   end Test_Address_Limits;

   --  Time runs from midnight to one step before the next midnight, in
   --  steps of 1/128 s = 0.0078125 s.
   procedure Test_Time_Of_Day
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Time_Of_Day
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Time_Of_Day_S_Type'First = 0.0, "wrong first time");
      Assert
        (Time_Of_Day_S_Type'Last = 86_399.992_187_5, "wrong last time");
      Assert
        (Time_Of_Day_S_Type'Succ (36_000.0) = 36_000.007_812_5,
         "wrong step of time");
   end Test_Time_Of_Day;

   --  Flight level has the limits of ASTERIX and steps of 1/4.
   procedure Test_Flight_Level
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Flight_Level
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Flight_Level_Type'First = -15.0, "wrong lowest flight level");
      Assert (Flight_Level_Type'Last = 1_500.0, "wrong highest flight level");
      Assert
        (Flight_Level_Type'Succ (350.0) = 350.25,
         "wrong step of flight level");
   end Test_Flight_Level;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Valid_Callsigns'Access, "valid callsigns");
      Register_Routine
        (Test, Test_Invalid_Callsigns'Access, "invalid callsigns");
      Register_Routine (Test, Test_Callsign_Type'Access, "callsign type");
      Register_Routine (Test, Test_Address_Limits'Access, "address limits");
      Register_Routine (Test, Test_Time_Of_Day'Access, "time of day");
      Register_Routine (Test, Test_Flight_Level'Access, "flight level");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Aircraft");
   end Name;

end Aircraft.Tests;
