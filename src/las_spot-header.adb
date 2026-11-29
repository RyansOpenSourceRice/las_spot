package body Las_Spot.Header
  with SPARK_Mode => On
is
   function To_Char_32 (Text : String) return Char_32 is
      Result : Char_32 := (others => ' ');
   begin
      for I in Text'Range loop
         exit when I - Text'First > 31;
         Result (I - Text'First + 1) := Text (I);
      end loop;
      return Result;
   end To_Char_32;

   function From_Char_32 (Field : Char_32) return String is
      Last : Natural := 0;
   begin
      for I in Field'Range loop
         pragma Loop_Invariant (Last < I);
         if Field (I) /= ASCII.NUL and Field (I) /= ' ' then
            Last := I;
         end if;
      end loop;
      if Last = 0 then
         return "";
      end if;
      declare
         Result : String (1 .. Last);
      begin
         for I in 1 .. Last loop
            Result (I) := Field (I);
         end loop;
         return Result;
      end;
   end From_Char_32;

   function Valid_Signature (Buf : Byte_Buffer) return Boolean is
   begin
      return Buf (0) = Signature_Bytes (0)
        and Buf (1) = Signature_Bytes (1)
        and Buf (2) = Signature_Bytes (2)
        and Buf (3) = Signature_Bytes (3);
   end Valid_Signature;

   function Parse (Buf : Byte_Buffer) return Public_Header is
      H : Public_Header;
   begin
      H.File_Source_Id   := Get_U16 (Buf, 4);
      H.Global_Encoding  := Get_U16 (Buf, 6);
      H.Project_Guid     := Buf (8 .. 23);
      H.Version_Major    := Buf (24);
      H.Version_Minor    := Buf (25);
      H.System_Id        := To_Char_32 (Get_Chars (Buf, 26, 32));
      H.Gen_Software     := To_Char_32 (Get_Chars (Buf, 58, 32));
      H.Creation_Day     := Get_U16 (Buf, 90);
      H.Creation_Year    := Get_U16 (Buf, 92);
      H.Header_Size      := Get_U16 (Buf, 94);
      H.Offset_To_Points := Get_U32 (Buf, 96);
      H.VLR_Count        := Get_U32 (Buf, 100);
      H.Point_Format     := Buf (104);
      H.Point_Rec_Length := Get_U16 (Buf, 105);
      H.Legacy_Count     := Get_U32 (Buf, 107);
      for I in 1 .. 5 loop
         H.Legacy_By_Return (I) := Get_U32 (Buf, 107 + I * 4);
      end loop;
      H.X_Scale := Get_F64 (Buf, 131);
      H.Y_Scale := Get_F64 (Buf, 139);
      H.Z_Scale := Get_F64 (Buf, 147);
      H.X_Offset := Get_F64 (Buf, 155);
      H.Y_Offset := Get_F64 (Buf, 163);
      H.Z_Offset := Get_F64 (Buf, 171);
      H.X_Max := Get_F64 (Buf, 179);
      H.X_Min := Get_F64 (Buf, 187);
      H.Y_Max := Get_F64 (Buf, 195);
      H.Y_Min := Get_F64 (Buf, 203);
      H.Z_Max := Get_F64 (Buf, 211);
      H.Z_Min := Get_F64 (Buf, 219);
      H.Waveform_Offset := Get_U64 (Buf, 227);
      H.EVLR_Offset     := Get_U64 (Buf, 235);
      H.EVLR_Count      := Get_U32 (Buf, 243);
      H.Point_Count     := Get_U64 (Buf, 247);
      for I in 1 .. 15 loop
         H.By_Return (I) := Get_U64 (Buf, 247 + I * 8);
      end loop;
      return H;
   end Parse;

   procedure Serialize (H : Public_Header; Buf : out Byte_Buffer) is
   begin
      Buf (0 .. 3) := Signature_Bytes;
      Put_U16 (Buf, 4, H.File_Source_Id);
      Put_U16 (Buf, 6, H.Global_Encoding);
      Buf (8 .. 23) := H.Project_Guid;
      Buf (24) := H.Version_Major;
      Buf (25) := H.Version_Minor;
      Put_Chars (Buf, 26, 32, From_Char_32 (H.System_Id));
      Put_Chars (Buf, 58, 32, From_Char_32 (H.Gen_Software));
      Put_U16 (Buf, 90, H.Creation_Day);
      Put_U16 (Buf, 92, H.Creation_Year);
      Put_U16 (Buf, 94, H.Header_Size);
      Put_U32 (Buf, 96, H.Offset_To_Points);
      Put_U32 (Buf, 100, H.VLR_Count);
      Buf (104) := H.Point_Format;
      Put_U16 (Buf, 105, H.Point_Rec_Length);
      Put_U32 (Buf, 107, H.Legacy_Count);
      for I in 1 .. 5 loop
         Put_U32 (Buf, 107 + I * 4, H.Legacy_By_Return (I));
      end loop;
      Put_F64 (Buf, 131, H.X_Scale);
      Put_F64 (Buf, 139, H.Y_Scale);
      Put_F64 (Buf, 147, H.Z_Scale);
      Put_F64 (Buf, 155, H.X_Offset);
      Put_F64 (Buf, 163, H.Y_Offset);
      Put_F64 (Buf, 171, H.Z_Offset);
      Put_F64 (Buf, 179, H.X_Max);
      Put_F64 (Buf, 187, H.X_Min);
      Put_F64 (Buf, 195, H.Y_Max);
      Put_F64 (Buf, 203, H.Y_Min);
      Put_F64 (Buf, 211, H.Z_Max);
      Put_F64 (Buf, 219, H.Z_Min);
      Put_U64 (Buf, 227, H.Waveform_Offset);
      Put_U64 (Buf, 235, H.EVLR_Offset);
      Put_U32 (Buf, 243, H.EVLR_Count);
      Put_U64 (Buf, 247, H.Point_Count);
      for I in 1 .. 15 loop
         Put_U64 (Buf, 247 + I * 8, H.By_Return (I));
      end loop;
   end Serialize;

end Las_Spot.Header;
