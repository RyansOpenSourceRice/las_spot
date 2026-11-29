with Interfaces; use Interfaces;
with Las_Spot.Point_Format_0;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 1 (28 bytes):
--  Format 0 plus GPS time.
package Las_Spot.Point_Format_1
  with SPARK_Mode => On
is
   Record_Length : constant := Las_Spot.Point_Format_0.Record_Length + 8;

   type Point_1 is record
      Base     : Las_Spot.Point_Format_0.Point_0;
      Gps_Time : IEEE_Float_64;
   end record;

   function Parse (Buf : Byte_Buffer) return Point_1
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_1; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_1;
