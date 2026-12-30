with Aeronautical_Data.Text_Utilities;

package body Aip_To_Json.Error_Messages is

   --  A whole number as text, e.g. "24".
   function Number_Text (Value : Natural) return String is
     (Aeronautical_Data.Text_Utilities.Whole_Number_Text (Value));

   --  What is wrong in a description file, e.g. "invalid position".
   function Reader_Error_Text
     (Kind : Aip_Reader.Reader_Error_Kind_Type) return String
   is (case Kind is
         when Aip_Reader.Cannot_Open_File            =>
           "cannot open the file",
         when Aip_Reader.Cannot_Read_File            =>
           "cannot read the file",
         when Aip_Reader.Cannot_Close_File           =>
           "cannot close the file",
         when Aip_Reader.Too_Many_Lines              =>
           "more than " & Number_Text (Aip_Reader.Max_Line_Count) & " lines",
         when Aip_Reader.Line_Too_Long               =>
           "line longer than " & Number_Text (Aip_Reader.Max_Line_Length)
           & " characters",
         when Aip_Reader.Tab_Not_Allowed             =>
           "tab character, use spaces instead",
         when Aip_Reader.Unknown_Keyword             =>
           "unknown keyword",
         when Aip_Reader.Statement_Outside_Block     =>
           "statement outside a block",
         when Aip_Reader.Statement_Out_Of_Order      =>
           "statement out of order",
         when Aip_Reader.Missing_Statement           =>
           "statement missing before END",
         when Aip_Reader.Missing_End                 =>
           "block without END",
         when Aip_Reader.Invalid_Name                =>
           "invalid name, use 1 to "
           & Number_Text (Aeronautical_Data.Max_Name_Length)
           & " of A to Z, 0 to 9 and -",
         when Aip_Reader.Duplicate_Name              =>
           "name used before",
         when Aip_Reader.Invalid_Kind                =>
           "invalid airspace type",
         when Aip_Reader.Invalid_Class               =>
           "invalid airspace class",
         when Aip_Reader.Invalid_Unit                =>
           "invalid control unit",
         when Aip_Reader.Invalid_Position            =>
           "invalid position",
         when Aip_Reader.Invalid_Lateral_Limit       =>
           "invalid lateral limit",
         when Aip_Reader.Invalid_Vertical_Limit      =>
           "invalid vertical limit",
         when Aip_Reader.Lower_Not_Below_Upper       =>
           "lower limit not below upper limit",
         when Aip_Reader.Too_Many_Aerodromes         =>
           "more than "
           & Number_Text (Aeronautical_Data.Max_Aerodromes_Count)
           & " aerodromes",
         when Aip_Reader.Too_Many_Airspace_Volumes   =>
           "more than "
           & Number_Text (Aeronautical_Data.Max_Airspace_Volumes_Count)
           & " airspace volumes",
         when Aip_Reader.Too_Many_Significant_Points =>
           "more than "
           & Number_Text (Aeronautical_Data.Max_Significant_Points_Count)
           & " significant points",
         when Aip_Reader.Unexpected_Error            =>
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
      Error     : Aip_Reader.Reader_Error_Type) return String
   is (if Error.Kind in Aip_Reader.Whole_File_Error_Kind_Type then
         File_Name & ": " & Reader_Error_Text (Error.Kind)
       else
         File_Name & ":" & Number_Text (Natural (Error.Line_Number)) & ": "
         & Reader_Error_Text (Error.Kind));

   function Writer_Message
     (File_Name : String;
      Error     : Json_Writer.Writer_Error_Type) return String
   is (File_Name & ": " & Writer_Error_Text (Error));

end Aip_To_Json.Error_Messages;
