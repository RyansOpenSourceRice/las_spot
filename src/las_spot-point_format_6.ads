with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Point Data Record Format 6 (30 bytes, LAS 1.4).
--  New-style flags: 4-bit return fields, classification-flags nibble,
--  2-bit scanner channel, 16-bit scan angle (0.006-degree units).
package Las_Spot.Point_Format_6
  with SPARK_Mode => On
is
   Record_Length : constant := 30;

   type Point_6 is record
      X              : Integer_32;
      Y              : Integer_32;
      Z              : Integer_32;
      Intensity      : Unsigned_16;
      Returns        : Unsigned_8;
      Flags          : Unsigned_8;
      Classification : Unsigned_8;
      User_Data      : Unsigned_8;
      Scan_Angle     : Integer_16;
      Source_Id      : Unsigned_16;
      Gps_Time       : IEEE_Float_64;
   end record;

   function Return_Number (P : Point_6) return Unsigned_8 is
     (P.Returns and 2#1111#);

   function Number_Of_Returns (P : Point_6) return Unsigned_8 is
     (Shift_Right (P.Returns, 4) and 2#1111#);

   function Classification_Flags (P : Point_6) return Unsigned_8 is
     (P.Flags and 2#1111#);

   function Scanner_Channel (P : Point_6) return Unsigned_8 is
     (Shift_Right (P.Flags, 4) and 2#11#);

   function Scan_Direction (P : Point_6) return Boolean is
     ((Shift_Right (P.Flags, 6) and 1) = 1);

   function Edge_Of_Flight_Line (P : Point_6) return Boolean is
     ((Shift_Right (P.Flags, 7) and 1) = 1);

   function Compose_Returns
     (Return_Num : Unsigned_8; Num_Returns : Unsigned_8) return Unsigned_8
     with Pre => Return_Num <= 15 and Num_Returns <= 15;

   function Compose_Flags
     (Class_Flags : Unsigned_8; Channel : Unsigned_8;
      Scan_Dir : Boolean; Edge : Boolean) return Unsigned_8
     with Pre => Class_Flags <= 15 and Channel <= 3;

   function Parse (Buf : Byte_Buffer) return Point_6
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (P : Point_6; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Point_Format_6;
