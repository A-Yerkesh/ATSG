--  Writing aerodromes, airspace volumes, significant points and routes as
--  JSON for the air situation display.

with Aeronautical_Data;
with Routes;

package Json_Writer is

   --  Reasons why the JSON file could not be written.
   type Writer_Error_Type is
     (Cannot_Create_File,
      Cannot_Write_File,
      Cannot_Replace_File,
      Unexpected_Error);

   --  Whether the file was written, or the reason why not.
   type Write_Result_Type (Written_Successfully : Boolean) is record
      case Written_Successfully is
         when True  => null;
         when False => Error : Writer_Error_Type;
      end case;
   end record;

   --  Number of lines of the JSON document of the aerodromes, airspace
   --  volumes and significant points: 8, and one more for each aerodrome,
   --  each volume and each point.
   function Line_Count
     (Data : Aeronautical_Data.Aeronautical_Data_Type) return Positive;

   --  Line number N of the JSON document of the aerodromes, airspace volumes
   --  and significant points, e.g. "{" for line 1, or the first aerodrome
   --  for line 3.
   function Json_Line
     (Data   : Aeronautical_Data.Aeronautical_Data_Type;
      Number : Positive) return String
     with Pre => Number <= Line_Count (Data);

   --  Writes the aerodromes, airspace volumes and significant points as JSON
   --  to the named file, e.g. "data/airspace.json", replacing it if it
   --  exists, and returns whether that succeeded.
   function Write
     (Data      : Aeronautical_Data.Aeronautical_Data_Type;
      File_Name : String) return Write_Result_Type;

   --  Number of lines of the JSON document of the routes: 4, and one more
   --  for each route.
   function Line_Count (Data : Routes.Routes_Array_Type) return Positive;

   --  Line number N of the JSON document of the routes, e.g. "{" for line 1,
   --  or the first route for line 3.
   function Json_Line
     (Data   : Routes.Routes_Array_Type;
      Number : Positive) return String
     with Pre => Number <= Line_Count (Data);

   --  Writes the routes as JSON to the named file, e.g. "data/routes.json",
   --  replacing it if it exists, and returns whether that succeeded.
   function Write
     (Data      : Routes.Routes_Array_Type;
      File_Name : String) return Write_Result_Type;

end Json_Writer;
