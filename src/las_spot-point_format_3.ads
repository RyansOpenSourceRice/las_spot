with Interfaces; use Interfaces;
with Las_Spot.Point_Format_1;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 3 (34 bytes):
--  Format 1 (base + GPS time) plus RGB color.
package Las_Spot.Point_Format_3
  with SPARK_Mode => On
is
   Record_Length : constant := Las_Spot.Point_Format_1.Record_Length + 6;

   type Point_3 is record
      Base  : Las_Spot.Point_Format_1.Point_1;
      Red   : Unsigned_16;
      Green : Unsigned_16;
      Blue  : Unsigned_16;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_3
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_3; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_3;
