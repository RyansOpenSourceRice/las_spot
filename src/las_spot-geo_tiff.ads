with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  GeoTIFF tag payloads carried in LAS VLRs.
--  Layouts follow the public GeoTIFF 1.0 specification:
--  record 34735 holds a key directory, 34736 raw doubles,
--  34737 pipe-separated ASCII parameters.
--  Zero-copy views over the payload buffer; no heap, SPARK clean.
package Las_Spot.Geo_Tiff
  with SPARK_Mode => On
is
   --  One 8-byte key directory entry.
   type Geo_Key is record
      Key_Id       : Unsigned_16;
      Tag_Location : Unsigned_16;
      Count        : Unsigned_16;
      Value_Offset : Unsigned_16;
   end record;

   --  Structural key IDs (full code tables live user-side).
   GTModelType_Key    : constant := 1_024;
   GTRasterType_Key   : constant := 1_025;
   GTCitation_Key     : constant := 1_026;
   GeographicType_Key : constant := 2_048;
   ProjectedCSType_Key : constant := 3_072;

   --  Model types and raster modes.
   Model_Projected  : constant := 1;
   Model_Geographic : constant := 2;
   Model_Geocentric : constant := 3;
   Raster_Area      : constant := 1;
   Raster_Point     : constant := 2;

   --  Number of keys if Buf really holds a directory, else 0.
   function Key_Count (Buf : Byte_Buffer) return Natural
     with Pre => Buf'First = 0 and then Buf'Length >= 8;

   function Get_Key (Buf : Byte_Buffer; Index : Natural) return Geo_Key
     with Pre => Buf'First = 0
       and then Buf'Length >= 8
       and then Index < Key_Count (Buf);

   function Double_Count (Buf : Byte_Buffer) return Natural is
     (Buf'Length / 8);

   function Get_Double
     (Buf : Byte_Buffer; Index : Natural) return IEEE_Float_64
     with Pre => Buf'First = 0
       and then Index <= (Natural'Last - 7) / 8
       and then Index * 8 + 7 < Buf'Length;

   --  ASCII payload as text (trailing NUL stripped).
   function Ascii_Text (Buf : Byte_Buffer) return String
     with Pre => Buf'First = 0 and then Buf'Length in 1 .. 65_535;

   --  Number of '|' separated parameters in Text.
   function Param_Count (Text : String) return Natural;

end Las_Spot.Geo_Tiff;
