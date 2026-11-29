package body Las_Spot.Point_Format_0
  with SPARK_Mode => On
is
   function With_Flags
     (P : Point_0; Return_Num : Unsigned_8; Num_Returns : Unsigned_8;
      Scan_Dir : Boolean; Edge : Boolean) return Point_0
   is
      Result : Point_0 := P;
      Flags  : Unsigned_8 := (Return_Num and 2#111#)
        or Shift_Left (Num_Returns and 2#111#, 3);
   begin
      if Scan_Dir then
         Flags := Flags or 2#0100_0000#;
      end if;
      if Edge then
         Flags := Flags or 2#1000_0000#;
      end if;
      Result.Flags := Flags;
      return Result;
   end With_Flags;

   function Parse (Buf : Byte_Buffer) return Point_0 is
      P : Point_0;
   begin
      P.X              := Get_I32 (Buf, 0);
      P.Y              := Get_I32 (Buf, 4);
      P.Z              := Get_I32 (Buf, 8);
      P.Intensity      := Get_U16 (Buf, 12);
      P.Flags          := Buf (14);
      P.Classification := Buf (15);
      P.Scan_Angle     := Get_I8 (Buf, 16);
      P.User_Data      := Buf (17);
      P.Source_Id      := Get_U16 (Buf, 18);
      return P;
   end Parse;

   procedure Serialize (P : Point_0; Buf : out Byte_Buffer) is
   begin
      Put_I32 (Buf, 0, P.X);
      Put_I32 (Buf, 4, P.Y);
      Put_I32 (Buf, 8, P.Z);
      Put_U16 (Buf, 12, P.Intensity);
      Buf (14) := P.Flags;
      Buf (15) := P.Classification;
      Put_I8 (Buf, 16, P.Scan_Angle);
      Buf (17) := P.User_Data;
      Put_U16 (Buf, 18, P.Source_Id);
   end Serialize;

end Las_Spot.Point_Format_0;
