--  Reading a pseudo-AIP airspace description from a file into its
--  aerodromes, airspace volumes and significant points.

with Aip_To_Json.Aeronautical_Data;

package Aip_To_Json.Reader is

   use type Aeronautical_Data.Aerodrome_Count_Type;
   use type Aeronautical_Data.Airspace_Volume_Count_Type;
   use type Aeronautical_Data.Significant_Point_Count_Type;

   Max_Line_Length : constant := 200;
   Max_Line_Count  : constant := 10_000;

   type Line_Number_Type is range 1 .. Max_Line_Count;

   --  Reasons why a file is not a valid airspace description.
   type Reader_Error_Kind_Type is
     (Cannot_Open_File,
      Cannot_Read_File,
      Cannot_Close_File,
      Too_Many_Lines,
      Line_Too_Long,
      Tab_Not_Allowed,
      Unknown_Keyword,
      Statement_Outside_Block,
      Statement_Out_Of_Order,
      Missing_Statement,
      Missing_End,
      Invalid_Name,
      Duplicate_Name,
      Invalid_Kind,
      Invalid_Class,
      Invalid_Unit,
      Invalid_Position,
      Invalid_Lateral_Limit,
      Invalid_Vertical_Limit,
      Lower_Not_Below_Upper,
      Too_Many_Aerodromes,
      Too_Many_Airspace_Volumes,
      Too_Many_Significant_Points,
      Unexpected_Error);

   --  Errors about the whole file, which have no line.
   subtype Whole_File_Error_Kind_Type is Reader_Error_Kind_Type
     with Static_Predicate =>
       Whole_File_Error_Kind_Type in Cannot_Open_File | Cannot_Close_File;

   --  The first error in a file, e.g. Invalid_Position on line 12, with no
   --  line for an error about the whole file.
   type Reader_Error_Type
     (Kind : Reader_Error_Kind_Type := Unexpected_Error)
   is record
      case Kind is
         when Whole_File_Error_Kind_Type =>
            null;
         when others =>
            Line_Number : Line_Number_Type;
      end case;
   end record;

   --  The aerodromes, airspace volumes and significant points of a file, or
   --  its first error. After an error there is no data, and all counts are 0.
   type Read_Result_Type
     (Read_Successfully       : Boolean;
      Aerodrome_Count         : Aeronautical_Data.Aerodrome_Count_Type;
      Airspace_Volume_Count   : Aeronautical_Data.Airspace_Volume_Count_Type;
      Significant_Point_Count : Aeronautical_Data.Significant_Point_Count_Type)
   is record
      case Read_Successfully is
         when True  =>
            Data  : Aeronautical_Data.Aeronautical_Data_Type
                      (Aerodrome_Count,
                       Airspace_Volume_Count,
                       Significant_Point_Count);
         when False =>
            Error : Reader_Error_Type;
      end case;
   end record
     with Dynamic_Predicate =>
       Read_Result_Type.Read_Successfully
       or else (Read_Result_Type.Aerodrome_Count = 0
                and then Read_Result_Type.Airspace_Volume_Count = 0
                and then Read_Result_Type.Significant_Point_Count = 0);

   --  Reads the airspace description in the named file, e.g.
   --  "data/airspace.txt", and returns its aerodromes, airspace volumes and
   --  significant points, or its first error.
   function Read (File_Name : String) return Read_Result_Type;

end Aip_To_Json.Reader;
