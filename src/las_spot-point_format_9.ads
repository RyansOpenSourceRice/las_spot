with Las_Spot.Point_Format_6;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Wave_Packet;

--  LAS Point Data Record Format 9 (59 bytes):
--  Format 6 plus Wavepacket14 (LAZ 1.4 R1 Table A.14).
package Las_Spot.Point_Format_9
  with SPARK_Mode => On
is
   Record_Length : constant :=
     Las_Spot.Point_Format_6.Record_Length
     + Las_Spot.Wave_Packet.Record_Length;

   type Point_9 is record
      Base : Las_Spot.Point_Format_6.Point_6;
      Wave : Las_Spot.Wave_Packet.Packet;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_9
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_9; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_9;
