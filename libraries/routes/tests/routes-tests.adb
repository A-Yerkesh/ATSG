with AUnit.Assertions; use AUnit.Assertions;

package body Routes.Tests is

   use type Aeronautical_Data.Degrees_Type;
   use type Aeronautical_Data.Names.Bounded_String;

   --  Largest difference between two angles that count as equal.
   Tolerance_Deg : constant := 0.000_001;

   --  A name from its text, e.g. ARNIK.
   function Name_Of (Text : String) return Aeronautical_Data.Name_Type is
     (Aeronautical_Data.Names.To_Bounded_String (Text));

   --  An aerodrome from its name, latitude and longitude.
   function Aerodrome_Of
     (Name          : String;
      Latitude_Deg  : Aeronautical_Data.Degrees_Type;
      Longitude_Deg : Aeronautical_Data.Degrees_Type)
      return Aeronautical_Data.Aerodrome_Type
   is ((Name               => Name_Of (Name),
        Reference_Position => (Latitude_Deg, Longitude_Deg)));

   --  A significant point from its name, latitude and longitude.
   function Point_Of
     (Name          : String;
      Latitude_Deg  : Aeronautical_Data.Degrees_Type;
      Longitude_Deg : Aeronautical_Data.Degrees_Type)
      return Aeronautical_Data.Significant_Point_Type
   is ((Name     => Name_Of (Name),
        Position => (Latitude_Deg, Longitude_Deg)));

   --  Every aerodrome and point of the routes, each at a different position.
   --  They are not in the order they are flown.
   Complete_Data : constant Aeronautical_Data.Aeronautical_Data_Type :=
     (Aerodrome_Count         => 2,
      Airspace_Volume_Count   => 0,
      Significant_Point_Count => 10,
      Aerodromes              =>
        [Aerodrome_Of ("APTE", 60.0, 33.0),
         Aerodrome_Of ("APTW", 60.0, 17.0)],
      Airspace_Volumes        => [],
      Significant_Points      =>
        [Point_Of ("JUNOS", 59.5, 19.0),
         Point_Of ("CORDA", 60.5, 25.0),
         Point_Of ("GORVA", 59.5, 28.0),
         Point_Of ("ARNIK", 60.5, 19.0),
         Point_Of ("HALDO", 59.5, 25.0),
         Point_Of ("ELKOS", 60.5, 31.0),
         Point_Of ("IRVEN", 59.5, 22.0),
         Point_Of ("BELOS", 60.5, 22.0),
         Point_Of ("FASIN", 59.5, 31.0),
         Point_Of ("DUNIR", 60.5, 28.0)]);

   --  No aerodromes, no airspace volumes and no significant points.
   Empty_Data : constant Aeronautical_Data.Aeronautical_Data_Type :=
     (Aerodrome_Count         => 0,
      Airspace_Volume_Count   => 0,
      Significant_Point_Count => 0,
      Aerodromes              => [],
      Airspace_Volumes        => [],
      Significant_Points      => []);

   --  The data with one aerodrome or point missing: the one with this name
   --  is called UNUSED instead.
   function Without_Name
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : String) return Aeronautical_Data.Aeronautical_Data_Type;

   function Without_Name
     (Data : Aeronautical_Data.Aeronautical_Data_Type;
      Name : String) return Aeronautical_Data.Aeronautical_Data_Type
   is
      Changed_Data : Aeronautical_Data.Aeronautical_Data_Type := Data;
   begin
      for Aerodrome of Changed_Data.Aerodromes loop
         if Aerodrome.Name = Name then
            Aerodrome.Name := Name_Of ("UNUSED");
         end if;
      end loop;
      for Point of Changed_Data.Significant_Points loop
         if Point.Name = Name then
            Point.Name := Name_Of ("UNUSED");
         end if;
      end loop;
      return Changed_Data;
   end Without_Name;

   --  Fails the test unless the position is the expected one.
   procedure Assert_Position
     (Actual   : Aeronautical_Data.Position_Type;
      Expected : Aeronautical_Data.Position_Type;
      Name     : Aeronautical_Data.Name_Type);

   procedure Assert_Position
     (Actual   : Aeronautical_Data.Position_Type;
      Expected : Aeronautical_Data.Position_Type;
      Name     : Aeronautical_Data.Name_Type) is
   begin
      Assert
        (abs (Actual.Latitude_Deg - Expected.Latitude_Deg) < Tolerance_Deg
         and then
           abs (Actual.Longitude_Deg - Expected.Longitude_Deg)
             < Tolerance_Deg,
         "wrong position of " & Aeronautical_Data.Names.To_String (Name));
   end Assert_Position;

   --  Fails the test unless the aerodrome is the expected one.
   procedure Assert_Aerodrome
     (Actual, Expected : Aeronautical_Data.Aerodrome_Type);

   procedure Assert_Aerodrome
     (Actual, Expected : Aeronautical_Data.Aerodrome_Type) is
   begin
      Assert
        (Actual.Name = Expected.Name,
         "got aerodrome " & Aeronautical_Data.Names.To_String (Actual.Name)
         & ", expected "
         & Aeronautical_Data.Names.To_String (Expected.Name));
      Assert_Position
        (Actual.Reference_Position,
         Expected.Reference_Position,
         Expected.Name);
   end Assert_Aerodrome;

   --  Fails the test unless the intermediate points of the route are the
   --  expected ones, in the same order.
   procedure Assert_Intermediate_Points
     (Route    : Route_Type;
      Expected : Aeronautical_Data.Significant_Points_Array_Type);

   procedure Assert_Intermediate_Points
     (Route    : Route_Type;
      Expected : Aeronautical_Data.Significant_Points_Array_Type) is
   begin
      Assert
        (Route.Intermediate_Points'Length = Expected'Length,
         "wrong number of points");
      for Index in Expected'Range loop
         Assert
           (Route.Intermediate_Points (Index).Name = Expected (Index).Name,
            "got point "
            & Aeronautical_Data.Names.To_String
                (Route.Intermediate_Points (Index).Name)
            & ", expected "
            & Aeronautical_Data.Names.To_String (Expected (Index).Name));
         Assert_Position
           (Route.Intermediate_Points (Index).Position,
            Expected (Index).Position,
            Expected (Index).Name);
      end loop;
   end Assert_Intermediate_Points;

   --  Fails the test unless building the routes from the data fails with
   --  the expected error and name.
   procedure Assert_Unknown_Name
     (Data          : Aeronautical_Data.Aeronautical_Data_Type;
      Expected_Kind : Route_Error_Kind_Type;
      Expected_Name : String);

   procedure Assert_Unknown_Name
     (Data          : Aeronautical_Data.Aeronautical_Data_Type;
      Expected_Kind : Route_Error_Kind_Type;
      Expected_Name : String)
   is
      Building : constant Routes_Result_Type := Build_Routes (Data);
   begin
      Assert
        (not Building.Built_Successfully,
         "missing " & Expected_Name & " not reported");
      Assert
        (Building.Error.Kind = Expected_Kind,
         "got error " & Building.Error.Kind'Image & ", expected "
         & Expected_Kind'Image);
      Assert
        (Building.Error.Unknown_Name = Expected_Name,
         "got name "
         & Aeronautical_Data.Names.To_String (Building.Error.Unknown_Name)
         & ", expected " & Expected_Name);
   end Assert_Unknown_Name;

   --  Builds exactly two routes from complete data.
   procedure Test_Route_Count
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Route_Count
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Building : constant Routes_Result_Type := Build_Routes (Complete_Data);
   begin
      Assert (Building.Built_Successfully, "routes not built");
      Assert (Building.Route_Count = 2, "wrong number of routes");
   end Test_Route_Count;

   --  Builds the northern route from west to east, in flying order.
   procedure Test_Eastbound_Route
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Eastbound_Route
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Route : constant Route_Type := Build_Routes (Complete_Data).Routes (1);
   begin
      Assert (Route.Name = "APTW-APTE", "wrong route name");
      Assert_Aerodrome (Route.Departure, Aerodrome_Of ("APTW", 60.0, 17.0));
      Assert_Intermediate_Points
        (Route,
         [Point_Of ("ARNIK", 60.5, 19.0),
          Point_Of ("BELOS", 60.5, 22.0),
          Point_Of ("CORDA", 60.5, 25.0),
          Point_Of ("DUNIR", 60.5, 28.0),
          Point_Of ("ELKOS", 60.5, 31.0)]);
      Assert_Aerodrome (Route.Destination, Aerodrome_Of ("APTE", 60.0, 33.0));
   end Test_Eastbound_Route;

   --  Builds the southern route from east to west, in flying order.
   procedure Test_Westbound_Route
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Westbound_Route
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Route : constant Route_Type := Build_Routes (Complete_Data).Routes (2);
   begin
      Assert (Route.Name = "APTE-APTW", "wrong route name");
      Assert_Aerodrome (Route.Departure, Aerodrome_Of ("APTE", 60.0, 33.0));
      Assert_Intermediate_Points
        (Route,
         [Point_Of ("FASIN", 59.5, 31.0),
          Point_Of ("GORVA", 59.5, 28.0),
          Point_Of ("HALDO", 59.5, 25.0),
          Point_Of ("IRVEN", 59.5, 22.0),
          Point_Of ("JUNOS", 59.5, 19.0)]);
      Assert_Aerodrome (Route.Destination, Aerodrome_Of ("APTW", 60.0, 17.0));
   end Test_Westbound_Route;

   --  Reports a missing aerodrome, whether a route starts or ends there.
   procedure Test_Unknown_Aerodrome
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Unknown_Aerodrome
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Unknown_Name
        (Without_Name (Complete_Data, "APTW"), Unknown_Aerodrome, "APTW");
      Assert_Unknown_Name
        (Without_Name (Complete_Data, "APTE"), Unknown_Aerodrome, "APTE");
   end Test_Unknown_Aerodrome;

   --  Reports a missing point, also the very first and the very last one.
   procedure Test_Unknown_Point
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Unknown_Point
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Unknown_Name
        (Without_Name (Complete_Data, "ARNIK"), Unknown_Point, "ARNIK");
      Assert_Unknown_Name
        (Without_Name (Complete_Data, "HALDO"), Unknown_Point, "HALDO");
      Assert_Unknown_Name
        (Without_Name (Complete_Data, "JUNOS"), Unknown_Point, "JUNOS");
   end Test_Unknown_Point;

   --  Reports the first of several missing names, and an aerodrome before a
   --  point.
   procedure Test_First_Unknown_Name
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_First_Unknown_Name
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
      Without_Two_Points : constant Aeronautical_Data.Aeronautical_Data_Type :=
        Without_Name (Without_Name (Complete_Data, "GORVA"), "BELOS");
   begin
      Assert_Unknown_Name (Without_Two_Points, Unknown_Point, "BELOS");
      Assert_Unknown_Name
        (Without_Name (Without_Two_Points, "APTE"),
         Unknown_Aerodrome,
         "APTE");
   end Test_First_Unknown_Name;

   --  Reports the first aerodrome when there is no data at all.
   procedure Test_Empty_Data
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Empty_Data
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Unknown_Name (Empty_Data, Unknown_Aerodrome, "APTW");
   end Test_Empty_Data;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Route_Count'Access, "route count");
      Register_Routine (Test, Test_Eastbound_Route'Access, "eastbound route");
      Register_Routine (Test, Test_Westbound_Route'Access, "westbound route");
      Register_Routine
        (Test, Test_Unknown_Aerodrome'Access, "unknown aerodrome");
      Register_Routine (Test, Test_Unknown_Point'Access, "unknown point");
      Register_Routine
        (Test, Test_First_Unknown_Name'Access, "first unknown name");
      Register_Routine (Test, Test_Empty_Data'Access, "empty data");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Routes");
   end Name;

end Routes.Tests;
