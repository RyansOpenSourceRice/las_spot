with Interfaces; use Interfaces;
with Las_Spot.Evlr;
with Las_Spot.Header;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Vlr;

--  Thin file-system boundary. All parsing stays in SPARK packages;
--  this package only moves bytes between files and buffers.
package Las_Spot.IO
  with SPARK_Mode => Off
is
   --  Reads and validates the 375-byte public header.
   --  Returns True on success (file present, long enough, LASF
   --  signature, supported version/format).
   function Read_Header
     (Path : String; H : out Header.Public_Header) return Boolean;

   --  Writes exactly Header_Length bytes. Overwrites existing files.
   function Write_Header (Path : String; H : Header.Public_Header)
     return Boolean;

   --  Raw byte access at an absolute file offset.
   function Read_Raw_At
     (Path   : String;
      Offset : Unsigned_64;
      Buf    : in out Byte_Buffer) return Boolean;

   function Write_Raw_At
     (Path   : String;
      Offset : Unsigned_64;
      Buf    : Byte_Buffer) return Boolean;

   --  Reads the Index-th VLR header (0-based) by walking the chain
   --  from the end of the public header. False when Index is out of
   --  range or the file is truncated.
   function Read_Vlr_Header
     (Path  : String;
      H     : Header.Public_Header;
      Index : Natural;
      V     : out Vlr.Vlr_Header) return Boolean;

   --  Reads the Index-th EVLR header (0-based) by walking the chain
   --  from EVLR_Offset. LAS 1.4 only; False when out of range.
   function Read_Evlr_Header
     (Path  : String;
      H     : Header.Public_Header;
      Index : Natural;
      V     : out Evlr.Evlr_Header) return Boolean;

   --  Reads one raw point record by header geometry:
   --  Offset_To_Points + Index * Point_Record_Length.
   --  Buf must hold at least Point_Record_Length bytes.
   function Read_Point_Raw
     (Path  : String;
      H     : Header.Public_Header;
      Index : Unsigned_64;
      Buf   : in out Byte_Buffer) return Boolean;

   --  Writes one raw point record at the indexed position.
   --  File must already exist (Write_Header creates it).
   function Write_Point_Raw
     (Path  : String;
      H     : Header.Public_Header;
      Index : Unsigned_64;
      Buf   : Byte_Buffer) return Boolean;

end Las_Spot.IO;
