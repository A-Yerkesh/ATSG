--  Finding the value of an enumeration from its text, for any enumeration
--  whose values each have one text.

generic
   type Value_Type is (<>);
   with function Text_Of (Value : Value_Type) return String;
package Aip_To_Json.Enumeration_Texts with Pure is

   --  True if the text is the text of one of the values, e.g. "CTA".
   function Is_Valid_Text (Text : String) return Boolean is
     (for some Value in Value_Type => Text_Of (Value) = Text);

   --  The value whose text this is, e.g. CTA for "CTA".
   function Value_Of (Text : String) return Value_Type
     with Pre  => Is_Valid_Text (Text),
          Post => Text_Of (Value_Of'Result) = Text;

end Aip_To_Json.Enumeration_Texts;
