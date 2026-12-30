with Aip_To_Json.Aeronautical_Data;
with Aip_To_Json.Text_Utilities;

package body Aip_To_Json.Error_Messages is

   --  A whole number as text, e.g. "24".
   function Number_Text (Value : Natural) return String is
     (Text_Utilities.Whole_Number_Text (Value));

   --  What is wrong in a description file, e.g. "invalid position".
   function Reader_Error_Text
     (Kind : Reader.Reader_Error_Kind_Type) return String
   is (case Kind is
         when Reader.Cannot_Open_File            =>
           "cannot open the file",
         when Reader.Cannot_Read_File            =>
           "cannot read the file",
         when Reader.Cannot_Close_File           =>
           "cannot close the file",
         when Reader.Too_Many_Lines              =>
           "more than " & Number_Text (Reader.Max_Line_Count) & " lines",
         when Reader.Line_Too_Long               =>
           "line longer than " & Number_Text (Reader.Max_Line_Length)
           & " characters",
         when Reader.Tab_Not_Allowed             =>
           "tab character, use spaces instead",
         when Reader.Unknown_Keyword             =>
           "unknown keyword",
         when Reader.Statement_Outside_Block     =>
           "statement outside a block",
         when Reader.Statement_Out_Of_Order      =>
           "statement out of order",
         when Reader.Missing_Statement           =>
           "statement missing before END",
         when Reader.Missing_End                 =>
           "block without END",
         when Reader.Invalid_Name                =>
           "invalid name, use 1 to "
           & Number_Text (Aeronautical_Data.Max_Name_Length)
           & " of A to Z, 0 to 9 and -",
         when Reader.Duplicate_Name              =>
           "name used before",
         when Reader.Invalid_Kind                =>
           "invalid airspace type",
         when Reader.Invalid_Class               =>
           "invalid airspace class",
         when Reader.Invalid_Unit                =>
           "invalid control unit",
         when Reader.Invalid_Position            =>
           "invalid position",
         when Reader.Invalid_Lateral_Limit       =>
           "invalid lateral limit",
         when Reader.Invalid_Vertical_Limit      =>
           "invalid vertical limit",
         when Reader.Lower_Not_Below_Upper       =>
           "lower limit not below upper limit",
         when Reader.Too_Many_Aerodromes         =>
           "more than "
           & Number_Text (Aeronautical_Data.Max_Aerodromes_Count)
           & " aerodromes",
         when Reader.Too_Many_Airspace_Volumes   =>
           "more than "
           & Number_Text (Aeronautical_Data.Max_Airspace_Volumes_Count)
           & " airspace volumes",
         when Reader.Too_Many_Significant_Points =>
           "more than "
           & Number_Text (Aeronautical_Data.Max_Significant_Points_Count)
           & " significant points",
         when Reader.Unexpected_Error            =>
           "unexpected error");

   --  What went wrong in writing a JSON file, e.g. "cannot create the
   --  file".
   function Writer_Error_Text
     (Error : Json_Writer.Writer_Error_Type) return String
   is (case Error is
         when Json_Writer.Cannot_Create_File  => "cannot create the file",
         when Json_Writer.Cannot_Write_File   => "cannot write the file",
         when Json_Writer.Cannot_Replace_File => "cannot replace the file",
         when Json_Writer.Unexpected_Error    => "unexpected error");

   function Reader_Message
     (File_Name : String;
      Error     : Reader.Reader_Error_Type) return String
   is (if Error.Kind in Reader.Whole_File_Error_Kind_Type then
         File_Name & ": " & Reader_Error_Text (Error.Kind)
       else
         File_Name & ":" & Number_Text (Natural (Error.Line_Number)) & ": "
         & Reader_Error_Text (Error.Kind));

   function Writer_Message
     (File_Name : String;
      Error     : Json_Writer.Writer_Error_Type) return String
   is (File_Name & ": " & Writer_Error_Text (Error));

end Aip_To_Json.Error_Messages;
