--  Messages for people about problems in writing the predefined routes as
--  JSON.

with Aip_Reader;
with Routes;

package Routes_To_Json.Error_Messages is

   --  The message for an error in an airspace description file, e.g.
   --  "data/airspace.txt:12: invalid airspace description".
   function Reader_Message
     (File_Name : String;
      Error     : Aip_Reader.Reader_Error_Type) return String;

   --  The message for a name that a route uses but the airspace description
   --  file does not have, e.g.
   --  "data/airspace.txt: a route needs point ARNIK, which is missing".
   function Routes_Message
     (File_Name : String;
      Error     : Routes.Route_Error_Type) return String;

   --  The message for a JSON file that could not be written, e.g.
   --  "data/routes.json: cannot write the file".
   function Writer_Message (File_Name : String) return String;

end Routes_To_Json.Error_Messages;
