package body Las_Spot.Extra_Bytes
  with SPARK_Mode => On
is
   function Parse (Buf : Byte_Buffer) return Descriptor is
      D : Descriptor;
   begin
      D.Data_Type := Buf (2);
      D.Options   := Buf (3);
      for I in 0 .. 31 loop
         D.Name (I) := Buf (4 + I);
      end loop;
      D.No_Data_Raw := Get_U64 (Buf, 40);
      D.Min_Raw     := Get_U64 (Buf, 64);
      D.Max_Raw     := Get_U64 (Buf, 88);
      D.Scale       := Get_F64 (Buf, 112);
      D.Offset      := Get_F64 (Buf, 136);
      for I in 0 .. 31 loop
         D.Description (I) := Buf (160 + I);
      end loop;
      return D;
   end Parse;

   procedure Serialize (D : Descriptor; Buf : out Byte_Buffer) is
   begin
      Buf (0) := 0;
      Buf (1) := 0;
      Buf (2) := D.Data_Type;
      Buf (3) := D.Options;
      Buf (4 .. 35) := D.Name;
      Buf (36 .. 39) := [others => 0];
      Put_U64 (Buf, 40, D.No_Data_Raw);
      Buf (48 .. 63) := [others => 0];
      Put_U64 (Buf, 64, D.Min_Raw);
      Buf (72 .. 87) := [others => 0];
      Put_U64 (Buf, 88, D.Max_Raw);
      Buf (96 .. 111) := [others => 0];
      Put_F64 (Buf, 112, D.Scale);
      Buf (120 .. 135) := [others => 0];
      Put_F64 (Buf, 136, D.Offset);
      Buf (144 .. 159) := [others => 0];
      Buf (160 .. 191) := D.Description;
   end Serialize;

end Las_Spot.Extra_Bytes;
