package body Las_Spot.Point_Format_7
  with SPARK_Mode => On
is
   Base_Length : constant :=
     Las_Spot.Point_Format_6.Record_Length;

   function Parse (Buf : Byte_Buffer) return Point_7 is
      P : Point_7;
   begin
      P.Base :=
        Las_Spot.Point_Format_6.Parse (Buf (0 .. Base_Length - 1));
      P.Red   := Get_U16 (Buf, Base_Length);
      P.Green := Get_U16 (Buf, Base_Length + 2);
      P.Blue  := Get_U16 (Buf, Base_Length + 4);
      return P;
   end Parse;

   procedure Serialize (P : Point_7; Buf : out Byte_Buffer) is
      Base_Buf : Byte_Buffer (0 .. Base_Length - 1);
   begin
      Las_Spot.Point_Format_6.Serialize (P.Base, Base_Buf);
      Buf (0 .. Base_Length - 1) := Base_Buf;
      Put_U16 (Buf, Base_Length, P.Red);
      Put_U16 (Buf, Base_Length + 2, P.Green);
      Put_U16 (Buf, Base_Length + 4, P.Blue);
   end Serialize;

end Las_Spot.Point_Format_7;
