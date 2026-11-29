with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS 1.4 public header block (375 bytes, little-endian).
--  Offsets follow ASPRS LAS 1.4-R15 Table 2.
package Las_Spot.Header
  with SPARK_Mode => On
is
   Header_Length : constant := 375;

   Signature_Bytes : constant Byte_Buffer (0 .. 3) :=
     [16#4C#, 16#41#, 16#53#, 16#46#]; --  "LASF"

   subtype Guid_Bytes is Byte_Buffer (0 .. 15);

   type Char_32 is array (1 .. 32) of Character;

   type Legacy_Counts is array (1 .. 5) of Unsigned_32;
   type Return_Counts is array (1 .. 15) of Unsigned_64;

   type Public_Header is record
      File_Source_Id   : Unsigned_16;
      Global_Encoding  : Unsigned_16;
      Project_Guid     : Guid_Bytes;
      Version_Major    : Unsigned_8;
      Version_Minor    : Unsigned_8;
      System_Id        : Char_32;
      Gen_Software     : Char_32;
      Creation_Day     : Unsigned_16;
      Creation_Year    : Unsigned_16;
      Header_Size      : Unsigned_16;
      Offset_To_Points : Unsigned_32;
      VLR_Count        : Unsigned_32;
      Point_Format     : Unsigned_8;
      Point_Rec_Length : Unsigned_16;
      Legacy_Count     : Unsigned_32;
      Legacy_By_Return : Legacy_Counts;
      X_Scale          : IEEE_Float_64;
      Y_Scale          : IEEE_Float_64;
      Z_Scale          : IEEE_Float_64;
      X_Offset         : IEEE_Float_64;
      Y_Offset         : IEEE_Float_64;
      Z_Offset         : IEEE_Float_64;
      X_Max            : IEEE_Float_64;
      X_Min            : IEEE_Float_64;
      Y_Max            : IEEE_Float_64;
      Y_Min            : IEEE_Float_64;
      Z_Max            : IEEE_Float_64;
      Z_Min            : IEEE_Float_64;
      Waveform_Offset  : Unsigned_64;
      EVLR_Offset      : Unsigned_64;
      EVLR_Count       : Unsigned_32;
      Point_Count      : Unsigned_64;
      By_Return        : Return_Counts;
   end record;

   function Valid_Signature (Buf : Byte_Buffer) return Boolean
     with Pre => Buf'First = 0 and then Buf'Length >= 4;

   function Parse (Buf : Byte_Buffer) return Public_Header
     with Pre => Buf'First = 0 and then Buf'Length >= Header_Length;

   procedure Serialize (H : Public_Header; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Header_Length;

   --  This crate's Phase 1 contract: LAS 1.4, point formats 0..10.
   function Is_Supported (H : Public_Header) return Boolean is
     (H.Version_Major = 1
      and H.Version_Minor = 4
      and H.Point_Format <= 10
      and H.Header_Size >= Header_Length);

end Las_Spot.Header;
