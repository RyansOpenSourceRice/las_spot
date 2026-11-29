with Las_Spot.Point_Format_8;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Wave_Packet;

--  LAS Point Data Record Format 10 (67 bytes):
--  Format 8 plus Wavepacket14 (LAZ 1.4 R1 Table A.15).
package Las_Spot.Point_Format_10
  with SPARK_Mode => On
is
   Record_Length : constant :=
     Las_Spot.Point_Format_8.Record_Length
     + Las_Spot.Wave_Packet.Record_Length;

   type Point_10 is record
      Base : Las_Spot.Point_Format_8.Point_8;
      Wave : Las_Spot.Wave_Packet.Packet;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_10
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_10; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_10;
