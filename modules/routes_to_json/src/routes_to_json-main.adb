--  Main procedure of the module that writes the predefined routes as JSON,
--  with their names checked against the airspace description, e.g.:
--    routes_to_json data/airspace.txt data/routes.json

with Ada.Command_Line;
with Ada.Exceptions;
with Ada.Text_IO;
with Aip_Reader;
with Json_Writer;
with Routes;
with Routes_To_Json.Error_Messages;

procedure Routes_To_Json.Main is

   Expected_Argument_Count    : constant := 2;
   Problem_Exit_Status        : constant Ada.Command_Line.Exit_Status := 1;
   Internal_Error_Exit_Status : constant Ada.Command_Line.Exit_Status := 2;

   Usage : constant String :=
     "usage: routes_to_json <airspace description file> <JSON file>";

   --  Writes a message for people on standard error. If even that fails,
   --  nothing more can be reported, and the exit status still shows it.
   procedure Report (Message : String);

   --  Reports a problem with the input or output and sets the exit status
   --  that stands for it.
   procedure Report_Problem (Message : String);

   --  Writes the routes to the JSON file and reports a failure.
   procedure Write_Routes
     (Route_List     : Routes.Routes_Array_Type;
      Json_File_Name : String);

   --  Reads the description file, builds the routes and writes them to the
   --  JSON file, and reports the first problem.
   procedure Export (Description_File_Name : String; Json_File_Name : String);

   procedure Report (Message : String) is
   begin
      Ada.Text_IO.Put_Line (Ada.Text_IO.Standard_Error, Message);
   exception
      when Ada.Text_IO.Device_Error =>
         null;
   end Report;

   procedure Report_Problem (Message : String) is
   begin
      Report (Message);
      Ada.Command_Line.Set_Exit_Status (Problem_Exit_Status);
   end Report_Problem;

   procedure Write_Routes
     (Route_List     : Routes.Routes_Array_Type;
      Json_File_Name : String)
   is
      Writing : constant Json_Writer.Write_Result_Type :=
        Json_Writer.Write (Route_List, Json_File_Name);
   begin
      if not Writing.Written_Successfully then
         Report_Problem (Error_Messages.Writer_Message (Json_File_Name));
      end if;
   end Write_Routes;

   procedure Export (Description_File_Name : String; Json_File_Name : String)
   is
      Description : constant Aip_Reader.Read_Result_Type :=
        Aip_Reader.Read (Description_File_Name);
   begin
      if Description.Read_Successfully then
         declare
            Building : constant Routes.Routes_Result_Type :=
              Routes.Build_Routes (Description.Data);
         begin
            if Building.Built_Successfully then
               Write_Routes (Building.Routes, Json_File_Name);
            else
               Report_Problem
                 (Error_Messages.Routes_Message
                    (Description_File_Name, Building.Error));
            end if;
         end;
      else
         Report_Problem
           (Error_Messages.Reader_Message
              (Description_File_Name, Description.Error));
      end if;
   end Export;

begin
   if Ada.Command_Line.Argument_Count = Expected_Argument_Count then
      Export
        (Description_File_Name => Ada.Command_Line.Argument (1),
         Json_File_Name        => Ada.Command_Line.Argument (2));
   else
      Report_Problem (Usage);
   end if;
exception
   when Error : others =>
      Report
        ("internal error: " & Ada.Exceptions.Exception_Information (Error));
      Ada.Command_Line.Set_Exit_Status (Internal_Error_Exit_Status);
end Routes_To_Json.Main;
