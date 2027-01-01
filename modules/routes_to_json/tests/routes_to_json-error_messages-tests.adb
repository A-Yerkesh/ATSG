with Aeronautical_Data;
with AUnit.Assertions; use AUnit.Assertions;

package body Routes_To_Json.Error_Messages.Tests is

   --  Fails the test unless the message is the expected one.
   procedure Assert_Message (Actual : String; Expected : String);

   procedure Assert_Message (Actual : String; Expected : String) is
   begin
      Assert
        (Actual = Expected,
         "got """ & Actual & """, expected """ & Expected & """");
   end Assert_Message;

   --  Names the file of a reading error, and its line if there is one.
   procedure Test_Reader_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Reader_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Reader_Message
           ("data/airspace.txt",
            (Kind => Aip_Reader.Invalid_Position, Line_Number => 12)),
         "data/airspace.txt:12: invalid airspace description");
      Assert_Message
        (Reader_Message
           ("data/airspace.txt", (Kind => Aip_Reader.Cannot_Open_File)),
         "data/airspace.txt: cannot read the file");
   end Test_Reader_Error;

   --  Names the missing aerodrome or point that a route needs.
   procedure Test_Routes_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Routes_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Routes_Message
           ("data/airspace.txt",
            (Kind         => Routes.Unknown_Aerodrome,
             Unknown_Name =>
               Aeronautical_Data.Names.To_Bounded_String ("APTE"))),
         "data/airspace.txt: a route needs aerodrome APTE, which is missing");
      Assert_Message
        (Routes_Message
           ("data/airspace.txt",
            (Kind         => Routes.Unknown_Point,
             Unknown_Name =>
               Aeronautical_Data.Names.To_Bounded_String ("ARNIK"))),
         "data/airspace.txt: a route needs point ARNIK, which is missing");
   end Test_Routes_Error;

   --  Names the file that could not be written.
   procedure Test_Writer_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Writer_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Writer_Message ("data/routes.json"),
         "data/routes.json: cannot write the file");
   end Test_Writer_Error;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Reader_Error'Access, "reader error");
      Register_Routine (Test, Test_Routes_Error'Access, "routes error");
      Register_Routine (Test, Test_Writer_Error'Access, "writer error");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Error messages");
   end Name;

end Routes_To_Json.Error_Messages.Tests;
