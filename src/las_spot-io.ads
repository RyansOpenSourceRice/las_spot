with Interfaces; use Interfaces;
with Las_Spot.Evlr;
with Las_Spot.Header;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Validate;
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

   --  Reads the payload of the Index-th VLR into the front of Buf.
   --  Buf must hold at least Data_Length bytes; False otherwise.
   function Read_Vlr_Data
     (Path  : String;
      H     : Header.Public_Header;
      Index : Natural;
      Buf   : in out Byte_Buffer) return Boolean;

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

    --  Size of the file in bytes. False (Bytes = 0) when the file
    --  cannot be opened.
    function File_Size
      (Path : String; Bytes : out Unsigned_64) return Boolean;

    --  Whole-file structural validation: header contract, legacy /
    --  64-bit count consistency, point-block fit, VLR/EVLR chain
    --  geometry, LAZ-marker scan. Returns True when validation RAN
    --  (header parsed); the verdict is Validate.Is_Valid (R).
    --  Returns False only when the file is missing, truncated, or
    --  has a bad signature; then H and R are meaningless.
    function Validate_File
      (Path : String;
       H    : out Header.Public_Header;
       R    : out Validate.Report) return Boolean;

    --  Reads up to Buf capacity in whole points starting at First.
    --  True = position valid; Got points copied (0 at clean EOF).
    --  False = zero record length, undersized buffer, bad offset.
    --  Prefer Buf sizes >= 1 MiB: each call opens the file.
    function Read_Points_Raw
      (Path  : String;
       H     : Header.Public_Header;
       First : Unsigned_64;
       Buf   : in out Byte_Buffer;
       Got   : out Natural) return Boolean;

    --  Payload slice of the Index-th VLR at payload offset From.
    --  True = position valid; Got bytes copied (0 at clean EOF).
    --  Lets callers stream payloads larger than memory.
    function Read_Vlr_Data_Chunk
      (Path  : String;
       H     : Header.Public_Header;
       Index : Natural;
       From  : Unsigned_64;
       Buf   : in out Byte_Buffer;
       Got   : out Natural) return Boolean;

    --  Payload slice of the Index-th EVLR at payload offset From.
    --  Same contract as Read_Vlr_Data_Chunk; the reason streaming
    --  exists, since EVLR payloads can be gigabytes.
    function Read_Evlr_Data_Chunk
      (Path  : String;
       H     : Header.Public_Header;
       Index : Natural;
       From  : Unsigned_64;
       Buf   : in out Byte_Buffer;
       Got   : out Natural) return Boolean;

    --  Whole points that fit in Buf_Size bytes under H.
    function Points_That_Fit
      (H : Header.Public_Header; Buf_Size : Natural) return Natural;

end Las_Spot.IO;
