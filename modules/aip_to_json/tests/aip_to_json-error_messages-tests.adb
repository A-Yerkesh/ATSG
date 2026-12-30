with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Error_Messages.Tests is

   --  Fails the test unless the message is the expected one.
   procedure Assert_Message (Actual : String; Expected : String);

   procedure Assert_Message (Actual : String; Expected : String) is
   begin
      Assert
        (Actual = Expected, "got """ & Actual & """, expected """
                            & Expected & """");
   end Assert_Message;

   --  Names the file and the line of an error on a line.
   procedure Test_Error_On_Line
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Error_On_Line
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Reader_Message
           ("data/airspace.txt",
            (Kind => Aip_Reader.Invalid_Position, Line_Number => 12)),
         "data/airspace.txt:12: invalid position");
      Assert_Message
        (Reader_Message
           ("data/airspace.txt",
            (Kind => Aip_Reader.Missing_End, Line_Number => 1)),
         "data/airspace.txt:1: block without END");
   end Test_Error_On_Line;

   --  Names only the file of an error about the whole file.
   procedure Test_Error_Of_Whole_File
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Error_Of_Whole_File
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Reader_Message
           ("data/no_such_file.txt", (Kind => Aip_Reader.Cannot_Open_File)),
         "data/no_such_file.txt: cannot open the file");
   end Test_Error_Of_Whole_File;

   --  Gives the limits in messages about limits.
   procedure Test_Limits_In_Messages
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Limits_In_Messages
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Reader_Message
           ("a.txt", (Kind => Aip_Reader.Line_Too_Long, Line_Number => 2)),
         "a.txt:2: line longer than 200 characters");
      Assert_Message
        (Reader_Message
           ("a.txt",
            (Kind => Aip_Reader.Too_Many_Aerodromes, Line_Number => 31)),
         "a.txt:31: more than 10 aerodromes");
      Assert_Message
        (Reader_Message
           ("a.txt",
            (Kind        => Aip_Reader.Too_Many_Significant_Points,
             Line_Number => 31)),
         "a.txt:31: more than 10 significant points");
      Assert_Message
        (Reader_Message
           ("a.txt", (Kind => Aip_Reader.Invalid_Name, Line_Number => 1)),
         "a.txt:1: invalid name, use 1 to 24 of A to Z, 0 to 9 and -");
   end Test_Limits_In_Messages;

   --  Names the file of an error in writing.
   procedure Test_Writer_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Writer_Error
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Message
        (Writer_Message ("data/airspace.json", Json_Writer.Cannot_Create_File),
         "data/airspace.json: cannot create the file");
   end Test_Writer_Error;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Error_On_Line'Access, "error on a line");
      Register_Routine
        (Test, Test_Error_Of_Whole_File'Access, "error of the whole file");
      Register_Routine
        (Test, Test_Limits_In_Messages'Access, "limits in messages");
      Register_Routine (Test, Test_Writer_Error'Access, "writer error");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Error messages");
   end Name;

end Aip_To_Json.Error_Messages.Tests;
