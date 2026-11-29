with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Vlr;

--  OGC Coordinate System / Math Transform WKT payloads
--  (LAS 1.4-R15 section 3.2, LASF_Projection records 2112 / 2111).
--  Payloads are NUL-terminated UTF-8 strings; decoding the CRS itself
--  is out of scope, this package only exposes the text plus cheap
--  shape checks (keyword, bracket balance).
package Las_Spot.Wkt
  with SPARK_Mode => On
is
   --  Global Encoding bit 4: CRS lives in WKT (E)VLRs when set,
   --  in GeoTIFF VLRs when clear.
   Wkt_Encoding_Bit : constant := 16#0010#;

   function Uses_Wkt (Global_Encoding : Unsigned_16) return Boolean is
     ((Global_Encoding and Wkt_Encoding_Bit) /= 0);

   function Is_Coordinate_System (V : Vlr.Vlr_Header) return Boolean is
     (V.User_Id = Vlr.Lasf_Projection_Id
      and then V.Record_Id = Vlr.Wkt_Record_Id);

   function Is_Math_Transform (V : Vlr.Vlr_Header) return Boolean is
     (V.User_Id = Vlr.Lasf_Projection_Id
      and then V.Record_Id = Vlr.Math_Transform_Record_Id);

   function Is_Wkt (V : Vlr.Vlr_Header) return Boolean is
     (Is_Coordinate_System (V) or Is_Math_Transform (V));

   --  Payload text up to the first NUL (a missing terminator is
   --  tolerated; non-ASCII bytes pass through uninterpreted).
   function Text (Buf : Byte_Buffer) return String
     with Pre => Buf'First = 0 and then Buf'Length in 1 .. 65_535;

   --  Leading keyword before the first '[', upper-cased
   --  ("" when the text starts with '[' or is empty).
   function Keyword (Wkt_Text : String) return String;

   --  Brackets balance outside quoted strings ("" escapes a quote).
   function Balanced (Wkt_Text : String) return Boolean;

   --  Keyword is a known WKT 1 / WKT 2 CRS root.
   function Known_Crs_Keyword (Wkt_Text : String) return Boolean is
     (Keyword (Wkt_Text) = "GEOGCS"
      or Keyword (Wkt_Text) = "PROJCS"
      or Keyword (Wkt_Text) = "GEOCCS"
      or Keyword (Wkt_Text) = "VERT_CS"
      or Keyword (Wkt_Text) = "COMPD_CS"
      or Keyword (Wkt_Text) = "GEOGCRS"
      or Keyword (Wkt_Text) = "GEODCRS"
      or Keyword (Wkt_Text) = "PROJCRS"
      or Keyword (Wkt_Text) = "VERTCRS"
      or Keyword (Wkt_Text) = "COMPOUNDCRS"
      or Keyword (Wkt_Text) = "ENGCRS"
      or Keyword (Wkt_Text) = "BOUNDCRS");

end Las_Spot.Wkt;
