with Aeronautical_Data.Text_Utilities;

package body Routes_To_Json.Error_Messages is

   --  What is wrong with the routes, e.g. "a route needs point ARNIK, which
   --  is missing".
   function Route_Error_Text (Error : Routes.Route_Error_Type) return String is
     (case Error.Kind is
        when Routes.Unknown_Aerodrome =>
          "a route needs aerodrome "
          & Aeronautical_Data.Names.To_String (Error.Unknown_Name)
          & ", which is missing",
        when Routes.Unknown_Point     =>
          "a route needs point "
          & Aeronautical_Data.Names.To_String (Error.Unknown_Name)
          & ", which is missing",
        when Routes.Unexpected_Error  =>
          "unexpected error");

   function Reader_Message
     (File_Name : String;
      Error     : Aip_Reader.Reader_Error_Type) return String
   is (if Error.Kind in Aip_Reader.Whole_File_Error_Kind_Type then
         File_Name & ": cannot read the file"
       else
         File_Name & ":"
         & Aeronautical_Data.Text_Utilities.Whole_Number_Text
             (Natural (Error.Line_Number))
         & ": invalid airspace description");

   function Routes_Message
     (File_Name : String;
      Error     : Routes.Route_Error_Type) return String
   is (File_Name & ": " & Route_Error_Text (Error));

   function Writer_Message (File_Name : String) return String is
     (File_Name & ": cannot write the file");

end Routes_To_Json.Error_Messages;
