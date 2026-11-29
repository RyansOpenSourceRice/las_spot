with Interfaces; use Interfaces;
with Las_Spot.Point_Format_0;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 2 (26 bytes):
--  Format 0 plus RGB color.
package Las_Spot.Point_Format_2
  with SPARK_Mode => On
is
   Record_Length : constant := Las_Spot.Point_Format_0.Record_Length + 6;

   type Point_2 is record
      Base  : Las_Spot.Point_Format_0.Point_0;
      Red   : Unsigned_16;
      Green : Unsigned_16;
      Blue  : Unsigned_16;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_2
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_2; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_2;
