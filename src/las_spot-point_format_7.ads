with Interfaces; use Interfaces;
with Las_Spot.Point_Format_6;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 7 (36 bytes):
--  Format 6 plus RGB color.
package Las_Spot.Point_Format_7
  with SPARK_Mode => On
is
   Record_Length : constant := Las_Spot.Point_Format_6.Record_Length + 6;

   type Point_7 is record
      Base  : Las_Spot.Point_Format_6.Point_6;
      Red   : Unsigned_16;
      Green : Unsigned_16;
      Blue  : Unsigned_16;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_7
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_7; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_7;
