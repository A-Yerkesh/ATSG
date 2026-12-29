--  Messages for people about problems with the files of the module that
--  converts the pseudo-AIP airspace description to JSON.

with Aip_To_Json.Json_Writer;
with Aip_To_Json.Reader;

package Aip_To_Json.Error_Messages is

   --  The message for an error in a description file, e.g.
   --  "data/airspace.txt:12: invalid position".
   function Reader_Message
     (File_Name : String;
      Error     : Reader.Reader_Error_Type) return String;

   --  The message for an error in writing a JSON file, e.g.
   --  "data/airspace.json: cannot create the file".
   function Writer_Message
     (File_Name : String;
      Error     : Json_Writer.Writer_Error_Type) return String;

end Aip_To_Json.Error_Messages;
