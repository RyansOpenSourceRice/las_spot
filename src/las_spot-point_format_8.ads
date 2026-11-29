with Interfaces; use Interfaces;
with Las_Spot.Point_Format_7;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 8 (38 bytes):
--  Format 7 plus near-infrared channel.
package Las_Spot.Point_Format_8
  with SPARK_Mode => On
is
   Record_Length : constant := Las_Spot.Point_Format_7.Record_Length + 2;

   type Point_8 is record
      Base : Las_Spot.Point_Format_7.Point_7;
      Nir  : Unsigned_16;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_8
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_8; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_8;
