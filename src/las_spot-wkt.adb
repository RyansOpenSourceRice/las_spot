package body Las_Spot.Wkt
  with SPARK_Mode => On
is
   function Text (Buf : Byte_Buffer) return String is
      Last : Integer := Buf'Last;
   begin
      for I in Buf'Range loop
         if Buf (I) = 0 then
            Last := I - 1;
            exit;
         end if;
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
   end Text;

   function Keyword (Wkt_Text : String) return String is
      Stop : Natural := 0;
   begin
      for I in Wkt_Text'Range loop
         exit when Wkt_Text (I) = '[';
         Stop := I;
      end loop;
      if Stop < Wkt_Text'First then
         return "";
      end if;
      declare
         Raw    : constant String := Wkt_Text (Wkt_Text'First .. Stop);
         Result : String (1 .. Raw'Length);
      begin
         for I in Raw'Range loop
            if Raw (I) in 'a' .. 'z' then
               Result (I - Raw'First + 1) :=
                 Character'Val
                   (Character'Pos (Raw (I)) - 32);
            else
               Result (I - Raw'First + 1) := Raw (I);
            end if;
         end loop;
         return Result;
      end;
   end Keyword;

   function Balanced (Wkt_Text : String) return Boolean is
      Depth    : Natural := 0;
      In_Quote : Boolean := False;
      I        : Natural := Wkt_Text'First;
   begin
      while I <= Wkt_Text'Last loop
         pragma Loop_Invariant (Depth <= Wkt_Text'Length);
         if In_Quote then
            if Wkt_Text (I) = '"' then
               if I < Wkt_Text'Last and then Wkt_Text (I + 1) = '"' then
                  I := I + 1;
               else
                  In_Quote := False;
               end if;
            end if;
         elsif Wkt_Text (I) = '"' then
            In_Quote := True;
         elsif Wkt_Text (I) = '[' then
            Depth := Depth + 1;
         elsif Wkt_Text (I) = ']' then
            if Depth = 0 then
               return False;
            end if;
            Depth := Depth - 1;
         end if;
         I := I + 1;
      end loop;
      return Depth = 0 and not In_Quote;
   end Balanced;

end Las_Spot.Wkt;
