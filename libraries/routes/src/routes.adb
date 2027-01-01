package body Routes is

   Aerodrome_Name_Length : constant := 4;
   Point_Name_Length     : constant := 5;

   --  Name of an aerodrome as an ICAO location indicator, e.g. "APTW".
   subtype Aerodrome_Name_Type is String (1 .. Aerodrome_Name_Length);

   --  Name of a significant point as a five-letter name code, e.g. "ARNIK".
   subtype Point_Name_Type is String (1 .. Point_Name_Length);

   type Point_Names_Array_Type is
     array (Aeronautical_Data.Significant_Point_Index_Type range <>)
       of Point_Name_Type;

   --  A route described only by names, without positions.
   type Route_Description_Type
     (Intermediate_Point_Count :
        Aeronautical_Data.Significant_Point_Count_Type := 0)
   is record
      Departure           : Aerodrome_Name_Type;
      Intermediate_Points :
        Point_Names_Array_Type (1 .. Intermediate_Point_Count);
      Destination         : Aerodrome_Name_Type;
   end record;

   type Route_Descriptions_Array_Type is
     array (Route_Index_Type range <>) of Route_Description_Type;

   Route_Descriptions : constant Route_Descriptions_Array_Type :=
     [(Intermediate_Point_Count => 5,
       Departure                => "APTW",
       Intermediate_Points      =>
         ["ARNIK", "BELOS", "CORDA", "DUNIR", "ELKOS"],
       Destination              => "APTE"),
      (Intermediate_Point_Count => 5,
       Departure                => "APTE",
       Intermediate_Points      =>
         ["FASIN", "GORVA", "HALDO", "IRVEN", "JUNOS"],
       Destination              => "APTW")];

   --  True if the aeronautical data has an aerodrome with this name.
   function Has_Aerodrome
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : Aerodrome_Name_Type) return Boolean
   is (for some Aerodrome of Data.Aerodromes =>
         Aeronautical_Data.Names.To_String (Aerodrome.Name) = Name);

   --  True if the aeronautical data has a significant point with this name.
   function Has_Point
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : Point_Name_Type) return Boolean
   is (for some Point of Data.Significant_Points =>
         Aeronautical_Data.Names.To_String (Point.Name) = Name);

   --  The aerodrome with this name.
   function Get_Aerodrome_By_Name
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : Aerodrome_Name_Type) return Aeronautical_Data.Aerodrome_Type
     with Pre => Has_Aerodrome (Data, Name);

   --  The significant point with this name.
   function Get_Point_By_Name
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : Point_Name_Type) return Aeronautical_Data.Significant_Point_Type
     with Pre => Has_Point (Data, Name);

   --  True if the aeronautical data has every aerodrome of every route.
   function Has_All_Aerodromes
     (Data : Aeronautical_Data.Aeronautical_Data_Type) return Boolean
   is (for all Description of Route_Descriptions =>
         Has_Aerodrome (Data, Description.Departure)
         and then Has_Aerodrome (Data, Description.Destination));

   --  True if the aeronautical data has every significant point of every
   --  route.
   function Has_All_Points
     (Data : Aeronautical_Data.Aeronautical_Data_Type) return Boolean
   is (for all Description of Route_Descriptions =>
         (for all Index in Description.Intermediate_Points'Range =>
            Has_Point (Data, Description.Intermediate_Points (Index))));

   --  The first aerodrome name in the routes that the aeronautical data does
   --  not have.
   function First_Unknown_Aerodrome
     (Data : Aeronautical_Data.Aeronautical_Data_Type)
      return Aerodrome_Name_Type
     with Pre  => not Has_All_Aerodromes (Data),
          Post => not Has_Aerodrome (Data, First_Unknown_Aerodrome'Result);

   --  The first point name in the routes that the aeronautical data does not
   --  have.
   function First_Unknown_Point
     (Data : Aeronautical_Data.Aeronautical_Data_Type) return Point_Name_Type
     with Pre  => not Has_All_Points (Data),
          Post => not Has_Point (Data, First_Unknown_Point'Result);

   --  Name of a route, made of the names of its aerodromes, e.g.
   --  "APTW-APTE".
   function Route_Name (Description : Route_Description_Type) return String is
     (Description.Departure & "-" & Description.Destination);

   --  The described route, with the positions of its aerodromes and points.
   function To_Route
     (Data        : Aeronautical_Data.Aeronautical_Data_Type;
      Description : Route_Description_Type) return Route_Type
     with Pre => Has_All_Aerodromes (Data) and then Has_All_Points (Data);

   function Get_Aerodrome_By_Name
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : Aerodrome_Name_Type) return Aeronautical_Data.Aerodrome_Type
   is
      Found_Index : Aeronautical_Data.Aerodrome_Index_Type :=
        Data.Aerodromes'First;
   begin
      for Index in Data.Aerodromes'Range loop
         if Aeronautical_Data.Names.To_String (Data.Aerodromes (Index).Name)
           = Name
         then
            Found_Index := Index;
         end if;
      end loop;
      return Data.Aerodromes (Found_Index);
   end Get_Aerodrome_By_Name;

   function Get_Point_By_Name
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : Point_Name_Type) return Aeronautical_Data.Significant_Point_Type
   is
      Found_Index : Aeronautical_Data.Significant_Point_Index_Type :=
        Data.Significant_Points'First;
   begin
      for Index in Data.Significant_Points'Range loop
         if Aeronautical_Data.Names.To_String
              (Data.Significant_Points (Index).Name) = Name
         then
            Found_Index := Index;
         end if;
      end loop;
      return Data.Significant_Points (Found_Index);
   end Get_Point_By_Name;

   function First_Unknown_Aerodrome
     (Data : Aeronautical_Data.Aeronautical_Data_Type)
      return Aerodrome_Name_Type
   is
      Name : Aerodrome_Name_Type :=
        Route_Descriptions (Route_Descriptions'First).Departure;
   begin
      for Description of Route_Descriptions loop
         Name :=
           (if Has_Aerodrome (Data, Description.Departure)
            then Description.Destination
            else Description.Departure);
         exit when not Has_Aerodrome (Data, Name);
      end loop;
      return Name;
   end First_Unknown_Aerodrome;

   function First_Unknown_Point
     (Data : Aeronautical_Data.Aeronautical_Data_Type) return Point_Name_Type
   is
      Name : Point_Name_Type := [others => ' '];
   begin
      All_Routes :
      for Description of Route_Descriptions loop
         for Index in Description.Intermediate_Points'Range loop
            Name := Description.Intermediate_Points (Index);
            exit All_Routes when not Has_Point (Data, Name);
         end loop;
      end loop All_Routes;
      return Name;
   end First_Unknown_Point;

   function To_Route
     (Data        : Aeronautical_Data.Aeronautical_Data_Type;
      Description : Route_Description_Type) return Route_Type
   is ((Intermediate_Point_Count => Description.Intermediate_Point_Count,
        Name                     =>
          Aeronautical_Data.Names.To_Bounded_String (Route_Name (Description)),
        Departure                =>
          Get_Aerodrome_By_Name (Data, Description.Departure),
        Intermediate_Points      =>
          [for Index in Description.Intermediate_Points'Range =>
             Get_Point_By_Name
               (Data, Description.Intermediate_Points (Index))],
        Destination              =>
          Get_Aerodrome_By_Name (Data, Description.Destination)));

   function Build_Routes
     (Data : Aeronautical_Data.Aeronautical_Data_Type)
      return Routes_Result_Type
   is
      All_Aerodromes_Are_Known : constant Boolean := Has_All_Aerodromes (Data);
      All_Points_Are_Known     : constant Boolean := Has_All_Points (Data);
   begin
      return
        (if All_Aerodromes_Are_Known and then All_Points_Are_Known then
           (Built_Successfully => True,
            Route_Count        => Route_Descriptions'Length,
            Routes             =>
              [for Index in Route_Descriptions'Range =>
                 To_Route (Data, Route_Descriptions (Index))])
         elsif not All_Aerodromes_Are_Known then
           (Built_Successfully => False,
            Route_Count        => 0,
            Error              =>
              (Kind         => Unknown_Aerodrome,
               Unknown_Name =>
                 Aeronautical_Data.Names.To_Bounded_String
                   (First_Unknown_Aerodrome (Data))))
         elsif not All_Points_Are_Known then
           (Built_Successfully => False,
            Route_Count        => 0,
            Error              =>
              (Kind         => Unknown_Point,
               Unknown_Name =>
                 Aeronautical_Data.Names.To_Bounded_String
                   (First_Unknown_Point (Data))))
         else
           (Built_Successfully => False,
            Route_Count        => 0,
            Error              => (Kind => Unexpected_Error)));
   end Build_Routes;

end Routes;
