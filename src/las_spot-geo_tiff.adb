package body Las_Spot.Geo_Tiff
  with SPARK_Mode => On
is
   function Key_Count (Buf : Byte_Buffer) return Natural is
      Count : constant Unsigned_16 := Get_U16 (Buf, 6);
   begin
      --  Count tops out at 65_535 keys, far below Natural'Last,
      --  so the arithmetic below cannot overflow.
      if 8 + Natural (Count) * 8 > Buf'Length then
         return 0;
      end if;
      return Natural (Count);
   end Key_Count;

   function Get_Key (Buf : Byte_Buffer; Index : Natural) return Geo_Key is
      Off : constant Natural := 8 + Index * 8;
   begin
      return (Key_Id       => Get_U16 (Buf, Off),
              Tag_Location => Get_U16 (Buf, Off + 2),
              Count        => Get_U16 (Buf, Off + 4),
              Value_Offset => Get_U16 (Buf, Off + 6));
   end Get_Key;

   function Get_Double
     (Buf : Byte_Buffer; Index : Natural) return IEEE_Float_64
   is
   begin
      return Get_F64 (Buf, Index * 8);
   end Get_Double;

   function Ascii_Text (Buf : Byte_Buffer) return String is
      Last : Integer := Buf'Last;
   begin
      while Last >= Buf'First and then Buf (Last) = 0 loop
         Last := Last - 1;
      end loop;
      if Last < Buf'First then
         return "";
      end if;
      declare
         Result : String (1 .. Last - Buf'First + 1);
      begin
         for I in Buf'First .. Last loop
            Result (I - Buf'First + 1) := Character'Val (Buf (I));
         end loop;
         return Result;
      end;
   end Ascii_Text;

   function Param_Count (Text : String) return Natural is
      Count : Natural := 0;
   begin
      for C of Text loop
         if C = '|' then
            Count := Count + 1;
         end if;
      end loop;
      return Count;
   end Param_Count;

end Las_Spot.Geo_Tiff;
