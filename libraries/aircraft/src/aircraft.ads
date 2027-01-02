--  Aircraft: their identification, position, flight level and time.

with Ada.Strings.Bounded;
with Aeronautical_Data;

package Aircraft with Preelaborate is

   Max_Callsign_Length : constant := 8;
   Address_Size_Bits   : constant := 24;

   Seconds_Per_Day   : constant := 86_400.0;
   --  ASTERIX represents time as a whole number of steps of 1/128 s.
   Time_Resolution_S : constant := 1.0 / 128.0;

   --  Limits of flight level in ASTERIX, in hundreds of feet: from -1,500 ft
   --  to 150,000 ft.
   Min_Flight_Level        : constant := -15.0;
   Max_Flight_Level        : constant := 1_500.0;
   --  ASTERIX represents flight level as a whole number of steps of 1/4,
   --  which is 25 ft.
   Flight_Level_Resolution : constant := 0.25;

   package Callsigns is new Ada.Strings.Bounded.Generic_Bounded_Length
     (Max => Max_Callsign_Length);

   --  A callsign such as SIM101.
   subtype Callsign_Type is Callsigns.Bounded_String
     with Dynamic_Predicate =>
       Is_Valid_Callsign (Callsigns.To_String (Callsign_Type));

   --  A 24-bit Mode S address, e.g. 16#4CA2B6#.
   type Aircraft_Address_Type is mod 2 ** Address_Size_Bits;

   --  Seconds since UTC midnight, in steps of 1/128 s.
   type Time_Of_Day_S_Type is delta Time_Resolution_S
     range 0.0 .. Seconds_Per_Day - Time_Resolution_S
     with Small => Time_Resolution_S;

   --  Pressure altitude in hundreds of feet, in steps of 25 ft.
   type Flight_Level_Type is delta Flight_Level_Resolution
     range Min_Flight_Level .. Max_Flight_Level
     with Small => Flight_Level_Resolution;

   --  Where an aircraft is at one moment.
   type Aircraft_State_Type is record
      Time_Of_Day_S : Time_Of_Day_S_Type;
      Position      : Aeronautical_Data.Position_Type;
      Flight_Level  : Flight_Level_Type;
   end record;

   --  An aircraft and its current state, e.g. SIM101 at 36000 s (10:00 UTC).
   type Aircraft_Type is record
      Address  : Aircraft_Address_Type;
      Callsign : Callsign_Type;
      State    : Aircraft_State_Type;
   end record;

   --  True if the text is a callsign made only of upper-case letters A to Z
   --  and digits, e.g. "SIM101". The empty text is not one.
   function Is_Valid_Callsign (Text : String) return Boolean is
     (Text'Length > 0
      and then (for all Symbol of Text => Symbol in 'A' .. 'Z' | '0' .. '9'));

end Aircraft;
