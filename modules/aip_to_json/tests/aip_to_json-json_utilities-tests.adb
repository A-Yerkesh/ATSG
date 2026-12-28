with Ada.Characters.Latin_1;
with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Json_Utilities.Tests is

   use type Interfaces.IEEE_Float_64;

   --  Fails the test unless the text is written as the expected JSON.
   procedure Assert_Json
     (Description : String;
      Actual      : String;
      Expected    : String);

   procedure Assert_Json
     (Description : String;
      Actual      : String;
      Expected    : String)
   is
   begin
      Assert
        (Actual = Expected,
         Description & ": got " & Actual & ", expected " & Expected);
   end Assert_Json;

   --  Writes plain texts unchanged between quotes.
   procedure Test_Plain_Strings
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Plain_Strings
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Json ("name", Json_String ("CTR-W"), """CTR-W""");
      Assert_Json ("text with space", Json_String ("FL 245"), """FL 245""");
      Assert_Json ("empty text", Json_String (""), """""");
   end Test_Plain_Strings;

   --  Writes characters that JSON does not allow as escapes.
   procedure Test_Escapes (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Escapes (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      use Ada.Characters.Latin_1;
   begin
      Assert_Json ("quote", Json_String ("A""B"), """A\""B""");
      Assert_Json ("backslash", Json_String ("A\B"), """A\\B""");
      Assert_Json ("line feed", Json_String ("A" & LF & "B"), """A\nB""");
      Assert_Json
        ("carriage return", Json_String ("A" & CR & "B"), """A\rB""");
      Assert_Json ("tab", Json_String ("A" & HT & "B"), """A\tB""");
      Assert_Json
        ("control character", Json_String ([SOH]), """\u0001""");
      Assert_Json ("delete", Json_String ([DEL]), """\u007F""");
      Assert_Json
        ("e with acute accent", Json_String ([LC_E_Acute]), """\u00E9""");
   end Test_Escapes;

   --  Writes numbers with the given number of decimals, rounded.
   procedure Test_Decimals (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Decimals (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Json
        ("latitude 60 deg 12 min 08 sec",
         Json_Decimal (60.0 + 12.0 / 60.0 + 8.0 / 3600.0, 6),
         "60.202222");
      Assert_Json ("whole degrees", Json_Decimal (17.0, 6), "17.000000");
      Assert_Json ("negative", Json_Decimal (-74.5, 6), "-74.500000");
      Assert_Json ("flight level", Json_Decimal (245.0, 2), "245.00");
      Assert_Json ("zero", Json_Decimal (0.0, 2), "0.00");
      Assert_Json ("rounded up", Json_Decimal (2.346, 2), "2.35");
      Assert_Json ("rounded down", Json_Decimal (2.344, 2), "2.34");
   end Test_Decimals;

   --  Writes whole numbers without a sign or spaces.
   procedure Test_Whole_Numbers
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Whole_Numbers
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Json ("radius", Json_Whole_Number (10), "10");
      Assert_Json ("zero", Json_Whole_Number (0), "0");
      Assert_Json ("largest radius", Json_Whole_Number (500), "500");
   end Test_Whole_Numbers;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Plain_Strings'Access, "plain strings");
      Register_Routine (Test, Test_Escapes'Access, "escapes");
      Register_Routine (Test, Test_Decimals'Access, "decimals");
      Register_Routine (Test, Test_Whole_Numbers'Access, "whole numbers");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("JSON utilities");
   end Name;

end Aip_To_Json.Json_Utilities.Tests;
