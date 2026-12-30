with Ada.Characters.Latin_1;
with Ada.Strings.Bounded;
with Ada.Text_IO;
with Aip_Reader.Coordinate_Parser;
with Aip_Reader.Enumeration_Texts;
with Aip_Reader.Lateral_Limit_Parser;
with Aip_Reader.Text_Utilities;
with Aip_Reader.Vertical_Limit_Parser;

package body Aip_Reader is

   package Line_Texts is new Ada.Strings.Bounded.Generic_Bounded_Length
     (Max => Max_Line_Length);

   --  A line as read from the file: one character longer than allowed shows
   --  that the line is too long.
   package Raw_Line_Texts is new Ada.Strings.Bounded.Generic_Bounded_Length
     (Max => Max_Line_Length + 1);

   Max_Block_Statements : constant := 9;

   --  Room for the longest allowed line, the carriage return of a Windows
   --  line end, and one more character that shows a line is too long:
   --    200 + 1 + 1 = 202
   Line_Buffer_Length : constant := Max_Line_Length + 2;

   type Keyword_Type is
     (Aerodrome_Keyword,
      Point_Keyword,
      Airspace_Keyword,
      Position_Keyword,
      Type_Keyword,
      Class_Keyword,
      Ansp_Keyword,
      Unit_Keyword,
      Lateral_Keyword,
      Upper_Keyword,
      Lower_Keyword,
      End_Keyword);

   --  One statement of a block, e.g. "UPPER     FL 245" on line 20:
   --  keyword Upper_Keyword, value "FL 245".
   type Statement_Type is record
      Line_Number : Line_Number_Type;
      Keyword     : Keyword_Type;
      Value       : Line_Texts.Bounded_String;
   end record;

   type Statement_Count_Type is range 0 .. Max_Block_Statements;
   subtype Statement_Index_Type is Statement_Count_Type
     range 1 .. Max_Block_Statements;

   --  The statements of one block, from its first line to its END, e.g.
   --  "AIRSPACE CTR-W" to "END".
   type Statements_Array_Type is
     array (Statement_Index_Type range <>) of Statement_Type;

   --  The keywords of a block in their required order.
   type Keywords_Array_Type is
     array (Statement_Index_Type range <>) of Keyword_Type;

   --  An aerodrome, or the first error in its block.
   type Aerodrome_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  => Aerodrome : Aeronautical_Data.Aerodrome_Type;
         when False => Error     : Reader_Error_Type;
      end case;
   end record;

   --  An airspace volume, or the first error in its block.
   type Airspace_Volume_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  =>
            Airspace_Volume : Aeronautical_Data.Airspace_Volume_Type;
         when False =>
            Error           : Reader_Error_Type;
      end case;
   end record;

   --  A significant point, or the first error in its block.
   type Significant_Point_Result_Type (Parsed_Successfully : Boolean) is record
      case Parsed_Successfully is
         when True  =>
            Significant_Point : Aeronautical_Data.Significant_Point_Type;
         when False =>
            Error             : Reader_Error_Type;
      end case;
   end record;

   type Next_Line_Status_Type is (Line_Read, File_Ended, Read_Failed);

   --  The next line of a file, or that there is none, or that it could not
   --  be read.
   type Next_Line_Type (Status : Next_Line_Status_Type) is record
      case Status is
         when Line_Read =>
            Text : Raw_Line_Texts.Bounded_String;
         when File_Ended | Read_Failed =>
            null;
      end case;
   end record;

   --  Whether reading has failed so far, and if so, its first error.
   type Reading_Outcome_Type (Has_Failed : Boolean := False) is record
      case Has_Failed is
         when False => null;
         when True  => Error : Reader_Error_Type;
      end case;
   end record;

   --  Everything known while a file is read: the statements of the block
   --  being collected, the aerodromes, airspace volumes and significant
   --  points found so far, and whether reading has failed. Only the first
   --  entries up to each count hold data.
   type Reader_State_Type is record
      Block_Statements        : Statements_Array_Type (Statement_Index_Type);
      Block_Statement_Count   : Statement_Count_Type;
      Aerodromes              :
        Aeronautical_Data.Aerodromes_Array_Type
          (Aeronautical_Data.Aerodrome_Index_Type);
      Aerodrome_Count         : Aeronautical_Data.Aerodrome_Count_Type;
      Airspace_Volumes        :
        Aeronautical_Data.Airspace_Volumes_Array_Type
          (Aeronautical_Data.Airspace_Volume_Index_Type);
      Airspace_Volume_Count   : Aeronautical_Data.Airspace_Volume_Count_Type;
      Significant_Points      :
        Aeronautical_Data.Significant_Points_Array_Type
          (Aeronautical_Data.Significant_Point_Index_Type);
      Significant_Point_Count : Aeronautical_Data.Significant_Point_Count_Type;
      Outcome                 : Reading_Outcome_Type;
   end record;

   Aerodrome_Block_Keywords : constant Keywords_Array_Type :=
     [Aerodrome_Keyword, Position_Keyword, End_Keyword];

   Airspace_Block_Keywords : constant Keywords_Array_Type :=
     [Airspace_Keyword,
      Type_Keyword,
      Class_Keyword,
      Ansp_Keyword,
      Unit_Keyword,
      Lateral_Keyword,
      Upper_Keyword,
      Lower_Keyword,
      End_Keyword];

   Significant_Point_Block_Keywords : constant Keywords_Array_Type :=
     [Point_Keyword, Position_Keyword, End_Keyword];

   --  How a keyword is written in AIP text, e.g. "UPPER".
   function Keyword_Text (Keyword : Keyword_Type) return String is
     (case Keyword is
        when Aerodrome_Keyword => "AERODROME",
        when Point_Keyword     => "POINT",
        when Airspace_Keyword  => "AIRSPACE",
        when Position_Keyword  => "POSITION",
        when Type_Keyword      => "TYPE",
        when Class_Keyword     => "CLASS",
        when Ansp_Keyword      => "ANSP",
        when Unit_Keyword      => "UNIT",
        when Lateral_Keyword   => "LATERAL",
        when Upper_Keyword     => "UPPER",
        when Lower_Keyword     => "LOWER",
        when End_Keyword       => "END");

   package Keyword_Texts is
     new Enumeration_Texts (Keyword_Type, Keyword_Text);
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

   --  True if the text is a valid name, e.g. "CTA-W-UPPER": an identifier
   --  of at most 24 characters.
   function Is_Valid_Name (Text : String) return Boolean is
     (Text'Length <= Aeronautical_Data.Max_Name_Length
      and then Aeronautical_Data.Is_Valid_Identifier (Text));

   --  True if the block ends with its only END, as every collected block
   --  does.
   function Ends_With_Its_Only_End
     (Block : Statements_Array_Type) return Boolean
   is (Block'Length > 0
      and then Block (Block'Last).Keyword = End_Keyword
      and then
        (for all Index in Block'First .. Block'Last - 1 =>
           Block (Index).Keyword /= End_Keyword));

   --  True if the block has exactly the expected keywords in their order.
   function Has_Keywords
     (Block    : Statements_Array_Type;
      Expected : Keywords_Array_Type) return Boolean
   is (Block'First = Expected'First
       and then Block'Length = Expected'Length
       and then
         (for all Index in Block'Range =>
            Block (Index).Keyword = Expected (Index)));

   --  Number of the first statement whose keyword is not the expected one,
   --  e.g. 3 for "AIRSPACE", "TYPE", "ANSP" when "CLASS" was expected.
   function First_Unexpected
     (Block    : Statements_Array_Type;
      Expected : Keywords_Array_Type) return Statement_Index_Type
     with Pre  => Block'First = Expected'First
                  and then Ends_With_Its_Only_End (Block)
                  and then not Has_Keywords (Block, Expected)
                  and then Expected (Expected'Last) = End_Keyword,
          Post => First_Unexpected'Result in Block'Range
                  and then First_Unexpected'Result in Expected'Range
                  and then Block (First_Unexpected'Result).Keyword
                             /= Expected (First_Unexpected'Result);

   --  The error of a block whose keywords are not in the expected order,
   --  e.g. Missing_Statement on the line of an early END.
   function Order_Error
     (Block    : Statements_Array_Type;
      Expected : Keywords_Array_Type) return Reader_Error_Type
     with Pre => Block'First = Expected'First
                 and then Ends_With_Its_Only_End (Block)
                 and then not Has_Keywords (Block, Expected)
                 and then Expected (Expected'Last) = End_Keyword;

   --  Number of the statement with the given keyword.
   function Index_Of
     (Block   : Statements_Array_Type;
      Keyword : Keyword_Type) return Statement_Index_Type
     with Pre  => (for some Statement of Block => Statement.Keyword = Keyword),
          Post => Block (Index_Of'Result).Keyword = Keyword;

   --  The value of the statement with the given keyword, e.g. "FL 245" for
   --  Upper_Keyword.
   function Value_Text
     (Block   : Statements_Array_Type;
      Keyword : Keyword_Type) return String
   is (Line_Texts.To_String (Block (Index_Of (Block, Keyword)).Value))
     with Pre => (for some Statement of Block => Statement.Keyword = Keyword);

   --  The line of the statement with the given keyword.
   function Line_Of
     (Block   : Statements_Array_Type;
      Keyword : Keyword_Type) return Line_Number_Type
   is (Block (Index_Of (Block, Keyword)).Line_Number)
     with Pre => (for some Statement of Block => Statement.Keyword = Keyword);

   --  Aerodrome from a block whose statements are in the right order, or
   --  the first invalid value in it.
   function To_Aerodrome
     (Block : Statements_Array_Type) return Aerodrome_Result_Type
     with Pre => Has_Keywords (Block, Aerodrome_Block_Keywords);

   --  Aerodrome from its block, from "AERODROME APTW" to "END", or the
   --  first error in the block.
   function Parse_Aerodrome_Block
     (Block : Statements_Array_Type) return Aerodrome_Result_Type
     with Pre => Block'First = Aerodrome_Block_Keywords'First
                 and then Ends_With_Its_Only_End (Block);

   --  Airspace volume from a block whose statements are in the right
   --  order, or the first invalid value in it.
   function To_Airspace_Volume
     (Block : Statements_Array_Type) return Airspace_Volume_Result_Type
     with Pre => Has_Keywords (Block, Airspace_Block_Keywords);

   --  Airspace volume from its block, from "AIRSPACE CTR-W" to "END", or
   --  the first error in the block.
   function Parse_Airspace_Block
     (Block : Statements_Array_Type) return Airspace_Volume_Result_Type
     with Pre => Block'First = Airspace_Block_Keywords'First
                 and then Ends_With_Its_Only_End (Block);

   --  Significant point from a block whose statements are in the right
   --  order, or the first invalid value in it.
   function To_Significant_Point
     (Block : Statements_Array_Type) return Significant_Point_Result_Type
     with Pre => Has_Keywords (Block, Significant_Point_Block_Keywords);

   --  Significant point from its block, from "POINT CORDA" to "END", or the
   --  first error in the block.
   function Parse_Significant_Point_Block
     (Block : Statements_Array_Type) return Significant_Point_Result_Type
     with Pre => Block'First = Significant_Point_Block_Keywords'First
                 and then Ends_With_Its_Only_End (Block);

   --  Opens the named file for reading, e.g. "data/airspace.txt", and
   --  tells whether it could be opened.
   function Open_For_Reading
     (File : in out Ada.Text_IO.File_Type;
      Name : String) return Boolean;

   --  The next line of an open file, or that the file has ended, or that it
   --  could not be read.
   function Read_Next_Line
     (File : Ada.Text_IO.File_Type) return Next_Line_Type;

   --  Closes an open file and tells whether it could be closed.
   function Close_File (File : in out Ada.Text_IO.File_Type) return Boolean;

   --  Records the first error, which ends the reading.
   procedure Fail
     (State : in out Reader_State_Type;
      Error : Reader_Error_Type)
     with Pre  => not State.Outcome.Has_Failed,
          Post => State.Outcome.Has_Failed;

   --  True if an aerodrome, airspace volume or significant point read so
   --  far has the name, e.g. "CTR-W".
   function Is_Name_Taken
     (State : Reader_State_Type;
      Name  : String) return Boolean
   is ((for some Index in 1 .. State.Aerodrome_Count =>
          Aeronautical_Data.Names.To_String (State.Aerodromes (Index).Name)
          = Name)
       or else
         (for some Index in 1 .. State.Airspace_Volume_Count =>
            Aeronautical_Data.Names.To_String
              (State.Airspace_Volumes (Index).Name)
            = Name)
       or else
         (for some Index in 1 .. State.Significant_Point_Count =>
            Aeronautical_Data.Names.To_String
              (State.Significant_Points (Index).Name)
            = Name));

   --  Adds an aerodrome whose block starts on the given line, or records
   --  why it cannot be added, e.g. Duplicate_Name.
   procedure Add_Aerodrome
     (State       : in out Reader_State_Type;
      Aerodrome   : Aeronautical_Data.Aerodrome_Type;
      Header_Line : Line_Number_Type)
     with Pre => not State.Outcome.Has_Failed;

   --  Adds an airspace volume whose block starts on the given line, or
   --  records why it cannot be added, e.g. Too_Many_Airspace_Volumes.
   procedure Add_Airspace_Volume
     (State           : in out Reader_State_Type;
      Airspace_Volume : Aeronautical_Data.Airspace_Volume_Type;
      Header_Line     : Line_Number_Type)
     with Pre => not State.Outcome.Has_Failed;

   --  Adds a significant point whose block starts on the given line, or
   --  records why it cannot be added, e.g. Duplicate_Name.
   procedure Add_Significant_Point
     (State             : in out Reader_State_Type;
      Significant_Point : Aeronautical_Data.Significant_Point_Type;
      Header_Line       : Line_Number_Type)
     with Pre => not State.Outcome.Has_Failed;

   --  Turns the collected block into an aerodrome, airspace volume or
   --  significant point and adds it, or records the first error in the
   --  block.
   procedure Finish_Block (State : in out Reader_State_Type)
     with Pre => not State.Outcome.Has_Failed
                 and then State.Block_Statement_Count > 0
                 and then Ends_With_Its_Only_End
                            (State.Block_Statements
                               (Statement_Index_Type'First
                                .. State.Block_Statement_Count));

   --  Takes one statement into the block being collected, e.g. "UPPER
   --  FL 245", or records why it does not belong there.
   procedure Process_Statement
     (State     : in out Reader_State_Type;
      Statement : Statement_Type)
     with Pre => not State.Outcome.Has_Failed;

   --  Takes one line of the file, a statement, a comment or a blank line,
   --  or records why the line is not valid, e.g. Tab_Not_Allowed.
   procedure Process_Line
     (State       : in out Reader_State_Type;
      Line        : String;
      Line_Number : Line_Number_Type)
     with Pre => not State.Outcome.Has_Failed;

   --  Records an error if the file goes on after the last allowed line,
   --  or ends inside a block, e.g. Missing_End for a block without END.
   procedure Check_End_Of_File
     (File      : Ada.Text_IO.File_Type;
      State     : in out Reader_State_Type;
      Has_Ended : Boolean)
     with Pre => not State.Outcome.Has_Failed;

   --  Reads the lines of an open file into the state, until the file ends
   --  or the first error is found.
   procedure Read_All_Lines
     (File  : Ada.Text_IO.File_Type;
      State : in out Reader_State_Type);

   --  The aerodromes, airspace volumes and significant points read, or the
   --  first error.
   function Result_Of (State : Reader_State_Type) return Read_Result_Type;

   --  Reads an open file to its end, closes it, and returns what was read.
   function Read_Open_File
     (File : in out Ada.Text_IO.File_Type) return Read_Result_Type;

   function First_Unexpected
     (Block    : Statements_Array_Type;
      Expected : Keywords_Array_Type) return Statement_Index_Type
   is
      Last_To_Compare : constant Statement_Index_Type :=
        Statement_Index_Type'Min (Block'Last, Expected'Last);
      Found_Index     : Statement_Index_Type := Last_To_Compare;
   begin
      for Index in reverse Block'First .. Last_To_Compare loop
         if Block (Index).Keyword /= Expected (Index) then
            Found_Index := Index;
         end if;
      end loop;
      return Found_Index;
   end First_Unexpected;

   function Order_Error
     (Block    : Statements_Array_Type;
      Expected : Keywords_Array_Type) return Reader_Error_Type
   is
      Unexpected : constant Statement_Type :=
        Block (First_Unexpected (Block, Expected));
   begin
      return
        (if Unexpected.Keyword = End_Keyword then
           (Kind => Missing_Statement, Line_Number => Unexpected.Line_Number)
         else
           (Kind        => Statement_Out_Of_Order,
            Line_Number => Unexpected.Line_Number));
   end Order_Error;

   function Index_Of
     (Block   : Statements_Array_Type;
      Keyword : Keyword_Type) return Statement_Index_Type
   is
      Found_Index : Statement_Index_Type := Block'First;
   begin
      for Index in Block'Range loop
         if Block (Index).Keyword = Keyword then
            Found_Index := Index;
         end if;
      end loop;
      return Found_Index;
   end Index_Of;

   function To_Aerodrome
     (Block : Statements_Array_Type) return Aerodrome_Result_Type
   is
      Name_Text : constant String := Value_Text (Block, Aerodrome_Keyword);
      Position  : constant Coordinate_Parser.Position_Result_Type :=
        Coordinate_Parser.Parse_Position
          (Value_Text (Block, Position_Keyword));

      Name_Is_Valid     : constant Boolean := Is_Valid_Name (Name_Text);
      Position_Is_Valid : constant Boolean := Position.Parsed_Successfully;
   begin
      return
        (if Name_Is_Valid and then Position_Is_Valid then
           (Parsed_Successfully => True,
            Aerodrome           =>
              (Name               =>
                 Aeronautical_Data.Names.To_Bounded_String (Name_Text),
               Reference_Position => Position.Position))
         elsif not Name_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Name,
               Line_Number => Line_Of (Block, Aerodrome_Keyword)))
         elsif not Position_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Position,
               Line_Number => Line_Of (Block, Position_Keyword)))
         else
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Unexpected_Error,
               Line_Number => Line_Of (Block, Aerodrome_Keyword))));
   end To_Aerodrome;

   function Parse_Aerodrome_Block
     (Block : Statements_Array_Type) return Aerodrome_Result_Type
   is
      Order_Is_Valid : constant Boolean :=
        Has_Keywords (Block, Aerodrome_Block_Keywords);
   begin
      return
        (if Order_Is_Valid then
           To_Aerodrome (Block)
         else
           (Parsed_Successfully => False,
            Error => Order_Error (Block, Aerodrome_Block_Keywords)));
   end Parse_Aerodrome_Block;

   function To_Airspace_Volume
     (Block : Statements_Array_Type) return Airspace_Volume_Result_Type
   is
      Name_Text  : constant String := Value_Text (Block, Airspace_Keyword);
      Kind_Text  : constant String := Value_Text (Block, Type_Keyword);
      Class_Text : constant String := Value_Text (Block, Class_Keyword);
      Ansp_Text  : constant String := Value_Text (Block, Ansp_Keyword);
      Unit_Text  : constant String := Value_Text (Block, Unit_Keyword);

      Lateral : constant Lateral_Limit_Parser.Lateral_Limit_Result_Type :=
        Lateral_Limit_Parser.Parse_Lateral_Limit
          (Value_Text (Block, Lateral_Keyword));
      Upper   : constant Vertical_Limit_Parser.Vertical_Limit_Result_Type :=
        Vertical_Limit_Parser.Parse_Vertical_Limit
          (Value_Text (Block, Upper_Keyword));
      Lower   : constant Vertical_Limit_Parser.Vertical_Limit_Result_Type :=
        Vertical_Limit_Parser.Parse_Vertical_Limit
          (Value_Text (Block, Lower_Keyword));

      Name_Is_Valid        : constant Boolean := Is_Valid_Name (Name_Text);
      Kind_Is_Valid        : constant Boolean :=
        Airspace_Kind_Texts.Is_Valid_Text (Kind_Text);
      Class_Is_Valid       : constant Boolean :=
        Airspace_Class_Texts.Is_Valid_Text (Class_Text);
      Ansp_Is_Valid        : constant Boolean := Is_Valid_Name (Ansp_Text);
      Unit_Is_Valid        : constant Boolean :=
        Control_Unit_Texts.Is_Valid_Text (Unit_Text);
      Lateral_Is_Valid     : constant Boolean := Lateral.Parsed_Successfully;
      Upper_Is_Valid       : constant Boolean := Upper.Parsed_Successfully;
      Lower_Is_Valid       : constant Boolean := Lower.Parsed_Successfully;
      Lower_Is_Below_Upper : constant Boolean :=
        Upper_Is_Valid and then Lower_Is_Valid
        and then Aeronautical_Data.Is_Below (Lower.Limit, Upper.Limit);
   begin
      return
        (if Name_Is_Valid and then Kind_Is_Valid and then Class_Is_Valid
           and then Ansp_Is_Valid and then Unit_Is_Valid
           and then Lateral_Is_Valid and then Lower_Is_Below_Upper
         then
           (Parsed_Successfully => True,
            Airspace_Volume     =>
              (Name          =>
                 Aeronautical_Data.Names.To_Bounded_String (Name_Text),
               Kind          => Airspace_Kind_Texts.Value_Of (Kind_Text),
               Class         => Airspace_Class_Texts.Value_Of (Class_Text),
               Ansp          =>
                 Aeronautical_Data.Names.To_Bounded_String (Ansp_Text),
               Unit          => Control_Unit_Texts.Value_Of (Unit_Text),
               Lateral_Limit => Lateral.Limit,
               Upper_Limit   => Upper.Limit,
               Lower_Limit   => Lower.Limit))
         elsif not Name_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Name,
               Line_Number => Line_Of (Block, Airspace_Keyword)))
         elsif not Kind_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Kind,
               Line_Number => Line_Of (Block, Type_Keyword)))
         elsif not Class_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Class,
               Line_Number => Line_Of (Block, Class_Keyword)))
         elsif not Ansp_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Name,
               Line_Number => Line_Of (Block, Ansp_Keyword)))
         elsif not Unit_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Unit,
               Line_Number => Line_Of (Block, Unit_Keyword)))
         elsif not Lateral_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Lateral_Limit,
               Line_Number => Line_Of (Block, Lateral_Keyword)))
         elsif not Upper_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Vertical_Limit,
               Line_Number => Line_Of (Block, Upper_Keyword)))
         elsif not Lower_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Vertical_Limit,
               Line_Number => Line_Of (Block, Lower_Keyword)))
         elsif not Lower_Is_Below_Upper then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Lower_Not_Below_Upper,
               Line_Number => Line_Of (Block, Lower_Keyword)))
         else
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Unexpected_Error,
               Line_Number => Line_Of (Block, Airspace_Keyword))));
   end To_Airspace_Volume;

   function Parse_Airspace_Block
     (Block : Statements_Array_Type) return Airspace_Volume_Result_Type
   is
      Order_Is_Valid : constant Boolean :=
        Has_Keywords (Block, Airspace_Block_Keywords);
   begin
      return
        (if Order_Is_Valid then
           To_Airspace_Volume (Block)
         else
           (Parsed_Successfully => False,
            Error => Order_Error (Block, Airspace_Block_Keywords)));
   end Parse_Airspace_Block;

   function To_Significant_Point
     (Block : Statements_Array_Type) return Significant_Point_Result_Type
   is
      Name_Text : constant String := Value_Text (Block, Point_Keyword);
      Position  : constant Coordinate_Parser.Position_Result_Type :=
        Coordinate_Parser.Parse_Position
          (Value_Text (Block, Position_Keyword));

      Name_Is_Valid     : constant Boolean := Is_Valid_Name (Name_Text);
      Position_Is_Valid : constant Boolean := Position.Parsed_Successfully;
   begin
      return
        (if Name_Is_Valid and then Position_Is_Valid then
           (Parsed_Successfully => True,
            Significant_Point   =>
              (Name     =>
                 Aeronautical_Data.Names.To_Bounded_String (Name_Text),
               Position => Position.Position))
         elsif not Name_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Name,
               Line_Number => Line_Of (Block, Point_Keyword)))
         elsif not Position_Is_Valid then
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Invalid_Position,
               Line_Number => Line_Of (Block, Position_Keyword)))
         else
           (Parsed_Successfully => False,
            Error               =>
              (Kind        => Unexpected_Error,
               Line_Number => Line_Of (Block, Point_Keyword))));
   end To_Significant_Point;

   function Parse_Significant_Point_Block
     (Block : Statements_Array_Type) return Significant_Point_Result_Type
   is
      Order_Is_Valid : constant Boolean :=
        Has_Keywords (Block, Significant_Point_Block_Keywords);
   begin
      return
        (if Order_Is_Valid then
           To_Significant_Point (Block)
         else
           (Parsed_Successfully => False,
            Error => Order_Error (Block, Significant_Point_Block_Keywords)));
   end Parse_Significant_Point_Block;

   function Open_For_Reading
     (File : in out Ada.Text_IO.File_Type;
      Name : String) return Boolean
   is
   begin
      Ada.Text_IO.Open (File, Ada.Text_IO.In_File, Name);
      return True;
   exception
      when Ada.Text_IO.Name_Error | Ada.Text_IO.Use_Error =>
         return False;
   end Open_For_Reading;

   function Read_Next_Line
     (File : Ada.Text_IO.File_Type) return Next_Line_Type
   is
      Buffer : String (1 .. Line_Buffer_Length);
      Last   : Natural;
   begin
      if Ada.Text_IO.End_Of_File (File) then
         return (Status => File_Ended);
      else
         Ada.Text_IO.Get_Line (File, Buffer, Last);
         declare
            Ends_With_Carriage_Return : constant Boolean :=
              Last >= Buffer'First
              and then Buffer (Last) = Ada.Characters.Latin_1.CR;
            Text_Last                 : constant Natural :=
              (if Ends_With_Carriage_Return then Last - 1 else Last);
            Kept_Last                 : constant Natural :=
              Natural'Min (Text_Last, Max_Line_Length + 1);
         begin
            return
              (Status => Line_Read,
               Text   =>
                 Raw_Line_Texts.To_Bounded_String (Buffer (1 .. Kept_Last)));
         end;
      end if;
   exception
      when Ada.Text_IO.Device_Error =>
         return (Status => Read_Failed);
   end Read_Next_Line;

   function Close_File (File : in out Ada.Text_IO.File_Type) return Boolean is
   begin
      Ada.Text_IO.Close (File);
      return True;
   exception
      when Ada.Text_IO.Device_Error =>
         return False;
   end Close_File;

   procedure Fail
     (State : in out Reader_State_Type;
      Error : Reader_Error_Type)
   is
   begin
      State.Outcome := (Has_Failed => True, Error => Error);
   end Fail;

   procedure Add_Aerodrome
     (State       : in out Reader_State_Type;
      Aerodrome   : Aeronautical_Data.Aerodrome_Type;
      Header_Line : Line_Number_Type)
   is
      Has_Room    : constant Boolean :=
        State.Aerodrome_Count < Aeronautical_Data.Max_Aerodromes_Count;
      Name_Is_New : constant Boolean :=
        not Is_Name_Taken
              (State, Aeronautical_Data.Names.To_String (Aerodrome.Name));
   begin
      if Has_Room and then Name_Is_New then
         State.Aerodrome_Count := State.Aerodrome_Count + 1;
         State.Aerodromes (State.Aerodrome_Count) := Aerodrome;
      elsif not Has_Room then
         Fail
           (State, (Kind => Too_Many_Aerodromes, Line_Number => Header_Line));
      elsif not Name_Is_New then
         Fail (State, (Kind => Duplicate_Name, Line_Number => Header_Line));
      else
         Fail (State, (Kind => Unexpected_Error, Line_Number => Header_Line));
      end if;
   end Add_Aerodrome;

   procedure Add_Airspace_Volume
     (State           : in out Reader_State_Type;
      Airspace_Volume : Aeronautical_Data.Airspace_Volume_Type;
      Header_Line     : Line_Number_Type)
   is
      Has_Room    : constant Boolean :=
        State.Airspace_Volume_Count
        < Aeronautical_Data.Max_Airspace_Volumes_Count;
      Name_Is_New : constant Boolean :=
        not Is_Name_Taken
              (State,
               Aeronautical_Data.Names.To_String (Airspace_Volume.Name));
   begin
      if Has_Room and then Name_Is_New then
         State.Airspace_Volume_Count := State.Airspace_Volume_Count + 1;
         State.Airspace_Volumes (State.Airspace_Volume_Count) :=
           Airspace_Volume;
      elsif not Has_Room then
         Fail
           (State,
            (Kind => Too_Many_Airspace_Volumes, Line_Number => Header_Line));
      elsif not Name_Is_New then
         Fail (State, (Kind => Duplicate_Name, Line_Number => Header_Line));
      else
         Fail (State, (Kind => Unexpected_Error, Line_Number => Header_Line));
      end if;
   end Add_Airspace_Volume;

   procedure Add_Significant_Point
     (State             : in out Reader_State_Type;
      Significant_Point : Aeronautical_Data.Significant_Point_Type;
      Header_Line       : Line_Number_Type)
   is
      Has_Room    : constant Boolean :=
        State.Significant_Point_Count
        < Aeronautical_Data.Max_Significant_Points_Count;
      Name_Is_New : constant Boolean :=
        not Is_Name_Taken
              (State,
               Aeronautical_Data.Names.To_String (Significant_Point.Name));
   begin
      if Has_Room and then Name_Is_New then
         State.Significant_Point_Count := State.Significant_Point_Count + 1;
         State.Significant_Points (State.Significant_Point_Count) :=
           Significant_Point;
      elsif not Has_Room then
         Fail
           (State,
            (Kind        => Too_Many_Significant_Points,
             Line_Number => Header_Line));
      elsif not Name_Is_New then
         Fail (State, (Kind => Duplicate_Name, Line_Number => Header_Line));
      else
         Fail (State, (Kind => Unexpected_Error, Line_Number => Header_Line));
      end if;
   end Add_Significant_Point;

   procedure Finish_Block (State : in out Reader_State_Type) is
      Block       : constant Statements_Array_Type :=
        State.Block_Statements
          (Statement_Index_Type'First .. State.Block_Statement_Count);
      First       : constant Statement_Type := Block (Block'First);
      Header_Line : constant Line_Number_Type := First.Line_Number;
   begin
      State.Block_Statement_Count := 0;

      if First.Keyword = Aerodrome_Keyword then
         declare
            Aerodrome : constant Aerodrome_Result_Type :=
              Parse_Aerodrome_Block (Block);
         begin
            if Aerodrome.Parsed_Successfully then
               Add_Aerodrome (State, Aerodrome.Aerodrome, Header_Line);
            else
               Fail (State, Aerodrome.Error);
            end if;
         end;
      elsif First.Keyword = Airspace_Keyword then
         declare
            Volume : constant Airspace_Volume_Result_Type :=
              Parse_Airspace_Block (Block);
         begin
            if Volume.Parsed_Successfully then
               Add_Airspace_Volume
                 (State, Volume.Airspace_Volume, Header_Line);
            else
               Fail (State, Volume.Error);
            end if;
         end;
      elsif First.Keyword = Point_Keyword then
         declare
            Point : constant Significant_Point_Result_Type :=
              Parse_Significant_Point_Block (Block);
         begin
            if Point.Parsed_Successfully then
               Add_Significant_Point
                 (State, Point.Significant_Point, Header_Line);
            else
               Fail (State, Point.Error);
            end if;
         end;
      else
         Fail (State, (Kind => Unexpected_Error, Line_Number => Header_Line));
      end if;
   end Finish_Block;

   procedure Process_Statement
     (State     : in out Reader_State_Type;
      Statement : Statement_Type)
   is
      Block_Is_Open : constant Boolean := State.Block_Statement_Count > 0;
      Block_Is_Full : constant Boolean :=
        State.Block_Statement_Count = Max_Block_Statements;
      Starts_Block  : constant Boolean :=
        Statement.Keyword
          in Aerodrome_Keyword | Airspace_Keyword | Point_Keyword;
   begin
      if not Block_Is_Open and then Starts_Block then
         State.Block_Statements (Statement_Index_Type'First) := Statement;
         State.Block_Statement_Count := Statement_Index_Type'First;
      elsif not Block_Is_Open then
         Fail
           (State,
            (Kind        => Statement_Outside_Block,
             Line_Number => Statement.Line_Number));
      elsif Starts_Block or else Block_Is_Full then
         Fail
           (State,
            (Kind        => Missing_End,
             Line_Number =>
               State.Block_Statements (Statement_Index_Type'First)
                 .Line_Number));
      else
         State.Block_Statement_Count := State.Block_Statement_Count + 1;
         State.Block_Statements (State.Block_Statement_Count) := Statement;
         if Statement.Keyword = End_Keyword then
            Finish_Block (State);
         end if;
      end if;
   end Process_Statement;

   procedure Process_Line
     (State       : in out Reader_State_Type;
      Line        : String;
      Line_Number : Line_Number_Type)
   is
      Content      : constant String := Text_Utilities.Content_Of (Line);
      Keyword_Text : constant String := Text_Utilities.Keyword_Of (Content);
   begin
      if Line'Length > Max_Line_Length then
         Fail (State, (Kind => Line_Too_Long, Line_Number => Line_Number));
      elsif Text_Utilities.Has_Tab (Line) then
         Fail (State, (Kind => Tab_Not_Allowed, Line_Number => Line_Number));
      elsif Content'Length = 0 then
         null;
      elsif not Keyword_Texts.Is_Valid_Text (Keyword_Text) then
         Fail (State, (Kind => Unknown_Keyword, Line_Number => Line_Number));
      else
         Process_Statement
           (State,
            (Line_Number => Line_Number,
             Keyword     => Keyword_Texts.Value_Of (Keyword_Text),
             Value       =>
               Line_Texts.To_Bounded_String
                 (Text_Utilities.Value_Of (Content))));
      end if;
   end Process_Line;

   procedure Check_End_Of_File
     (File      : Ada.Text_IO.File_Type;
      State     : in out Reader_State_Type;
      Has_Ended : Boolean)
   is
      Last_Allowed_Line : constant Line_Number_Type := Line_Number_Type'Last;
      Block_Is_Open     : constant Boolean := State.Block_Statement_Count > 0;
   begin
      if not Has_Ended then
         declare
            Line_After_Limit : constant Next_Line_Type :=
              Read_Next_Line (File);
         begin
            if Line_After_Limit.Status = Line_Read then
               Fail
                 (State,
                  (Kind => Too_Many_Lines, Line_Number => Last_Allowed_Line));
            elsif Line_After_Limit.Status = Read_Failed then
               Fail
                 (State,
                  (Kind        => Cannot_Read_File,
                   Line_Number => Last_Allowed_Line));
            end if;
         end;
      end if;

      if not State.Outcome.Has_Failed and then Block_Is_Open then
         Fail
           (State,
            (Kind        => Missing_End,
             Line_Number =>
               State.Block_Statements (Statement_Index_Type'First)
                 .Line_Number));
      end if;
   end Check_End_Of_File;

   procedure Read_All_Lines
     (File  : Ada.Text_IO.File_Type;
      State : in out Reader_State_Type)
   is
      Has_Ended : Boolean := False;
   begin
      for Line_Number in Line_Number_Type loop
         exit when Has_Ended or else State.Outcome.Has_Failed;
         declare
            Next_Line : constant Next_Line_Type := Read_Next_Line (File);
         begin
            case Next_Line.Status is
               when Line_Read =>
                  Process_Line
                    (State,
                     Raw_Line_Texts.To_String (Next_Line.Text),
                     Line_Number);
               when File_Ended =>
                  Has_Ended := True;
               when Read_Failed =>
                  Fail
                    (State,
                     (Kind        => Cannot_Read_File,
                      Line_Number => Line_Number));
            end case;
         end;
      end loop;

      if not State.Outcome.Has_Failed then
         Check_End_Of_File (File, State, Has_Ended);
      end if;
   end Read_All_Lines;

   function Result_Of (State : Reader_State_Type) return Read_Result_Type is
     (if not State.Outcome.Has_Failed then
        (Read_Successfully       => True,
         Aerodrome_Count         => State.Aerodrome_Count,
         Airspace_Volume_Count   => State.Airspace_Volume_Count,
         Significant_Point_Count => State.Significant_Point_Count,
         Data                    =>
           (Aerodrome_Count         => State.Aerodrome_Count,
            Airspace_Volume_Count   => State.Airspace_Volume_Count,
            Significant_Point_Count => State.Significant_Point_Count,
            Aerodromes              =>
              State.Aerodromes (1 .. State.Aerodrome_Count),
            Airspace_Volumes        =>
              State.Airspace_Volumes (1 .. State.Airspace_Volume_Count),
            Significant_Points      =>
              State.Significant_Points (1 .. State.Significant_Point_Count)))
      else
        (Read_Successfully       => False,
         Aerodrome_Count         => 0,
         Airspace_Volume_Count   => 0,
         Significant_Point_Count => 0,
         Error                   => State.Outcome.Error));

   function Read_Open_File
     (File : in out Ada.Text_IO.File_Type) return Read_Result_Type
   is
      State : Reader_State_Type :=
        (Block_Statements        => <>,
         Block_Statement_Count   => 0,
         Aerodromes              => <>,
         Aerodrome_Count         => 0,
         Airspace_Volumes        => <>,
         Airspace_Volume_Count   => 0,
         Significant_Points      => <>,
         Significant_Point_Count => 0,
         Outcome                 => (Has_Failed => False));
   begin
      Read_All_Lines (File, State);
      if not Close_File (File) and then not State.Outcome.Has_Failed then
         Fail (State, (Kind => Cannot_Close_File));
      end if;
      return Result_Of (State);
   end Read_Open_File;

   function Read (File_Name : String) return Read_Result_Type is
      File   : Ada.Text_IO.File_Type;
      Opened : constant Boolean := Open_For_Reading (File, File_Name);
   begin
      return
        (if Opened then
           Read_Open_File (File)
         else
           (Read_Successfully       => False,
            Aerodrome_Count         => 0,
            Airspace_Volume_Count   => 0,
            Significant_Point_Count => 0,
            Error                   => (Kind => Cannot_Open_File)));
   end Read;

end Aip_Reader;
