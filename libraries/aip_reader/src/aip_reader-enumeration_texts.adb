package body Aip_Reader.Enumeration_Texts is

   function Value_Of (Text : String) return Value_Type is
      Found_Value : Value_Type := Value_Type'First;
   begin
      for Value in Value_Type loop
         if Text_Of (Value) = Text then
            Found_Value := Value;
         end if;
      end loop;
      return Found_Value;
   end Value_Of;

end Aip_Reader.Enumeration_Texts;
