--  Main procedure of the module that converts the pseudo-AIP airspace
--  description to JSON, e.g.:
--    aip_to_json data/airspace.txt data/airspace.json

with Ada.Command_Line;
with Ada.Exceptions;
with Ada.Text_IO;
with Aip_To_Json.Error_Messages;
with Aip_To_Json.Json_Writer;
with Aip_To_Json.Reader;

procedure Aip_To_Json.Main is

   Expected_Argument_Count  : constant := 2;
   Problem_Exit_Status      : constant Ada.Command_Line.Exit_Status := 1;
   Internal_Error_Exit_Status : constant Ada.Command_Line.Exit_Status := 2;

   Usage : constant String :=
     "usage: aip_to_json <airspace description file> <JSON file>";

   --  Writes a message for people on standard error. If even that fails,
   --  nothing more can be reported, and the exit status still shows it.
   procedure Report (Message : String);

   --  Reads the description file and writes its JSON file, and reports the
   --  first problem with either of them.
   procedure Convert (Description_File_Name : String; Json_File_Name : String);

   procedure Report (Message : String) is
   begin
      Ada.Text_IO.Put_Line (Ada.Text_IO.Standard_Error, Message);
   exception
      when Ada.Text_IO.Device_Error =>
         null;
   end Report;

   procedure Convert (Description_File_Name : String; Json_File_Name : String)
   is
      Description : constant Reader.Read_Result_Type :=
        Reader.Read (Description_File_Name);
   begin
      if Description.Read_Successfully then
         declare
            Json : constant Json_Writer.Write_Result_Type :=
              Json_Writer.Write (Description.Data, Json_File_Name);
         begin
            if not Json.Written_Successfully then
               Report
                 (Error_Messages.Writer_Message (Json_File_Name, Json.Error));
               Ada.Command_Line.Set_Exit_Status (Problem_Exit_Status);
            end if;
         end;
      else
         Report
           (Error_Messages.Reader_Message
              (Description_File_Name, Description.Error));
         Ada.Command_Line.Set_Exit_Status (Problem_Exit_Status);
      end if;
   end Convert;

begin
   if Ada.Command_Line.Argument_Count = Expected_Argument_Count then
      Convert
        (Description_File_Name => Ada.Command_Line.Argument (1),
         Json_File_Name        => Ada.Command_Line.Argument (2));
   else
      Report (Usage);
      Ada.Command_Line.Set_Exit_Status (Problem_Exit_Status);
   end if;
exception
   when Error : others =>
      Report
        ("internal error: " & Ada.Exceptions.Exception_Information (Error));
      Ada.Command_Line.Set_Exit_Status (Internal_Error_Exit_Status);
end Aip_To_Json.Main;
