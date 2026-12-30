with Ada.Characters.Latin_1;
with Ada.Streams.Stream_IO;
with Ada.Strings;
with Ada.Strings.Fixed;
with AUnit.Assertions; use AUnit.Assertions;
with Aip_Reader.Coordinate_Parser;
with Aip_Reader.Enumeration_Texts;

package body Aip_Reader.Tests is

   use type Aeronautical_Data.Shape_Type;
   use type Aeronautical_Data.Radius_NM_Type;
   use type Aeronautical_Data.Corner_Count_Type;
   use type Aeronautical_Data.Limit_Reference_Type;
   use type Aeronautical_Data.Altitude_Ft_Type;
   use type Aeronautical_Data.Airspace_Kind_Type;
   use type Aeronautical_Data.Airspace_Class_Type;
   use type Aeronautical_Data.Control_Unit_Type;

   package Airspace_Kind_Texts is
     new Enumeration_Texts
       (Aeronautical_Data.Airspace_Kind_Type,
        Aeronautical_Data.Airspace_Kind_Text);
   package Airspace_Class_Texts is
     new Enumeration_Texts
       (Aeronautical_Data.Airspace_Class_Type,
        Aeronautical_Data.Airspace_Class_Text);
   package Control_Unit_Texts is
     new Enumeration_Texts
       (Aeronautical_Data.Control_Unit_Type,
        Aeronautical_Data.Control_Unit_Text);

   LF    : constant String := [Ada.Characters.Latin_1.LF];
   CR_LF : constant String :=
     [Ada.Characters.Latin_1.CR, Ada.Characters.Latin_1.LF];
   Tab   : constant Character := Ada.Characters.Latin_1.HT;

   --  Where the tests write the text they give to the reader. It is build
   --  output and is not kept.
   Test_File_Name : constant String := "obj/tests/reader_test_input.txt";

   Circle : constant String :=
     "CIRCLE RADIUS 10 NM CENTRED ON 600000N 0170000E";
   Box    : constant String :=
     "623000N 0150000E - 623000N 0250000E - 573000N 0250000E"
     & " - 573000N 0150000E";

   --  A line of text with its line end, e.g. "END" and a line feed.
   function Line (Text : String; Line_End : String := LF) return String is
     (Text & Line_End);

   --  The text repeated the given number of times, e.g. "xxx" for "x" and 3.
   function Repeated (Text : String; Times : Positive) return String is
     [for Index in 1 .. Text'Length * Times =>
        Text (Text'First + (Index - 1) mod Text'Length)];

   --  A number with leading zeros to the given width, e.g. "007" for 7 and
   --  3.
   function Padded (Number : Natural; Width : Positive) return String is
     (Ada.Strings.Fixed.Tail
        (Ada.Strings.Fixed.Trim (Natural'Image (Number), Ada.Strings.Left),
         Width,
         '0'));

   --  The 3 lines of an aerodrome block, valid unless a value given is not.
   function Aerodrome_Block
     (Name     : String := "APTW";
      Position : String := "600000N 0170000E";
      Line_End : String := LF) return String
   is (Line ("AERODROME " & Name, Line_End)
       & Line ("  POSITION  " & Position, Line_End)
       & Line ("END", Line_End));

   --  The 9 lines of an airspace block, valid unless a value given is not:
   --  name on line 1, TYPE to LOWER on lines 2 to 8, END on line 9.
   function Airspace_Block
     (Name     : String := "CTR-W";
      Kind     : String := "CTR";
      Class    : String := "D";
      Ansp     : String := "ANSP-WEST";
      Unit     : String := "TWR";
      Lateral  : String := Circle;
      Upper    : String := "2500 FT AMSL";
      Lower    : String := "SFC";
      Line_End : String := LF) return String
   is (Line ("AIRSPACE " & Name, Line_End)
       & Line ("  TYPE      " & Kind, Line_End)
       & Line ("  CLASS     " & Class, Line_End)
       & Line ("  ANSP      " & Ansp, Line_End)
       & Line ("  UNIT      " & Unit, Line_End)
       & Line ("  LATERAL   " & Lateral, Line_End)
       & Line ("  UPPER     " & Upper, Line_End)
       & Line ("  LOWER     " & Lower, Line_End)
       & Line ("END", Line_End));

   --  The 3 lines of a significant point block, valid unless a value given
   --  is not.
   function Significant_Point_Block
     (Name     : String := "CORDA";
      Position : String := "602000N 0250000E";
      Line_End : String := LF) return String
   is (Line ("POINT " & Name, Line_End)
       & Line ("  POSITION  " & Position, Line_End)
       & Line ("END", Line_End));

   --  Writes the text to the test file, replacing what the file held.
   procedure Write_Test_File (Text : String);

   procedure Write_Test_File (Text : String) is
      File : Ada.Streams.Stream_IO.File_Type;
   begin
      Ada.Streams.Stream_IO.Create
        (File, Ada.Streams.Stream_IO.Out_File, Test_File_Name);
      String'Write (Ada.Streams.Stream_IO.Stream (File), Text);
      Ada.Streams.Stream_IO.Close (File);
   end Write_Test_File;

   --  Writes the given number of aerodrome blocks to the test file, named
   --  APT01, APT02 and so on.
   procedure Write_Aerodromes (Count : Positive);

   procedure Write_Aerodromes (Count : Positive) is
      File : Ada.Streams.Stream_IO.File_Type;
   begin
      Ada.Streams.Stream_IO.Create
        (File, Ada.Streams.Stream_IO.Out_File, Test_File_Name);
      for Number in 1 .. Count loop
         String'Write
           (Ada.Streams.Stream_IO.Stream (File),
            Aerodrome_Block (Name => "APT" & Padded (Number, 2)));
      end loop;
      Ada.Streams.Stream_IO.Close (File);
   end Write_Aerodromes;

   --  Writes the given number of airspace blocks to the test file, named
   --  V001, V002 and so on.
   procedure Write_Airspace_Volumes (Count : Positive);

   procedure Write_Airspace_Volumes (Count : Positive) is
      File : Ada.Streams.Stream_IO.File_Type;
   begin
      Ada.Streams.Stream_IO.Create
        (File, Ada.Streams.Stream_IO.Out_File, Test_File_Name);
      for Number in 1 .. Count loop
         String'Write
           (Ada.Streams.Stream_IO.Stream (File),
            Airspace_Block (Name => "V" & Padded (Number, 3)));
      end loop;
      Ada.Streams.Stream_IO.Close (File);
   end Write_Airspace_Volumes;

   --  Writes the given number of significant point blocks to the test file,
   --  named P01, P02 and so on.
   procedure Write_Significant_Points (Count : Positive);

   procedure Write_Significant_Points (Count : Positive) is
      File : Ada.Streams.Stream_IO.File_Type;
   begin
      Ada.Streams.Stream_IO.Create
        (File, Ada.Streams.Stream_IO.Out_File, Test_File_Name);
      for Number in 1 .. Count loop
         String'Write
           (Ada.Streams.Stream_IO.Stream (File),
            Significant_Point_Block (Name => "P" & Padded (Number, 2)));
      end loop;
      Ada.Streams.Stream_IO.Close (File);
   end Write_Significant_Points;

   --  Fails the test unless reading the test file fails with the expected
   --  error on the expected line.
   procedure Assert_Test_File_Error
     (Description   : String;
      Expected_Kind : Reader_Error_Kind_Type;
      Expected_Line : Line_Number_Type)
     with Pre => Expected_Kind not in Cannot_Open_File | Cannot_Close_File;

   procedure Assert_Test_File_Error
     (Description   : String;
      Expected_Kind : Reader_Error_Kind_Type;
      Expected_Line : Line_Number_Type)
   is
      Result : constant Read_Result_Type := Read (Test_File_Name);
   begin
      if Result.Read_Successfully then
         Assert (False, "read invalid text: " & Description);
      elsif Result.Error.Kind /= Expected_Kind then
         Assert
           (False,
            "wrong error for " & Description & ": got "
            & Reader_Error_Kind_Type'Image (Result.Error.Kind)
            & ", expected " & Reader_Error_Kind_Type'Image (Expected_Kind));
      else
         Assert
           (Result.Error.Line_Number = Expected_Line,
            "wrong line for " & Description & ": got"
            & Line_Number_Type'Image (Result.Error.Line_Number)
            & ", expected" & Line_Number_Type'Image (Expected_Line));
      end if;
   end Assert_Test_File_Error;

   --  Fails the test unless reading the text fails with the expected error
   --  on the expected line.
   procedure Assert_Error_On_Line
     (Description   : String;
      Text          : String;
      Expected_Kind : Reader_Error_Kind_Type;
      Expected_Line : Line_Number_Type)
     with Pre => Expected_Kind not in Cannot_Open_File | Cannot_Close_File;

   procedure Assert_Error_On_Line
     (Description   : String;
      Text          : String;
      Expected_Kind : Reader_Error_Kind_Type;
      Expected_Line : Line_Number_Type)
   is
   begin
      Write_Test_File (Text);
      Assert_Test_File_Error (Description, Expected_Kind, Expected_Line);
   end Assert_Error_On_Line;

   --  Fails the test unless the text is read with the expected numbers of
   --  aerodromes, airspace volumes and significant points.
   procedure Assert_Counts
     (Description                      : String;
      Text                             : String;
      Expected_Aerodrome_Count         :
        Aeronautical_Data.Aerodrome_Count_Type;
      Expected_Airspace_Volume_Count   :
        Aeronautical_Data.Airspace_Volume_Count_Type;
      Expected_Significant_Point_Count :
        Aeronautical_Data.Significant_Point_Count_Type);

   procedure Assert_Counts
     (Description                      : String;
      Text                             : String;
      Expected_Aerodrome_Count         :
        Aeronautical_Data.Aerodrome_Count_Type;
      Expected_Airspace_Volume_Count   :
        Aeronautical_Data.Airspace_Volume_Count_Type;
      Expected_Significant_Point_Count :
        Aeronautical_Data.Significant_Point_Count_Type)
   is
   begin
      Write_Test_File (Text);
      declare
         Result : constant Read_Result_Type := Read (Test_File_Name);
      begin
         if Result.Read_Successfully then
            Assert
              (Result.Aerodrome_Count = Expected_Aerodrome_Count,
               "wrong number of aerodromes in " & Description);
            Assert
              (Result.Airspace_Volume_Count = Expected_Airspace_Volume_Count,
               "wrong number of airspace volumes in " & Description);
            Assert
              (Result.Significant_Point_Count
               = Expected_Significant_Point_Count,
               "wrong number of significant points in " & Description);
         else
            Assert
              (False,
               "could not read " & Description & ": "
               & Reader_Error_Kind_Type'Image (Result.Error.Kind));
         end if;
      end;
   end Assert_Counts;

   --  Reads every value of a valid text: an aerodrome, a circle, a polygon
   --  and a significant point.
   procedure Test_Valid_File
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Valid_File
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Valid_Text : constant String :=
        Line ("# One aerodrome, a circle, a polygon and a point.")
        & Line ("")
        & Aerodrome_Block
        & Line ("")
        & Airspace_Block (Lateral => Circle & "   # control zone")
        & Line ("")
        & Airspace_Block
            (Name    => "CTA-W-LOWER",
             Kind    => "CTA",
             Class   => "C",
             Unit    => "ACC",
             Lateral => Box,
             Upper   => "FL 245",
             Lower   => "FL 095")
        & Line ("")
        & Significant_Point_Block;
   begin
      Assert_Counts ("valid text", Valid_Text, 1, 2, 1);
      Write_Test_File (Valid_Text);
      declare
         Result : constant Read_Result_Type := Read (Test_File_Name);
      begin
         if Result.Read_Successfully then
            declare
               Aerodrome : constant Aeronautical_Data.Aerodrome_Type :=
                 Result.Data.Aerodromes (1);
               Circular  : constant Aeronautical_Data.Airspace_Volume_Type :=
                 Result.Data.Airspace_Volumes (1);
               Polygonal : constant Aeronautical_Data.Airspace_Volume_Type :=
                 Result.Data.Airspace_Volumes (2);
               Point     : constant Aeronautical_Data.Significant_Point_Type :=
                 Result.Data.Significant_Points (1);
            begin
               Assert
                 (Aeronautical_Data.Names.To_String (Point.Name) = "CORDA",
                  "significant point name");
               Assert
                 (Aeronautical_Data.Is_Same_Point
                    (Point.Position,
                     Coordinate_Parser.Parse_Position
                       ("602000N 0250000E").Position),
                  "significant point position");
               Assert
                 (Aeronautical_Data.Names.To_String (Aerodrome.Name) = "APTW",
                  "aerodrome name");
               Assert
                 (Aeronautical_Data.Names.To_String (Circular.Name) = "CTR-W",
                  "circle name");
               Assert
                 (Aeronautical_Data.Airspace_Kind_Text (Circular.Kind)
                  = "CTR",
                  "circle kind");
               Assert
                 (Aeronautical_Data.Airspace_Class_Text (Circular.Class)
                  = "D",
                  "circle class");
               Assert
                 (Aeronautical_Data.Names.To_String (Circular.Ansp)
                  = "ANSP-WEST",
                  "circle ANSP");
               Assert
                 (Aeronautical_Data.Control_Unit_Text (Circular.Unit)
                  = "TWR",
                  "circle unit");
               Assert
                 (Circular.Lateral_Limit.Shape = Aeronautical_Data.Circle
                  and then Circular.Lateral_Limit.Radius_NM = 10,
                  "circle of 10 NM, with a comment after it");
               Assert
                 (Circular.Upper_Limit.Reference = Aeronautical_Data.Feet_Amsl
                  and then Circular.Upper_Limit.Altitude_Ft = 2_500,
                  "circle upper limit 2500 FT AMSL");
               Assert
                 (Circular.Lower_Limit.Reference = Aeronautical_Data.Surface,
                  "circle lower limit SFC");
               Assert
                 (Polygonal.Lateral_Limit.Shape = Aeronautical_Data.Polygon
                  and then Polygonal.Lateral_Limit.Corner_Count = 4,
                  "polygon with 4 corners");
               Assert
                 (Polygonal.Lower_Limit.Altitude_Ft = 9_500,
                  "polygon lower limit FL 095");
               Assert
                 (Polygonal.Upper_Limit.Altitude_Ft = 24_500,
                  "polygon upper limit FL 245");
            end;
         end if;
      end;
   end Test_Valid_File;

   --  Reads texts that are valid in less common ways: Windows line ends,
   --  no blocks at all, and a line of exactly the longest length.
   procedure Test_Other_Valid_Files
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Other_Valid_Files
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Counts
        ("Windows line ends",
         Aerodrome_Block (Line_End => CR_LF)
         & Airspace_Block (Line_End => CR_LF)
         & Significant_Point_Block (Line_End => CR_LF),
         1, 1, 1);
      Assert_Counts ("empty text", "", 0, 0, 0);
      Assert_Counts
        ("comments only",
         Line ("# Only comments.") & Line ("") & Line ("   # indented"),
         0, 0, 0);
      Assert_Counts
        ("line of 200 characters",
         Line ("#" & Repeated ("x", 199)) & Aerodrome_Block,
         1, 0, 0);
   end Test_Other_Valid_Files;

   --  Reports a file that does not exist, without a line.
   procedure Test_Missing_File
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Missing_File
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Result : constant Read_Result_Type :=
        Read ("obj/tests/no_such_file.txt");
   begin
      Assert
        (not Result.Read_Successfully
         and then Result.Error.Kind = Cannot_Open_File,
         "missing file not reported");
   end Test_Missing_File;

   --  Reports lines that break the line rules.
   procedure Test_Line_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Line_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error_On_Line
        ("line of 201 characters",
         Line ("# The next line is too long.")
         & Line ("#" & Repeated ("x", 200)),
         Line_Too_Long, 2);
      Assert_Error_On_Line
        ("tab",
         Line ("AERODROME APTW")
         & Line ("  POSITION" & Tab & "600000N 0170000E")
         & Line ("END"),
         Tab_Not_Allowed, 2);
      Assert_Error_On_Line
        ("unknown keyword",
         Line ("AERODROME APTW")
         & Line ("  LOCATION  600000N 0170000E")
         & Line ("END"),
         Unknown_Keyword, 2);
      Assert_Error_On_Line
        ("10001 lines", Repeated (Line ("#"), 10_001), Too_Many_Lines, 10_000);
   end Test_Line_Errors;

   --  Reports blocks whose statements are missing, misplaced or not ended.
   procedure Test_Block_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Block_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error_On_Line
        ("statement outside a block",
         Line ("# No block yet.") & Line ("  POSITION  600000N 0170000E"),
         Statement_Outside_Block, 2);
      Assert_Error_On_Line
        ("CLASS before TYPE",
         Line ("AIRSPACE CTR-W") & Line ("  CLASS     D") & Line ("END"),
         Statement_Out_Of_Order, 2);
      Assert_Error_On_Line
        ("aerodrome without POSITION",
         Line ("AERODROME APTW") & Line ("END"),
         Missing_Statement, 2);
      Assert_Error_On_Line
        ("next block before END",
         Line ("AERODROME APTW")
         & Line ("  POSITION  600000N 0170000E")
         & Aerodrome_Block (Name => "APTE"),
         Missing_End, 1);
      Assert_Error_On_Line
        ("end of file before END",
         Line ("# Block not closed.")
         & Line ("AERODROME APTW")
         & Line ("  POSITION  600000N 0170000E"),
         Missing_End, 2);
      Assert_Error_On_Line
        ("block longer than any block",
         Line ("AERODROME APTW")
         & Repeated (Line ("  POSITION  600000N 0170000E"), 9)
         & Line ("END"),
         Missing_End, 1);
      Assert_Error_On_Line
        ("significant point without POSITION",
         Line ("POINT CORDA") & Line ("END"),
         Missing_Statement, 2);
      Assert_Error_On_Line
        ("significant point before END of the block before it",
         Line ("AERODROME APTW")
         & Line ("  POSITION  600000N 0170000E")
         & Significant_Point_Block,
         Missing_End, 1);
   end Test_Block_Errors;

   --  Reports the first invalid value of a block on its own line.
   procedure Test_Value_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Value_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error_On_Line
        ("lower case name", Aerodrome_Block (Name => "aptw"),
         Invalid_Name, 1);
      Assert_Error_On_Line
        ("name of 25 characters", Aerodrome_Block (Name => Repeated ("A", 25)),
         Invalid_Name, 1);
      Assert_Error_On_Line
        ("ANSP with a space", Airspace_Block (Ansp => "ANSP WEST"),
         Invalid_Name, 4);
      Assert_Error_On_Line
        ("type FIR", Airspace_Block (Kind => "FIR"), Invalid_Kind, 2);
      Assert_Error_On_Line
        ("class H", Airspace_Block (Class => "H"), Invalid_Class, 3);
      Assert_Error_On_Line
        ("unit FIS", Airspace_Block (Unit => "FIS"), Invalid_Unit, 5);
      Assert_Error_On_Line
        ("hemisphere X", Aerodrome_Block (Position => "600000X 0170000E"),
         Invalid_Position, 2);
      Assert_Error_On_Line
        ("radius 0",
         Airspace_Block
           (Lateral => "CIRCLE RADIUS 0 NM CENTRED ON 600000N 0170000E"),
         Invalid_Lateral_Limit, 6);
      Assert_Error_On_Line
        ("FL 999", Airspace_Block (Upper => "FL 999"),
         Invalid_Vertical_Limit, 7);
      Assert_Error_On_Line
        ("lower above upper",
         Airspace_Block (Upper => "FL 95", Lower => "FL 245"),
         Lower_Not_Below_Upper, 8);
      Assert_Error_On_Line
        ("lower case name of a significant point",
         Significant_Point_Block (Name => "corda"),
         Invalid_Name, 1);
      Assert_Error_On_Line
        ("60 minutes in a significant point",
         Significant_Point_Block (Position => "606000N 0250000E"),
         Invalid_Position, 2);
   end Test_Value_Errors;

   --  Reports rules about the whole file: unique names and the limits on
   --  aerodromes, airspace volumes and significant points.
   procedure Test_File_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_File_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error_On_Line
        ("aerodrome and volume with one name",
         Aerodrome_Block (Name => "CTR-W") & Airspace_Block,
         Duplicate_Name, 4);
      Assert_Error_On_Line
        ("aerodrome and significant point with one name",
         Aerodrome_Block (Name => "CORDA") & Significant_Point_Block,
         Duplicate_Name, 4);
      Assert_Error_On_Line
        ("significant point and volume with one name",
         Significant_Point_Block (Name => "CTR-W") & Airspace_Block,
         Duplicate_Name, 4);
      Write_Significant_Points (11);
      Assert_Test_File_Error
        ("11 significant points", Too_Many_Significant_Points, 31);
      Write_Aerodromes (11);
      Assert_Test_File_Error ("11 aerodromes", Too_Many_Aerodromes, 31);
      Write_Airspace_Volumes (101);
      Assert_Test_File_Error
        ("101 airspace volumes", Too_Many_Airspace_Volumes, 901);
   end Test_File_Errors;

   --  Finds every kind, class and unit from its own text.
   procedure Test_Texts_Of_Values
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Texts_Of_Values
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert
        (Airspace_Kind_Texts.Value_Of ("CTA") = Aeronautical_Data.CTA,
         "CTA from its text");
      Assert
        (Airspace_Class_Texts.Value_Of ("C") = Aeronautical_Data.Class_C,
         "class C from its text");
      Assert
        (Control_Unit_Texts.Value_Of ("ACC") = Aeronautical_Data.ACC,
         "ACC from its text");
      Assert
        ((for all Kind in Aeronautical_Data.Airspace_Kind_Type =>
            Airspace_Kind_Texts.Value_Of
              (Aeronautical_Data.Airspace_Kind_Text (Kind)) = Kind),
         "every kind from its text");
      Assert
        ((for all Class in Aeronautical_Data.Airspace_Class_Type =>
            Airspace_Class_Texts.Value_Of
              (Aeronautical_Data.Airspace_Class_Text (Class)) = Class),
         "every class from its text");
      Assert
        ((for all Unit in Aeronautical_Data.Control_Unit_Type =>
            Control_Unit_Texts.Value_Of
              (Aeronautical_Data.Control_Unit_Text (Unit)) = Unit),
         "every unit from its text");
   end Test_Texts_Of_Values;

   --  Rejects texts that are not exactly the text of a value.
   procedure Test_Invalid_Texts
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Invalid_Texts
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert
        (not Airspace_Kind_Texts.Is_Valid_Text ("cta"), "lower case kind");
      Assert (not Airspace_Kind_Texts.Is_Valid_Text (""), "empty kind");
      Assert (not Airspace_Kind_Texts.Is_Valid_Text ("CTAX"), "longer kind");
      Assert
        (not Airspace_Kind_Texts.Is_Valid_Text (" CTA"), "kind with space");
      Assert
        (not Airspace_Class_Texts.Is_Valid_Text ("H"), "class after G");
      Assert
        (not Airspace_Class_Texts.Is_Valid_Text ("CLASS C"),
         "class with word");
      Assert (not Control_Unit_Texts.Is_Valid_Text ("AC"), "shorter unit");
      Assert
        (not Control_Unit_Texts.Is_Valid_Text ("CTR"), "kind given as unit");
   end Test_Invalid_Texts;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine
        (Test, Test_Texts_Of_Values'Access, "texts of values");
      Register_Routine (Test, Test_Invalid_Texts'Access, "invalid texts");
      Register_Routine (Test, Test_Valid_File'Access, "valid file");
      Register_Routine
        (Test, Test_Other_Valid_Files'Access, "other valid files");
      Register_Routine (Test, Test_Missing_File'Access, "missing file");
      Register_Routine (Test, Test_Line_Errors'Access, "line errors");
      Register_Routine (Test, Test_Block_Errors'Access, "block errors");
      Register_Routine (Test, Test_Value_Errors'Access, "value errors");
      Register_Routine (Test, Test_File_Errors'Access, "file errors");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Reader");
   end Name;

end Aip_Reader.Tests;
