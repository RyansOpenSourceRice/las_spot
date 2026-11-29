with Interfaces; use Interfaces;
with Las_Spot.Header;
with Las_Spot.Types; use Las_Spot.Types;

--  Whole-file structural validation for LAS 1.4 files.
--  Pure checks over the parsed header plus file size; the VLR/EVLR
--  chain walk and LAZ-marker scan live in Las_Spot.IO.Validate_File,
--  which refines the two chain fields and the LAZ fields below.
--
--  LAZ detection only: a "laszip encoded" / 22204 VLR marks a file
--  whose point block is compressed (LAZ 1.4 R1, Table 8). Detection
--  keeps raw readers from misdecoding bytes; all decoding lives in
--  the laz_spot sibling crate.
package Las_Spot.Validate
  with SPARK_Mode => On
is
   Laz_User_Id   : constant User_Id := To_User_Id ("laszip encoded");
   Laz_Record_Id : constant := 22_204;

   --  Compressor values (LAZ 1.4 R1 Table 9). Only 0 ("No
   --  Compression", still plain LAS) keeps points raw-readable.
   Laz_No_Compression : constant := 0;

   --  Placeholder when no LAZ VLR payload byte was readable.
   Laz_Compressor_Unknown : constant := 16#FFFF#;

   Max_U32 : constant := 16#FFFF_FFFF#;

   --  Minimum Point Data Record Length per format (base layouts,
   --  before optional extra bytes). Zero means unknown format.
   function Min_Record_Length (Format : Unsigned_8) return Natural is
     (case Format is
        when 0 => 20,
        when 1 => 28,
        when 2 => 26,
        when 3 => 34,
        when 4 => 57,
        when 5 => 63,
        when 6 => 30,
        when 7 => 36,
        when 8 => 38,
        when 9 => 59,
        when 10 => 67,
        when others => 0);

   type Report is record
      Version_Ok     : Boolean;
      Header_Size_Ok : Boolean;
      Offset_Ok      : Boolean;
      Format_Ok      : Boolean;
      Length_Ok      : Boolean;
      Legacy_Ok      : Boolean;
      Points_Fit_Ok  : Boolean;
      Waveform_Ok    : Boolean;
      Evlr_Offset_Ok : Boolean;
      --  Global Encoding: reserved bits clear, waveform location
      --  bits mutually exclusive (R15 section 2.2 / Table 3).
      Encoding_Ok    : Boolean;
      --  CRS coherence: at most one WKT (E)VLR; PDRF 6-10 require
      --  the WKT bit; a set WKT bit promises exactly one WKT (E)VLR
      --  (R15 section 2.2, Table 2). Refined by IO (needs the walks).
      Crs_Ok         : Boolean;
      --  Refined by IO.Validate_File (chain walk); True here means
      --  "no evidence of failure yet".
      Vlr_Chain_Ok  : Boolean;
      Evlr_Chain_Ok : Boolean;
      --  No proven extra-bytes mismatch (R15: a VLR describing more
      --  bytes than points carry is invalid). Refined by IO.
      Extra_Ok      : Boolean;
      --  LAZ marker scan, refined by IO.Validate_File.
      Is_Laz         : Boolean;
      Laz_Info_Ok    : Boolean;
      Laz_Compressor : Unsigned_16;
   end record;

   --  Fresh report before any check ran: nothing passes yet.
   Unchecked : constant Report :=
     (Version_Ok     => False,
      Header_Size_Ok => False,
      Offset_Ok      => False,
      Format_Ok      => False,
      Length_Ok      => False,
      Legacy_Ok      => False,
      Points_Fit_Ok  => False,
      Waveform_Ok    => False,
      Evlr_Offset_Ok => False,
      Encoding_Ok    => False,
      Crs_Ok         => False,
      Vlr_Chain_Ok   => False,
      Evlr_Chain_Ok  => False,
      Extra_Ok       => False,
      Is_Laz         => False,
      Laz_Info_Ok    => False,
      Laz_Compressor => Laz_Compressor_Unknown);

   function Is_Valid (R : Report) return Boolean is
     (R.Version_Ok
      and R.Header_Size_Ok
      and R.Offset_Ok
      and R.Format_Ok
      and R.Length_Ok
      and R.Legacy_Ok
      and R.Points_Fit_Ok
      and R.Waveform_Ok
      and R.Evlr_Offset_Ok
      and R.Encoding_Ok
      and R.Crs_Ok
       and R.Vlr_Chain_Ok
       and R.Evlr_Chain_Ok
       and R.Extra_Ok);

   --  Raw point readers are only meaningful for structurally valid
   --  files whose points are not compressed. A LAZ file with
   --  compressor 0 is still plain LAS, so it stays readable.
   function Points_Readable (R : Report) return Boolean is
     (Is_Valid (R)
      and (not R.Is_Laz
        or (R.Laz_Info_Ok and R.Laz_Compressor = Laz_No_Compression)));

   --  Header + file-size checks. Chain and LAZ fields come back
   --  optimistic (True / absent); IO.Validate_File refines them.
   function Check_Header
     (H : Header.Public_Header; File_Size : Unsigned_64) return Report;

end Las_Spot.Validate;
