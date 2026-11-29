package body Las_Spot.Point_Format_6
  with SPARK_Mode => On
is
   function Compose_Returns
     (Return_Num : Unsigned_8; Num_Returns : Unsigned_8) return Unsigned_8
   is
   begin
      return (Return_Num and 2#1111#)
        or Shift_Left (Num_Returns and 2#1111#, 4);
   end Compose_Returns;

   function Compose_Flags
     (Class_Flags : Unsigned_8; Channel : Unsigned_8;
      Scan_Dir : Boolean; Edge : Boolean) return Unsigned_8
   is
      Flags : Unsigned_8 := (Class_Flags and 2#1111#)
        or Shift_Left (Channel and 2#11#, 4);
   begin
      if Scan_Dir then
         Flags := Flags or 2#0100_0000#;
      end if;
      if Edge then
         Flags := Flags or 2#1000_0000#;
      end if;
      return Flags;
   end Compose_Flags;

   function Parse (Buf : Byte_Buffer) return Point_6 is
      P : Point_6;
   begin
      P.X              := Get_I32 (Buf, 0);
      P.Y              := Get_I32 (Buf, 4);
      P.Z              := Get_I32 (Buf, 8);
      P.Intensity      := Get_U16 (Buf, 12);
      P.Returns        := Buf (14);
      P.Flags          := Buf (15);
      P.Classification := Buf (16);
      P.User_Data      := Buf (17);
      P.Scan_Angle     := Get_I16 (Buf, 18);
      P.Source_Id      := Get_U16 (Buf, 20);
      P.Gps_Time       := Get_F64 (Buf, 22);
      return P;
   end Parse;

   procedure Serialize (P : Point_6; Buf : out Byte_Buffer) is
   begin
      Put_I32 (Buf, 0, P.X);
      Put_I32 (Buf, 4, P.Y);
      Put_I32 (Buf, 8, P.Z);
      Put_U16 (Buf, 12, P.Intensity);
      Buf (14) := P.Returns;
      Buf (15) := P.Flags;
      Buf (16) := P.Classification;
      Buf (17) := P.User_Data;
      Put_I16 (Buf, 18, P.Scan_Angle);
      Put_U16 (Buf, 20, P.Source_Id);
      Put_F64 (Buf, 22, P.Gps_Time);
   end Serialize;

end Las_Spot.Point_Format_6;
