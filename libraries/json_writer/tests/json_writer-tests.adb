with Ada.Directories;
with Ada.Text_IO;
with AUnit.Assertions; use AUnit.Assertions;

package body Json_Writer.Tests is

   use type Aeronautical_Data.Degrees_Type;

   --  Where the tests write their JSON. It is build output and is not kept.
   Output_File_Name : constant String := "obj/tests/writer_test_output.json";

   --  A name from its text, e.g. CTR-W.
   function Name_Of (Text : String) return Aeronautical_Data.Name_Type is
     (Aeronautical_Data.Names.To_Bounded_String (Text));

   --  A position from its latitude and longitude in degrees.
   function Position_Of
     (Latitude_Deg  : Aeronautical_Data.Degrees_Type;
      Longitude_Deg : Aeronautical_Data.Degrees_Type)
      return Aeronautical_Data.Position_Type
   is ((Latitude_Deg => Latitude_Deg, Longitude_Deg => Longitude_Deg));

   --  One aerodrome, a circle, a polygon with a negative longitude, and two
   --  significant points.
   Sample_Data : constant Aeronautical_Data.Aeronautical_Data_Type :=
     (Aerodrome_Count         => 1,
      Airspace_Volume_Count   => 2,
      Significant_Point_Count => 2,
      Aerodromes              =>
        [(Name               => Name_Of ("APTW"),
          Reference_Position => Position_Of (60.0, 17.0))],
      Significant_Points      =>
        [(Name => Name_Of ("BELOS"), Position => Position_Of (60.5, 21.75)),
         (Name => Name_Of ("CORDA"), Position => Position_Of (60.5, 25.0))],
      Airspace_Volumes        =>
        [(Name          => Name_Of ("CTR-W"),
          Kind          => Aeronautical_Data.CTR,
          Class         => Aeronautical_Data.Class_D,
          Ansp          => Name_Of ("ANSP-WEST"),
          Unit          => Aeronautical_Data.TWR,
          Lateral_Limit =>
            (Shape        => Aeronautical_Data.Circle,
             Corner_Count => 0,
             Centre       => Position_Of (60.0, 17.0),
             Radius_NM    => 10),
          Upper_Limit   =>
            (Reference => Aeronautical_Data.Feet_Amsl, Altitude_Ft => 2_500),
          Lower_Limit   =>
            (Reference => Aeronautical_Data.Surface, Altitude_Ft => 0)),
         (Name          => Name_Of ("CTA-TRIANGLE"),
          Kind          => Aeronautical_Data.CTA,
          Class         => Aeronautical_Data.Class_C,
          Ansp          => Name_Of ("ANSP-WEST"),
          Unit          => Aeronautical_Data.ACC,
          Lateral_Limit =>
            (Shape        => Aeronautical_Data.Polygon,
             Corner_Count => 3,
             Corners      =>
               [Position_Of (61.0, 16.0),
                Position_Of (61.0, 18.0),
                Position_Of (59.5, -1.25)]),
          Upper_Limit   =>
            (Reference => Aeronautical_Data.Unlimited, Altitude_Ft => 66_000),
          Lower_Limit   =>
            (Reference   => Aeronautical_Data.Flight_Level,
             Altitude_Ft => 9_500))]);

   --  No aerodromes, no airspace volumes and no significant points.
   Empty_Data : constant Aeronautical_Data.Aeronautical_Data_Type :=
     (Aerodrome_Count         => 0,
      Airspace_Volume_Count   => 0,
      Significant_Point_Count => 0,
      Aerodromes              => [],
      Airspace_Volumes        => [],
      Significant_Points      => []);

   --  Fails the test unless the line of the document is the expected one.
   procedure Assert_Line
     (Data     : Aeronautical_Data.Aeronautical_Data_Type;
      Number   : Positive;
      Expected : String);

   procedure Assert_Line
     (Data     : Aeronautical_Data.Aeronautical_Data_Type;
      Number   : Positive;
      Expected : String)
   is
      Actual : constant String := Json_Line (Data, Number);
   begin
      Assert
        (Actual = Expected,
         "line" & Positive'Image (Number) & ": got " & Actual
         & ", expected " & Expected);
   end Assert_Line;

   --  True if the file holds exactly the lines of the document.
   function File_Matches
     (File_Name : String;
      Data      : Aeronautical_Data.Aeronautical_Data_Type) return Boolean;

   function File_Matches
     (File_Name : String;
      Data      : Aeronautical_Data.Aeronautical_Data_Type) return Boolean
   is
      File    : Ada.Text_IO.File_Type;
      Matches : Boolean := True;
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, File_Name);
      for Number in 1 .. Line_Count (Data) loop
         Matches :=
           Matches
           and then not Ada.Text_IO.End_Of_File (File)
           and then Ada.Text_IO.Get_Line (File) = Json_Line (Data, Number);
      end loop;
      Matches := Matches and then Ada.Text_IO.End_Of_File (File);
      Ada.Text_IO.Close (File);
      return Matches;
   end File_Matches;

   --  Counts 8 lines around the objects, and one line for each object.
   procedure Test_Line_Count
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Line_Count
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Line_Count (Empty_Data) = 8, "lines of empty data");
      Assert (Line_Count (Sample_Data) = 13, "lines of sample data");
   end Test_Line_Count;

   --  Writes empty arrays when there are no objects.
   procedure Test_Empty_Lines
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Empty_Lines
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Line (Empty_Data, 1, "{");
      Assert_Line (Empty_Data, 2, "  ""aerodromes"": [");
      Assert_Line (Empty_Data, 3, "  ],");
      Assert_Line (Empty_Data, 4, "  ""airspace_volumes"": [");
      Assert_Line (Empty_Data, 5, "  ],");
      Assert_Line (Empty_Data, 6, "  ""significant_points"": [");
      Assert_Line (Empty_Data, 7, "  ]");
      Assert_Line (Empty_Data, 8, "}");
   end Test_Empty_Lines;

   --  Writes an aerodrome, a circle, a polygon and two significant points,
   --  each on its own line, with a comma after every object but the last of
   --  its array.
   procedure Test_Sample_Lines
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Sample_Lines
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Line (Sample_Data, 1, "{");
      Assert_Line (Sample_Data, 2, "  ""aerodromes"": [");
      Assert_Line
        (Sample_Data, 3,
         "    {""name"": ""APTW"", ""latitude_deg"": 60.000000,"
         & " ""longitude_deg"": 17.000000}");
      Assert_Line (Sample_Data, 4, "  ],");
      Assert_Line (Sample_Data, 5, "  ""airspace_volumes"": [");
      Assert_Line
        (Sample_Data, 6,
         "    {""name"": ""CTR-W"", ""type"": ""CTR"", ""class"": ""D"","
         & " ""ansp"": ""ANSP-WEST"", ""unit"": ""TWR"","
         & " ""circle"": {""centre"": {""latitude_deg"": 60.000000,"
         & " ""longitude_deg"": 17.000000}, ""radius_nm"": 10},"
         & " ""upper_flight_level"": 25.00,"
         & " ""upper_text"": ""2500 FT AMSL"","
         & " ""lower_flight_level"": 0.00, ""lower_text"": ""SFC""},");
      Assert_Line
        (Sample_Data, 7,
         "    {""name"": ""CTA-TRIANGLE"", ""type"": ""CTA"","
         & " ""class"": ""C"", ""ansp"": ""ANSP-WEST"", ""unit"": ""ACC"","
         & " ""polygon"": ["
         & "{""latitude_deg"": 61.000000, ""longitude_deg"": 16.000000}, "
         & "{""latitude_deg"": 61.000000, ""longitude_deg"": 18.000000}, "
         & "{""latitude_deg"": 59.500000, ""longitude_deg"": -1.250000}],"
         & " ""upper_flight_level"": 660.00, ""upper_text"": ""UNL"","
         & " ""lower_flight_level"": 95.00, ""lower_text"": ""FL 95""}");
      Assert_Line (Sample_Data, 8, "  ],");
      Assert_Line (Sample_Data, 9, "  ""significant_points"": [");
      Assert_Line
        (Sample_Data, 10,
         "    {""name"": ""BELOS"", ""latitude_deg"": 60.500000,"
         & " ""longitude_deg"": 21.750000},");
      Assert_Line
        (Sample_Data, 11,
         "    {""name"": ""CORDA"", ""latitude_deg"": 60.500000,"
         & " ""longitude_deg"": 25.000000}");
      Assert_Line (Sample_Data, 12, "  ]");
      Assert_Line (Sample_Data, 13, "}");
   end Test_Sample_Lines;

   --  Writes every line to the file and leaves no temporary file.
   procedure Test_Write (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Write (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
      Writing : constant Write_Result_Type :=
        Write (Sample_Data, Output_File_Name);
   begin
      Assert (Writing.Written_Successfully, "file not written");
      Assert
        (File_Matches (Output_File_Name, Sample_Data),
         "file does not hold the lines of the document");
      Assert
        (not Ada.Directories.Exists (Output_File_Name & ".tmp"),
         "temporary file left");
   end Test_Write;

   --  Replaces a file that exists with the new document.
   procedure Test_Replace (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Replace (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      First_Writing  : constant Write_Result_Type :=
        Write (Empty_Data, Output_File_Name);
      Second_Writing : constant Write_Result_Type :=
        Write (Sample_Data, Output_File_Name);
   begin
      Assert
        (First_Writing.Written_Successfully
         and then Second_Writing.Written_Successfully,
         "file not written twice");
      Assert
        (File_Matches (Output_File_Name, Sample_Data),
         "file does not hold the second document");
   end Test_Replace;

   --  Reports a file that cannot be created, in a folder that does not
   --  exist.
   procedure Test_Missing_Folder
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Missing_Folder
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Writing : constant Write_Result_Type :=
        Write (Sample_Data, "obj/tests/no_such_folder/airspace.json");
   begin
      Assert
        (not Writing.Written_Successfully
         and then Writing.Error = Cannot_Create_File,
         "missing folder not reported");
   end Test_Missing_Folder;

   --  A route through two points, and a direct route.
   Sample_Routes : constant Routes.Routes_Array_Type :=
     [(Intermediate_Point_Count => 2,
       Name                     => Name_Of ("APTW-APTE"),
       Departure                =>
         (Name               => Name_Of ("APTW"),
          Reference_Position => Position_Of (60.0, 17.0)),
       Intermediate_Points      =>
         [(Name => Name_Of ("BELOS"), Position => Position_Of (60.5, 21.75)),
          (Name => Name_Of ("CORDA"), Position => Position_Of (60.5, 25.0))],
       Destination              =>
         (Name               => Name_Of ("APTE"),
          Reference_Position => Position_Of (60.0, 33.0))),
      (Intermediate_Point_Count => 0,
       Name                     => Name_Of ("APTE-APTW"),
       Departure                =>
         (Name               => Name_Of ("APTE"),
          Reference_Position => Position_Of (60.0, 33.0)),
       Intermediate_Points      => [],
       Destination              =>
         (Name               => Name_Of ("APTW"),
          Reference_Position => Position_Of (60.0, 17.0)))];

   --  Fails the test unless the line of the document of the routes is the
   --  expected one.
   procedure Assert_Route_Line
     (Data     : Routes.Routes_Array_Type;
      Number   : Positive;
      Expected : String);

   procedure Assert_Route_Line
     (Data     : Routes.Routes_Array_Type;
      Number   : Positive;
      Expected : String)
   is
      Actual : constant String := Json_Line (Data, Number);
   begin
      Assert
        (Actual = Expected,
         "line" & Positive'Image (Number) & ": got " & Actual
         & ", expected " & Expected);
   end Assert_Route_Line;

   --  Writes an empty array when there are no routes.
   procedure Test_No_Routes
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_No_Routes
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      No_Routes : constant Routes.Routes_Array_Type := [];
   begin
      Assert (Line_Count (No_Routes) = 4, "lines of no routes");
      Assert_Route_Line (No_Routes, 1, "{");
      Assert_Route_Line (No_Routes, 2, "  ""routes"": [");
      Assert_Route_Line (No_Routes, 3, "  ]");
      Assert_Route_Line (No_Routes, 4, "}");
   end Test_No_Routes;

   --  Writes each route on its own line, with the names of its aerodromes
   --  and points but without positions.
   procedure Test_Route_Lines
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Route_Lines
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert (Line_Count (Sample_Routes) = 6, "lines of sample routes");
      Assert_Route_Line (Sample_Routes, 2, "  ""routes"": [");
      Assert_Route_Line
        (Sample_Routes, 3,
         "    {""name"": ""APTW-APTE"", ""departure"": ""APTW"","
         & " ""points"": [""BELOS"", ""CORDA""],"
         & " ""destination"": ""APTE""},");
      Assert_Route_Line
        (Sample_Routes, 4,
         "    {""name"": ""APTE-APTW"", ""departure"": ""APTE"","
         & " ""points"": [], ""destination"": ""APTW""}");
      Assert_Route_Line (Sample_Routes, 5, "  ]");
      Assert_Route_Line (Sample_Routes, 6, "}");
   end Test_Route_Lines;

   --  Writes every line of the routes to the file.
   procedure Test_Write_Routes
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Write_Routes
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Writing : constant Write_Result_Type :=
        Write (Sample_Routes, Output_File_Name);
      File    : Ada.Text_IO.File_Type;
   begin
      Assert (Writing.Written_Successfully, "routes not written");
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Output_File_Name);
      for Number in 1 .. Line_Count (Sample_Routes) loop
         Assert_Route_Line
           (Sample_Routes, Number, Ada.Text_IO.Get_Line (File));
      end loop;
      Assert (Ada.Text_IO.End_Of_File (File), "file has more lines");
      Ada.Text_IO.Close (File);
   end Test_Write_Routes;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_No_Routes'Access, "no routes");
      Register_Routine (Test, Test_Route_Lines'Access, "sample routes");
      Register_Routine (Test, Test_Write_Routes'Access, "write routes");
      Register_Routine (Test, Test_Line_Count'Access, "line count");
      Register_Routine (Test, Test_Empty_Lines'Access, "empty data");
      Register_Routine (Test, Test_Sample_Lines'Access, "sample data");
      Register_Routine (Test, Test_Write'Access, "write");
      Register_Routine (Test, Test_Replace'Access, "replace");
      Register_Routine (Test, Test_Missing_Folder'Access, "missing folder");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("JSON writer");
   end Name;

end Json_Writer.Tests;
