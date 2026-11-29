with Las_Spot.Point_Format_1;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Wave_Packet;

--  LAS Point Data Record Format 4 (57 bytes):
--  Format 1 plus Wavepacket13 (LAZ 1.4 R1 Table A.7).
package Las_Spot.Point_Format_4
  with SPARK_Mode => On
is
   Record_Length : constant :=
     Las_Spot.Point_Format_1.Record_Length
     + Las_Spot.Wave_Packet.Record_Length;

   type Point_4 is record
      Base : Las_Spot.Point_Format_1.Point_1;
      Wave : Las_Spot.Wave_Packet.Packet;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_4
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_4; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_4;
