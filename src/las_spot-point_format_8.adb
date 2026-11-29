package body Las_Spot.Point_Format_8
  with SPARK_Mode => On
is
   Base_Length : constant :=
     Las_Spot.Point_Format_7.Record_Length;

   function Parse (Buf : Byte_Buffer) return Point_8 is
      P : Point_8;
   begin
      P.Base :=
        Las_Spot.Point_Format_7.Parse (Buf (0 .. Base_Length - 1));
      P.Nir := Get_U16 (Buf, Base_Length);
      return P;
   end Parse;

   procedure Serialize (P : Point_8; Buf : out Byte_Buffer) is
      Base_Buf : Byte_Buffer (0 .. Base_Length - 1);
   begin
      Las_Spot.Point_Format_7.Serialize (P.Base, Base_Buf);
      Buf (0 .. Base_Length - 1) := Base_Buf;
      Put_U16 (Buf, Base_Length, P.Nir);
   end Serialize;

end Las_Spot.Point_Format_8;
