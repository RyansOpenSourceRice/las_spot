package body Las_Spot.Point_Format_1
  with SPARK_Mode => On
is
   Base_Length : constant :=
     Las_Spot.Point_Format_0.Record_Length;

   function Parse (Buf : Byte_Buffer) return Point_1 is
      P : Point_1;
   begin
      P.Base :=
        Las_Spot.Point_Format_0.Parse (Buf (0 .. Base_Length - 1));
      P.Gps_Time := Get_F64 (Buf, Base_Length);
      return P;
   end Parse;

   procedure Serialize (P : Point_1; Buf : out Byte_Buffer) is
      Base_Buf : Byte_Buffer (0 .. Base_Length - 1);
   begin
      Las_Spot.Point_Format_0.Serialize (P.Base, Base_Buf);
      Buf (0 .. Base_Length - 1) := Base_Buf;
      Put_F64 (Buf, Base_Length, P.Gps_Time);
   end Serialize;

end Las_Spot.Point_Format_1;
