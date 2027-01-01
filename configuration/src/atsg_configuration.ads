--  Configuration items of ATSG: versions and values that its modules and
--  libraries must agree on. Versions of the compiler and the Ada libraries
--  are in toolchain/alire.toml.

package Atsg_Configuration with Pure is

   --  Exit codes of every module: a problem with its input, output or
   --  command line, and an internal error, which is a bug in the module.
   Problem_Exit_Code        : constant := 1;
   Internal_Error_Exit_Code : constant := 2;

   --  Format of the aircraft data sent from the simulator to the gateway:
   --  ASTERIX category 021, edition 2.6.
   Asterix_Category         : constant := 21;
   Asterix_Category_Edition : constant String := "2.6";

   --  ADS-B equipment, identical on all simulated aircraft: version 2, which
   --  is the standard ED-102A / DO-260B, over 1090 MHz Extended Squitter,
   --  which has the code 2 in ASTERIX.
   Ads_B_Version         : constant := 2;
   Ads_B_Link_Technology : constant := 2;

   --  Quality of the position reported by all simulated aircraft. These are
   --  the highest levels, because the simulator knows the exact position.
   Navigation_Integrity_Category          : constant := 11;
   Navigation_Accuracy_Category_Position  : constant := 11;
   Source_Integrity_Level                 : constant := 3;
   Barometric_Altitude_Integrity_Category : constant := 1;

end Atsg_Configuration;
