with Las_Spot.Point_Format_3;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Wave_Packet;

--  LAS Point Data Record Format 5 (63 bytes):
--  Format 3 plus Wavepacket13 (LAZ 1.4 R1 Table A.8).
package Las_Spot.Point_Format_5
  with SPARK_Mode => On
is
   Record_Length : constant :=
     Las_Spot.Point_Format_3.Record_Length
     + Las_Spot.Wave_Packet.Record_Length;

   type Point_5 is record
      Base : Las_Spot.Point_Format_3.Point_3;
      Wave : Las_Spot.Wave_Packet.Packet;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_5
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_5; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_5;
