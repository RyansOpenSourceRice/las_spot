package body Las_Spot.Point_Format_10
  with SPARK_Mode => On
is
   Base_Length : constant :=
     Las_Spot.Point_Format_8.Record_Length;

   function Parse (Buf : Byte_Buffer) return Point_10 is
      P    : Point_10;
      Tail : constant Byte_Buffer (0 .. Las_Spot.Wave_Packet.Record_Length - 1) :=
        Buf (Base_Length .. Record_Length - 1);
   begin
      P.Base :=
        Las_Spot.Point_Format_8.Parse (Buf (0 .. Base_Length - 1));
      P.Wave := Las_Spot.Wave_Packet.Parse (Tail);
      return P;
   end Parse;

   procedure Serialize (P : Point_10; Buf : out Byte_Buffer) is
      Base_Buf : Byte_Buffer (0 .. Base_Length - 1);
      Wave_Buf : Byte_Buffer (0 .. Las_Spot.Wave_Packet.Record_Length - 1);
   begin
      Las_Spot.Point_Format_8.Serialize (P.Base, Base_Buf);
      Las_Spot.Wave_Packet.Serialize (P.Wave, Wave_Buf);
      Buf (0 .. Base_Length - 1) := Base_Buf;
      Buf (Base_Length .. Record_Length - 1) := Wave_Buf;
   end Serialize;

end Las_Spot.Point_Format_10;
