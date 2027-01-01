--  Predefined routes between aerodromes, each through several significant
--  points.

with Aeronautical_Data;

package Routes with Preelaborate is

   Max_Routes_Count : constant := 2;

   --  A route from one aerodrome to another, with the points between them in
   --  the order they are flown, e.g.:
   --
   --  APTW -> ARNIK -> BELOS -> CORDA -> DUNIR -> ELKOS -> APTE
   --
   --  A direct route has no points between the aerodromes: APTW -> APTE
   type Route_Type
     (Intermediate_Point_Count :
        Aeronautical_Data.Significant_Point_Count_Type := 0)
   is record
      Name                : Aeronautical_Data.Name_Type;
      Departure           : Aeronautical_Data.Aerodrome_Type;
      Intermediate_Points :
        Aeronautical_Data.Significant_Points_Array_Type
          (1 .. Intermediate_Point_Count);
      Destination         : Aeronautical_Data.Aerodrome_Type;
   end record;

   type Route_Count_Type is range 0 .. Max_Routes_Count;
   subtype Route_Index_Type is Route_Count_Type range 1 .. Max_Routes_Count;

   type Routes_Array_Type is array (Route_Index_Type range <>) of Route_Type;

   --  Reasons why the routes could not be built.
   type Route_Error_Kind_Type is
     (Unknown_Aerodrome,
      Unknown_Point,
      Unexpected_Error);

   --  The first error in the routes, e.g. Unknown_Point with the name ARNIK
   --  if the aeronautical data has no such point.
   type Route_Error_Type
     (Kind : Route_Error_Kind_Type := Unexpected_Error)
   is record
      case Kind is
         when Unknown_Aerodrome | Unknown_Point =>
            Unknown_Name : Aeronautical_Data.Name_Type;
         when Unexpected_Error =>
            null;
      end case;
   end record;

   --  All routes, or the first error. After an error there are no routes,
   --  and the count is 0.
   type Routes_Result_Type
     (Built_Successfully : Boolean;
      Route_Count        : Route_Count_Type)
   is record
      case Built_Successfully is
         when True  => Routes : Routes_Array_Type (1 .. Route_Count);
         when False => Error  : Route_Error_Type;
      end case;
   end record
     with Dynamic_Predicate =>
       Routes_Result_Type.Built_Successfully
       or else Routes_Result_Type.Route_Count = 0;

   --  Returns the predefined routes with the positions of their aerodromes
   --  and points, or the first name that the aeronautical data does not have.
   function Build_Routes
     (Data : Aeronautical_Data.Aeronautical_Data_Type)
      return Routes_Result_Type;

end Routes;
