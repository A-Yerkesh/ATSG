with Ada.Directories;
with Ada.Text_IO;
with Interfaces;
with Aip_To_Json.Coordinates;
with Aip_To_Json.Json_Utilities;
with Aip_To_Json.Lateral_Limits;
with Aip_To_Json.Vertical_Limits;

package body Aip_To_Json.Json_Writer is

   use type Interfaces.IEEE_Float_64;
   use type Lateral_Limits.Corner_Count_Type;

   Degree_Decimals       : constant := 6;
   Flight_Level_Decimals : constant := 2;

   --  Lines of the document for A aerodromes, V airspace volumes and P
   --  significant points:
   --    1                         {
   --    2                           "aerodromes": [
   --    3 .. A + 2                    one aerodrome on each line
   --    A + 3                       ],
   --    A + 4                       "airspace_volumes": [
   --    A + 5 .. A + V + 4            one airspace volume on each line
   --    A + V + 5                   ],
   --    A + V + 6                   "significant_points": [
   --    A + V + 7 .. A + V + P + 6    one significant point on each line
   --    A + V + P + 7               ]
   --    A + V + P + 8             }
   Lines_Around_Objects : constant := 8;
   First_Aerodrome_Line : constant := 3;

   Array_Indent     : constant String := "  ";
   Object_Indent    : constant String := "    ";
   Separator        : constant String := ", ";
   Temporary_Suffix : constant String := ".tmp";

   --  A field of a JSON object, e.g. "name": "CTR-W".
   function Field (Key : String; Value : String) return String is
     (Json_Utilities.Json_String (Key) & ": " & Value);

   --  An angle with 6 decimals, e.g. 60.202222.
   function Degrees_Json (Angle_Deg : Coordinates.Degrees_Type) return String
   is (Json_Utilities.Json_Decimal
         (Interfaces.IEEE_Float_64 (Angle_Deg), Degree_Decimals));

   --  The two fields of a position, e.g. "latitude_deg": 60.000000,
   --  "longitude_deg": 17.000000.
   function Position_Fields (Position : Coordinates.Position_Type)
     return String
   is (Field ("latitude_deg", Degrees_Json (Position.Latitude_Deg))
       & Separator
       & Field ("longitude_deg", Degrees_Json (Position.Longitude_Deg)));

   --  A position as a JSON object, e.g. {"latitude_deg": 60.000000,
   --  "longitude_deg": 17.000000}.
   function Position_Json (Position : Coordinates.Position_Type) return String
   is ("{" & Position_Fields (Position) & "}");

   --  A name as a JSON string, e.g. "CTR-W".
   function Name_Json (Name : Aeronautical_Data.Name_Type) return String is
     (Json_Utilities.Json_String (Aeronautical_Data.Names.To_String (Name)));

   --  A vertical limit as a flight level with 2 decimals, e.g. 245.00.
   function Flight_Level_Json
     (Limit : Vertical_Limits.Vertical_Limit_Type) return String
   is (Json_Utilities.Json_Decimal
         (Interfaces.IEEE_Float_64 (Limit.Altitude_Ft)
          / Interfaces.IEEE_Float_64 (Vertical_Limits.Feet_Per_Flight_Level),
          Flight_Level_Decimals));

   --  The corners of a polygon as a JSON array of positions.
   function Corners_Json (Corners : Lateral_Limits.Corners_Type) return String
     with Pre => Corners'Length > 0;

   --  A lateral limit as its JSON field, e.g. "circle": {"centre": {...},
   --  "radius_nm": 10}.
   function Lateral_Limit_Json
     (Limit : Lateral_Limits.Lateral_Limit_Type) return String
   is (case Limit.Shape is
         when Lateral_Limits.Circle  =>
           Field
             ("circle",
              "{" & Field ("centre", Position_Json (Limit.Centre))
              & Separator
              & Field
                  ("radius_nm",
                   Json_Utilities.Json_Whole_Number
                     (Natural (Limit.Radius_NM)))
              & "}"),
         when Lateral_Limits.Polygon =>
           Field ("polygon", Corners_Json (Limit.Corners)));

   --  An aerodrome as a JSON object, e.g. {"name": "APTW", "latitude_deg":
   --  60.000000, "longitude_deg": 17.000000}.
   function Aerodrome_Json
     (Aerodrome : Aeronautical_Data.Aerodrome_Type) return String
   is ("{" & Field ("name", Name_Json (Aerodrome.Name))
       & Separator & Position_Fields (Aerodrome.Reference_Position)
       & "}");

   --  An airspace volume as a JSON object, e.g. {"name": "CTR-W", "type":
   --  "CTR", ..., "lower_text": "SFC"}.
   function Airspace_Volume_Json
     (Volume : Aeronautical_Data.Airspace_Volume_Type) return String
   is ("{" & Field ("name", Name_Json (Volume.Name))
       & Separator
       & Field
           ("type",
            Json_Utilities.Json_String
              (Aeronautical_Data.Airspace_Kind_Text (Volume.Kind)))
       & Separator
       & Field
           ("class",
            Json_Utilities.Json_String
              (Aeronautical_Data.Airspace_Class_Text (Volume.Class)))
       & Separator
       & Field ("ansp", Name_Json (Volume.Ansp))
       & Separator
       & Field
           ("unit",
            Json_Utilities.Json_String
              (Aeronautical_Data.Control_Unit_Text (Volume.Unit)))
       & Separator
       & Lateral_Limit_Json (Volume.Lateral_Limit)
       & Separator
       & Field ("upper_flight_level", Flight_Level_Json (Volume.Upper_Limit))
       & Separator
       & Field
           ("upper_text",
            Json_Utilities.Json_String
              (Vertical_Limits.Limit_Text (Volume.Upper_Limit)))
       & Separator
       & Field ("lower_flight_level", Flight_Level_Json (Volume.Lower_Limit))
       & Separator
       & Field
           ("lower_text",
            Json_Utilities.Json_String
              (Vertical_Limits.Limit_Text (Volume.Lower_Limit)))
       & "}");

   --  A significant point as a JSON object, e.g. {"name": "CORDA",
   --  "latitude_deg": 60.333333, "longitude_deg": 25.000000}.
   function Significant_Point_Json
     (Point : Aeronautical_Data.Significant_Point_Type) return String
   is ("{" & Field ("name", Name_Json (Point.Name))
       & Separator & Position_Fields (Point.Position)
       & "}");

   --  An object as one line of an array, with a comma after it unless it is
   --  the last one.
   function Array_Line (Object : String; Is_Last : Boolean) return String is
     (Object_Indent & Object & (if Is_Last then "" else ","));

   --  Creates the named file for writing, replacing it if it exists, and
   --  tells whether it could be created.
   function Create_For_Writing
     (File : in out Ada.Text_IO.File_Type;
      Name : String) return Boolean;

   --  Writes one line to an open file and tells whether it was written.
   function Write_Line
     (File : Ada.Text_IO.File_Type;
      Line : String) return Boolean;

   --  Closes an open file and tells whether it could be closed.
   function Close_File (File : in out Ada.Text_IO.File_Type) return Boolean;

   --  Deletes the named file if it exists, and tells whether no file of
   --  that name is left.
   function Delete_If_Exists (Name : String) return Boolean;

   --  Renames a file, e.g. "data/airspace.json.tmp" to
   --  "data/airspace.json", and tells whether it could be renamed.
   function Rename_File (Old_Name : String; New_Name : String) return Boolean;

   --  Writes every line of the JSON document to an open file, and tells
   --  whether all of them were written.
   function Write_All_Lines
     (File : Ada.Text_IO.File_Type;
      Data : Aeronautical_Data.Aeronautical_Data_Type) return Boolean;

   --  Writes the document to the temporary file that was created for it,
   --  closes it and puts it in place of the named file.
   function Write_And_Replace
     (Data           : Aeronautical_Data.Aeronautical_Data_Type;
      File           : in out Ada.Text_IO.File_Type;
      Temporary_Name : String;
      File_Name      : String) return Write_Result_Type;

   function Corners_Json (Corners : Lateral_Limits.Corners_Type) return String
   is
      Separators_Length : constant Natural :=
        (Corners'Length - 1) * Separator'Length;
      Positions_Length  : constant Natural :=
        [for Corner of Corners => Position_Json (Corner)'Length]'Reduce
          ("+", 0);
      Joined            : String (1 .. Positions_Length + Separators_Length);
      Next_Free         : Positive := Joined'First;
   begin
      for Index in Corners'Range loop
         declare
            Corner : constant String := Position_Json (Corners (Index));
         begin
            Joined (Next_Free .. Next_Free + Corner'Length - 1) := Corner;
            Next_Free := Next_Free + Corner'Length;
            if Index < Corners'Last then
               Joined (Next_Free .. Next_Free + Separator'Length - 1) :=
                 Separator;
               Next_Free := Next_Free + Separator'Length;
            end if;
         end;
      end loop;
      return "[" & Joined & "]";
   end Corners_Json;

   function Line_Count
     (Data : Aeronautical_Data.Aeronautical_Data_Type) return Positive
   is (Natural (Data.Aerodrome_Count)
       + Natural (Data.Airspace_Volume_Count)
       + Natural (Data.Significant_Point_Count)
       + Lines_Around_Objects);

   function Json_Line
     (Data   : Aeronautical_Data.Aeronautical_Data_Type;
      Number : Positive) return String
   is
      Aerodrome_Count       : constant Natural :=
        Natural (Data.Aerodrome_Count);
      Volume_Count          : constant Natural :=
        Natural (Data.Airspace_Volume_Count);
      Point_Count           : constant Natural :=
        Natural (Data.Significant_Point_Count);
      Aerodromes_End_Line   : constant Positive :=
        First_Aerodrome_Line + Aerodrome_Count;
      Volumes_Start_Line    : constant Positive := Aerodromes_End_Line + 1;
      First_Volume_Line     : constant Positive := Volumes_Start_Line + 1;
      Volumes_End_Line      : constant Positive :=
        First_Volume_Line + Volume_Count;
      Points_Start_Line     : constant Positive := Volumes_End_Line + 1;
      First_Point_Line      : constant Positive := Points_Start_Line + 1;
      Points_End_Line       : constant Positive :=
        First_Point_Line + Point_Count;
   begin
      return
        (if Number = 1 then
           "{"
         elsif Number = 2 then
           Array_Indent & Json_Utilities.Json_String ("aerodromes") & ": ["
         elsif Number < Aerodromes_End_Line then
           Array_Line
             (Aerodrome_Json
                (Data.Aerodromes
                   (Aeronautical_Data.Aerodrome_Index_Type
                      (Number - First_Aerodrome_Line + 1))),
              Is_Last => Number = Aerodromes_End_Line - 1)
         elsif Number = Aerodromes_End_Line then
           Array_Indent & "],"
         elsif Number = Volumes_Start_Line then
           Array_Indent & Json_Utilities.Json_String ("airspace_volumes")
           & ": ["
         elsif Number < Volumes_End_Line then
           Array_Line
             (Airspace_Volume_Json
                (Data.Airspace_Volumes
                   (Aeronautical_Data.Airspace_Volume_Index_Type
                      (Number - First_Volume_Line + 1))),
              Is_Last => Number = Volumes_End_Line - 1)
         elsif Number = Volumes_End_Line then
           Array_Indent & "],"
         elsif Number = Points_Start_Line then
           Array_Indent & Json_Utilities.Json_String ("significant_points")
           & ": ["
         elsif Number < Points_End_Line then
           Array_Line
             (Significant_Point_Json
                (Data.Significant_Points
                   (Aeronautical_Data.Significant_Point_Index_Type
                      (Number - First_Point_Line + 1))),
              Is_Last => Number = Points_End_Line - 1)
         elsif Number = Points_End_Line then
           Array_Indent & "]"
         else
           "}");
   end Json_Line;

   function Create_For_Writing
     (File : in out Ada.Text_IO.File_Type;
      Name : String) return Boolean
   is
   begin
      Ada.Text_IO.Create (File, Ada.Text_IO.Out_File, Name);
      return True;
   exception
      when Ada.Text_IO.Name_Error | Ada.Text_IO.Use_Error =>
         return False;
   end Create_For_Writing;

   function Write_Line
     (File : Ada.Text_IO.File_Type;
      Line : String) return Boolean
   is
   begin
      Ada.Text_IO.Put_Line (File, Line);
      return True;
   exception
      when Ada.Text_IO.Device_Error =>
         return False;
   end Write_Line;

   function Close_File (File : in out Ada.Text_IO.File_Type) return Boolean is
   begin
      Ada.Text_IO.Close (File);
      return True;
   exception
      when Ada.Text_IO.Device_Error =>
         return False;
   end Close_File;

   function Delete_If_Exists (Name : String) return Boolean is
   begin
      if Ada.Directories.Exists (Name) then
         Ada.Directories.Delete_File (Name);
      end if;
      return True;
   exception
      when Ada.Directories.Name_Error | Ada.Directories.Use_Error =>
         return False;
   end Delete_If_Exists;

   function Rename_File (Old_Name : String; New_Name : String) return Boolean
   is
   begin
      Ada.Directories.Rename (Old_Name, New_Name);
      return True;
   exception
      when Ada.Directories.Name_Error | Ada.Directories.Use_Error =>
         return False;
   end Rename_File;

   function Write_All_Lines
     (File : Ada.Text_IO.File_Type;
      Data : Aeronautical_Data.Aeronautical_Data_Type) return Boolean
   is
      Has_Failed : Boolean := False;
   begin
      for Number in 1 .. Line_Count (Data) loop
         exit when Has_Failed;
         Has_Failed := not Write_Line (File, Json_Line (Data, Number));
      end loop;
      return not Has_Failed;
   end Write_All_Lines;

   function Write_And_Replace
     (Data           : Aeronautical_Data.Aeronautical_Data_Type;
      File           : in out Ada.Text_IO.File_Type;
      Temporary_Name : String;
      File_Name      : String) return Write_Result_Type
   is
      All_Lines_Written : constant Boolean := Write_All_Lines (File, Data);
      Closed            : constant Boolean := Close_File (File);
      Old_File_Removed  : constant Boolean :=
        All_Lines_Written and then Closed
        and then Delete_If_Exists (File_Name);
      Replaced          : constant Boolean :=
        Old_File_Removed and then Rename_File (Temporary_Name, File_Name);
   begin
      return
        (if Replaced then
           (Written_Successfully => True)
         elsif not All_Lines_Written or else not Closed then
           (Written_Successfully => False, Error => Cannot_Write_File)
         elsif not Replaced then
           (Written_Successfully => False, Error => Cannot_Replace_File)
         else
           (Written_Successfully => False, Error => Unexpected_Error));
   end Write_And_Replace;

   function Write
     (Data      : Aeronautical_Data.Aeronautical_Data_Type;
      File_Name : String) return Write_Result_Type
   is
      Temporary_Name : constant String := File_Name & Temporary_Suffix;
      File           : Ada.Text_IO.File_Type;
      Created        : constant Boolean :=
        Create_For_Writing (File, Temporary_Name);
   begin
      return
        (if Created then
           Write_And_Replace (Data, File, Temporary_Name, File_Name)
         else
           (Written_Successfully => False, Error => Cannot_Create_File));
   end Write;

end Aip_To_Json.Json_Writer;
