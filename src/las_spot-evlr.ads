with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Extended Variable Length Records (60-byte headers + payload).
--  Offsets follow LAS 1.4-R15 Table 28. LAS 1.4 only.
package Las_Spot.Evlr
  with SPARK_Mode => On
is
   Header_Length : constant := 60;

   type Evlr_Header is record
      User_Id     : Types.User_Id;
      Record_Id   : Unsigned_16;
      Data_Length : Unsigned_64;
      Description : Types.Description_32;
   end record;

   --  Byte offset just past this EVLR (header + payload).
   --  Caller guards against wrap on absurd lengths; file sizes bound it.
   function Next_Offset
     (Off : Unsigned_64; Data_Length : Unsigned_64) return Unsigned_64 is
     (Off + Header_Length + Data_Length);

   function Parse (Buf : Byte_Buffer) return Evlr_Header
     with Pre => Buf'First = 0 and then Buf'Length >= Header_Length;

   procedure Serialize (V : Evlr_Header; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Header_Length;

end Las_Spot.Evlr;
