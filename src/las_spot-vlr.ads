with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  LAS Variable Length Records (54-byte headers + payload).
--  Offsets follow LAS 1.4-R15 Table 4.
package Las_Spot.Vlr
  with SPARK_Mode => On
is
   Header_Length : constant := 54;

   type Vlr_Header is record
      User_Id     : Types.User_Id;
      Record_Id   : Unsigned_16;
      Data_Length : Unsigned_16;
      Description : Types.Description_32;
   end record;

   --  Well-known user IDs.
   Lasf_Projection_Id : constant Types.User_Id :=
     To_User_Id ("LASF_Projection");
   Lasf_Spec_Id : constant Types.User_Id := To_User_Id ("LASF_Spec");

    --  Well-known record IDs under LASF_Projection.
    Math_Transform_Record_Id : constant := 2_111;
    GeoTiff_Directory_Tag   : constant := 34_735;
   GeoTiff_Doubles_Tag   : constant := 34_736;
   GeoTiff_Ascii_Tag     : constant := 34_737;
   Wkt_Record_Id         : constant := 2_112;

   --  Well-known record ID under LASF_Spec.
   Extra_Bytes_Record_Id : constant := 4;

   function Is_Projection (V : Vlr_Header) return Boolean is
     (V.User_Id = Lasf_Projection_Id);

   function Is_GeoTiff (V : Vlr_Header) return Boolean is
     (Is_Projection (V)
      and (V.Record_Id = GeoTiff_Directory_Tag
        or V.Record_Id = GeoTiff_Doubles_Tag
        or V.Record_Id = GeoTiff_Ascii_Tag));

   --  Byte offset just past this VLR (header + payload).
   function Next_Offset
     (Off : Unsigned_64; Data_Length : Unsigned_16) return Unsigned_64 is
     (Off + Header_Length + Unsigned_64 (Data_Length));

   function Parse (Buf : Byte_Buffer) return Vlr_Header
     with Pre => Buf'First = 0 and then Buf'Length >= Header_Length;

   procedure Serialize (V : Vlr_Header; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Header_Length;

end Las_Spot.Vlr;
