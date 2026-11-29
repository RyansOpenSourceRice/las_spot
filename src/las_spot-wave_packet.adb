package body Las_Spot.Wave_Packet
  with SPARK_Mode => On
is
   function Parse (Buf : Byte_Buffer) return Packet is
      W : Packet;
   begin
      W.Descriptor  := Buf (0);
      W.Data_Offset := Get_U64 (Buf, 1);
      W.Data_Size   := Get_U32 (Buf, 9);
      W.Location    := Get_F32 (Buf, 13);
      W.Dx          := Get_F32 (Buf, 17);
      W.Dy          := Get_F32 (Buf, 21);
      W.Dz          := Get_F32 (Buf, 25);
      return W;
   end Parse;

   procedure Serialize (W : Packet; Buf : out Byte_Buffer) is
   begin
      Buf (0) := W.Descriptor;
      Put_U64 (Buf, 1, W.Data_Offset);
      Put_U32 (Buf, 9, W.Data_Size);
      Put_F32 (Buf, 13, W.Location);
      Put_F32 (Buf, 17, W.Dx);
      Put_F32 (Buf, 21, W.Dy);
      Put_F32 (Buf, 25, W.Dz);
   end Serialize;

end Las_Spot.Wave_Packet;
