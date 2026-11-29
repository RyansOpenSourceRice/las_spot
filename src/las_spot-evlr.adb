package body Las_Spot.Evlr
  with SPARK_Mode => On
is
   function Parse (Buf : Byte_Buffer) return Evlr_Header is
      V : Evlr_Header;
   begin
      V.User_Id     := Buf (2 .. 17);
      V.Record_Id   := Get_U16 (Buf, 18);
      V.Data_Length := Get_U64 (Buf, 20);
      V.Description := Buf (28 .. 59);
      return V;
   end Parse;

   procedure Serialize (V : Evlr_Header; Buf : out Byte_Buffer) is
   begin
      Buf (0 .. 1)   := [0, 0];
      Buf (2 .. 17)  := V.User_Id;
      Put_U16 (Buf, 18, V.Record_Id);
      Put_U64 (Buf, 20, V.Data_Length);
      Buf (28 .. 59) := V.Description;
   end Serialize;

end Las_Spot.Evlr;
