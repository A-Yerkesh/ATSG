with AUnit.Assertions; use AUnit.Assertions;

package body Aip_To_Json.Lateral_Limits.Tests is

   Corner_Separator : constant String := " - ";

   --  Position read from a text that is known to be valid.
   function Position_Of (Text : String) return Coordinates.Position_Type is
     (Coordinates.Parse_Position (Text).Position);

   --  The two decimal digits of a number below 100, e.g. "07" for 7.
   function Two_Digits (Value : Natural) return String is
     [Character'Val (Character'Pos ('0') + Value / 10),
      Character'Val (Character'Pos ('0') + Value mod 10)];

   --  Text of a polygon with the given number of corners, all different,
   --  e.g. "600100N 0170000E - 600200N 0170000E - 600300N 0170000E" for 3.
   function Polygon_With_Corners (Count : Positive) return String;

   function Polygon_With_Corners (Count : Positive) return String is
      Corner_Length : constant Positive := String'("600100N 0170000E")'Length;
      Step          : constant Positive :=
        Corner_Length + Corner_Separator'Length;
      Text          : String (1 .. Count * Step - Corner_Separator'Length) :=
        [others => ' '];
   begin
      for Number in 1 .. Count loop
         declare
            First : constant Positive := (Number - 1) * Step + 1;
         begin
            Text (First .. First + Corner_Length - 1) :=
              "60" & Two_Digits (Number) & "00N 0170000E";
            if Number < Count then
               Text
                 (First + Corner_Length
                  .. First + Corner_Length + Corner_Separator'Length - 1) :=
                 Corner_Separator;
            end if;
         end;
      end loop;
      return Text;
   end Polygon_With_Corners;

   --  Fails the test unless the text is read as the expected circle.
   procedure Assert_Circle
     (Text               : String;
      Expected_Centre    : String;
      Expected_Radius_NM : Radius_NM_Type);

   procedure Assert_Circle
     (Text               : String;
      Expected_Centre    : String;
      Expected_Radius_NM : Radius_NM_Type)
   is
      Boundary : constant Lateral_Limit_Result_Type :=
        Parse_Lateral_Limit (Text);
   begin
      if Boundary.Parsed_Successfully
        and then Boundary.Limit.Shape = Circle
      then
         Assert
           (Coordinates.Is_Same_Point
              (Boundary.Limit.Centre, Position_Of (Expected_Centre)),
            "wrong centre for " & Text);
         Assert
           (Boundary.Limit.Radius_NM = Expected_Radius_NM,
            "wrong radius for " & Text & ": got"
            & Radius_NM_Type'Image (Boundary.Limit.Radius_NM));
      elsif Boundary.Parsed_Successfully then
         Assert (False, "not read as a circle: " & Text);
      else
         Assert
           (False,
            "could not read " & Text & ": "
            & Lateral_Limit_Error_Type'Image (Boundary.Error));
      end if;
   end Assert_Circle;

   --  Fails the test unless the text is read as a polygon with the expected
   --  number of corners, first corner and last corner.
   procedure Assert_Polygon
     (Text                  : String;
      Expected_Corner_Count : Corner_Count_Type;
      Expected_First_Corner : String;
      Expected_Last_Corner  : String);

   procedure Assert_Polygon
     (Text                  : String;
      Expected_Corner_Count : Corner_Count_Type;
      Expected_First_Corner : String;
      Expected_Last_Corner  : String)
   is
      Boundary : constant Lateral_Limit_Result_Type :=
        Parse_Lateral_Limit (Text);
   begin
      if Boundary.Parsed_Successfully
        and then Boundary.Limit.Shape = Polygon
        and then Boundary.Limit.Corner_Count = Expected_Corner_Count
      then
         Assert
           (Coordinates.Is_Same_Point
              (Boundary.Limit.Corners (Boundary.Limit.Corners'First),
               Position_Of (Expected_First_Corner)),
            "wrong first corner for " & Text);
         Assert
           (Coordinates.Is_Same_Point
              (Boundary.Limit.Corners (Boundary.Limit.Corners'Last),
               Position_Of (Expected_Last_Corner)),
            "wrong last corner for " & Text);
      elsif Boundary.Parsed_Successfully then
         Assert
           (False,
            "not read as a polygon with"
            & Corner_Count_Type'Image (Expected_Corner_Count)
            & " corners: " & Text);
      else
         Assert
           (False,
            "could not read " & Text & ": "
            & Lateral_Limit_Error_Type'Image (Boundary.Error));
      end if;
   end Assert_Polygon;

   --  Fails the test unless reading the text fails for the expected reason.
   procedure Assert_Error
     (Text           : String;
      Expected_Error : Lateral_Limit_Error_Type);

   procedure Assert_Error
     (Text           : String;
      Expected_Error : Lateral_Limit_Error_Type)
   is
      Boundary : constant Lateral_Limit_Result_Type :=
        Parse_Lateral_Limit (Text);
   begin
      if Boundary.Parsed_Successfully then
         Assert (False, "read invalid text " & Text);
      else
         Assert
           (Boundary.Error = Expected_Error,
            "wrong error for " & Text & ": got "
            & Lateral_Limit_Error_Type'Image (Boundary.Error)
            & ", expected "
            & Lateral_Limit_Error_Type'Image (Expected_Error));
      end if;
   end Assert_Error;

   --  Reads circles, with leading zeros in the radius and the smallest and
   --  largest radius.
   procedure Test_Circle (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Circle (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert_Circle
        ("CIRCLE RADIUS 10 NM CENTRED ON 600000N 0170000E",
         "600000N 0170000E", 10);
      Assert_Circle
        ("CIRCLE RADIUS 050 NM CENTRED ON 600000N 0330000E",
         "600000N 0330000E", 50);
      Assert_Circle
        ("CIRCLE RADIUS 1 NM CENTRED ON 600000N 0170000E",
         "600000N 0170000E", 1);
      Assert_Circle
        ("CIRCLE RADIUS 500 NM CENTRED ON 600000N 0170000E",
         "600000N 0170000E", 500);
   end Test_Circle;

   --  Rejects circles with a wrong form, radius or centre.
   procedure Test_Circle_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Circle_Errors
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error
        ("CIRCLE RADIUS 10 NM AROUND 600000N 0170000E", Wrong_Circle_Form);
      Assert_Error ("CIRCLE RADIUS 10 NM CENTRED ON", Wrong_Circle_Form);
      Assert_Error
        ("CIRCLE RADIUS TEN NM CENTRED ON 600000N 0170000E",
         Radius_Not_A_Number);
      Assert_Error
        ("CIRCLE RADIUS  NM CENTRED ON 600000N 0170000E",
         Radius_Not_A_Number);
      Assert_Error
        ("CIRCLE RADIUS 0 NM CENTRED ON 600000N 0170000E",
         Radius_Out_Of_Range);
      Assert_Error
        ("CIRCLE RADIUS 501 NM CENTRED ON 600000N 0170000E",
         Radius_Out_Of_Range);
      Assert_Error
        ("CIRCLE RADIUS 1234567890 NM CENTRED ON 600000N 0170000E",
         Radius_Out_Of_Range);
      Assert_Error
        ("CIRCLE RADIUS 10 NM CENTRED ON 600000N 0170000X",
         Invalid_Position);
      Assert_Error
        ("CIRCLE RADIUS 10 NM CENTRED ON ", Invalid_Position);
   end Test_Circle_Errors;

   --  Reads polygons with 3 and 4 corners, keeping the order of corners.
   procedure Test_Polygon (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Polygon (Test : in out AUnit.Test_Cases.Test_Case'Class) is
      pragma Unreferenced (Test);
   begin
      Assert_Polygon
        ("623000N 0150000E - 623000N 0250000E - 573000N 0250000E",
         Expected_Corner_Count => 3,
         Expected_First_Corner => "623000N 0150000E",
         Expected_Last_Corner  => "573000N 0250000E");
      Assert_Polygon
        ("623000N 0150000E - 623000N 0250000E - 573000N 0250000E"
         & " - 573000N 0150000E",
         Expected_Corner_Count => 4,
         Expected_First_Corner => "623000N 0150000E",
         Expected_Last_Corner  => "573000N 0150000E");
   end Test_Polygon;

   --  Accepts 3 to 20 corners and rejects fewer or more.
   procedure Test_Corner_Count
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Corner_Count
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Polygon
        (Polygon_With_Corners (20),
         Expected_Corner_Count => 20,
         Expected_First_Corner => "600100N 0170000E",
         Expected_Last_Corner  => "602000N 0170000E");
      Assert_Error (Polygon_With_Corners (21), Too_Many_Corners);
      Assert_Error (Polygon_With_Corners (2), Too_Few_Corners);
      Assert_Error ("600000N 0170000E", Too_Few_Corners);
      Assert_Error
        ("623000N 0150000E-623000N 0250000E-573000N 0250000E",
         Too_Few_Corners);
   end Test_Corner_Count;

   --  Rejects polygons with an invalid corner, including an empty corner
   --  after a separator at the end.
   procedure Test_Invalid_Corner
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Invalid_Corner
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error
        ("623000N 0150000E - 623000X 0250000E - 573000N 0250000E",
         Invalid_Position);
      Assert_Error
        ("623000N 0150000E -  623000N 0250000E - 573000N 0250000E",
         Invalid_Position);
      Assert_Error
        ("623000N 0150000E - 623000N 0250000E - 573000N 0250000E - ",
         Invalid_Position);
   end Test_Invalid_Corner;

   --  Rejects a last corner that is the same point as the first, also when
   --  the two are written differently.
   procedure Test_First_Corner_Repeated
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_First_Corner_Repeated
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error
        ("623000N 0150000E - 623000N 0250000E - 573000N 0250000E"
         & " - 623000N 0150000E",
         First_Corner_Repeated);
      Assert_Error
        ("000000N 0170000E - 100000N 0170000E - 100000N 0200000E"
         & " - 000000S 0170000E",
         First_Corner_Repeated);
      Assert_Error
        ("900000N 0170000E - 800000N 0170000E - 800000N 0200000E"
         & " - 900000N 0250000E",
         First_Corner_Repeated);
   end Test_First_Corner_Repeated;

   --  Rejects texts that are neither a circle nor a polygon.
   procedure Test_Unknown_Form
     (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Unknown_Form
     (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Error ("", Unknown_Form);
      Assert_Error
        ("ELLIPSE 10 NM BY 5 NM CENTRED ON 600000N 0170000E", Unknown_Form);
      Assert_Error
        ("circle radius 10 NM CENTRED ON 600000N 0170000E", Unknown_Form);
      Assert_Error
        (" 623000N 0150000E - 623000N 0250000E - 573000N 0250000E",
         Unknown_Form);
   end Test_Unknown_Form;

   --  Lateral limit made of any shape and number of corners, which may
   --  break the rule that ties them together.
   function Make_Polygon
     (Corner_Count : Corner_Count_Type) return Lateral_Limit_Type
   is ((Shape        => Polygon,
        Corner_Count => Corner_Count,
        Corners      =>
          [for Number in 1 .. Corner_Count =>
             Position_Of ("600000N 0170000E")]));

   --  Makes a polygon with 2 corners, which the rule forbids.
   procedure Make_Polygon_With_2_Corners;

   procedure Make_Polygon_With_2_Corners is
      Limit : constant Lateral_Limit_Type := Make_Polygon (2);
   begin
      Assert (False, "made a polygon with" & Limit.Corner_Count'Image);
   end Make_Polygon_With_2_Corners;

   --  The rule that ties shape and number of corners together is checked.
   procedure Test_Predicate (Test : in out AUnit.Test_Cases.Test_Case'Class);

   procedure Test_Predicate (Test : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (Test);
   begin
      Assert_Exception
        (Make_Polygon_With_2_Corners'Access,
         "polygon with 2 corners was not rejected");
   end Test_Predicate;

   overriding procedure Register_Tests (Test : in out Test_Case_Type) is
      use AUnit.Test_Cases.Registration;
   begin
      Register_Routine (Test, Test_Circle'Access, "circle");
      Register_Routine (Test, Test_Circle_Errors'Access, "circle errors");
      Register_Routine (Test, Test_Polygon'Access, "polygon");
      Register_Routine (Test, Test_Corner_Count'Access, "corner count");
      Register_Routine (Test, Test_Invalid_Corner'Access, "invalid corner");
      Register_Routine
        (Test, Test_First_Corner_Repeated'Access, "first corner repeated");
      Register_Routine (Test, Test_Unknown_Form'Access, "unknown form");
      Register_Routine (Test, Test_Predicate'Access, "predicate");
   end Register_Tests;

   overriding function Name
     (Test : Test_Case_Type) return AUnit.Message_String
   is
      pragma Unreferenced (Test);
   begin
      return AUnit.Format ("Lateral limits");
   end Name;

end Aip_To_Json.Lateral_Limits.Tests;
