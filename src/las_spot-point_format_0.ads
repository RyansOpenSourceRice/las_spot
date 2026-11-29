with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 0 (20 bytes, no GPS time, no color).
--  Bit layout of Flags follows LAS 1.4-R15 Table 3.
package Las_Spot.Point_Format_0
  with SPARK_Mode => On
is
   Record_Length : constant := 20;

   type Point_0 is record
      X              : Integer_32;
      Y              : Integer_32;
      Z              : Integer_32;
      Intensity      : Unsigned_16;
      Flags          : Unsigned_8;
      Classification : Unsigned_8;
      Scan_Angle     : Integer_8;
      User_Data      : Unsigned_8;
      Source_Id      : Unsigned_16;
   end record;

   function Return_Number (P : Point_0) return Unsigned_8 is
     (P.Flags and 2#111#);

   function Number_Of_Returns (P : Point_0) return Unsigned_8 is
     (Shift_Right (P.Flags, 3) and 2#111#);

   function Scan_Direction (P : Point_0) return Boolean is
     ((Shift_Right (P.Flags, 6) and 1) = 1);

   function Edge_Of_Flight_Line (P : Point_0) return Boolean is
     ((Shift_Right (P.Flags, 7) and 1) = 1);

   function With_Flags
     (P : Point_0; Return_Num : Unsigned_8; Num_Returns : Unsigned_8;
      Scan_Dir : Boolean; Edge : Boolean) return Point_0
     with Pre => Return_Num <= 7 and Num_Returns <= 7;

   function Parse (Buf : Byte_Buffer) return Point_0
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_0; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_0;
