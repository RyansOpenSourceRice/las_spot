with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  Extra Bytes VLR descriptors (LAS 1.4-R15 section 4.3).
--  Payload of the LASF_Spec / record-4 VLR: one 192-byte descriptor
--  per user-defined attribute appended past the base point record.
--  Names reuse the 32-byte NUL-padded field helpers from Types.
package Las_Spot.Extra_Bytes
  with SPARK_Mode => On
is
   Descriptor_Length : constant := 192;

   --  Data type codes (R15 Table 24).
   Undocumented_Type : constant := 0;
   UChar_Type        : constant := 1;
   Char_Type         : constant := 2;
   UShort_Type       : constant := 3;
   Short_Type        : constant := 4;
   ULong_Type        : constant := 5;
   Long_Type         : constant := 6;
   ULongLong_Type    : constant := 7;
   LongLong_Type     : constant := 8;
   Float_Type        : constant := 9;
   Double_Type       : constant := 10;

   --  Disk size of a value of the given type. Zero for undocumented
   --  (size rides in Options), deprecated (11-30) and reserved types.
   function Type_Size (Data_Type : Unsigned_8) return Natural is
     (case Data_Type is
        when 1 | 2 => 1,
        when 3 | 4 => 2,
        when 5 | 6 | 9 => 4,
        when 7 | 8 | 10 => 8,
        when others => 0);

   --  Options bits (R15 Table 25).
   No_Data_Bit : constant := 16#01#;
   Min_Bit     : constant := 16#02#;
   Max_Bit     : constant := 16#04#;
   Scale_Bit   : constant := 16#08#;
   Offset_Bit  : constant := 16#10#;

   --  Exact structural maximum: 341 * 192 = 65_472 fits the
   --  largest VLR payload (65_535 bytes); 342 never fits.
   Max_Descriptors : constant := 341;

   type Descriptor is record
      Data_Type   : Unsigned_8;
      Options     : Unsigned_8;
      Name        : Description_32;
      No_Data_Raw : Unsigned_64;
      Min_Raw     : Unsigned_64;
      Max_Raw     : Unsigned_64;
      Scale       : IEEE_Float_64;
      Offset      : IEEE_Float_64;
      Description : Description_32;
   end record;

   function Has_No_Data (D : Descriptor) return Boolean is
     ((D.Options and No_Data_Bit) /= 0);

   function Has_Min (D : Descriptor) return Boolean is
     ((D.Options and Min_Bit) /= 0);

   function Has_Max (D : Descriptor) return Boolean is
     ((D.Options and Max_Bit) /= 0);

   function Has_Scale (D : Descriptor) return Boolean is
     ((D.Options and Scale_Bit) /= 0);

   function Has_Offset (D : Descriptor) return Boolean is
     ((D.Options and Offset_Bit) /= 0);

   function Is_Undocumented (D : Descriptor) return Boolean is
     (D.Data_Type = Undocumented_Type);

   --  Byte count for an undocumented descriptor (R15: the Options
   --  field stores the number of undocumented bytes).
   function Undocumented_Size (D : Descriptor) return Natural is
     (if Is_Undocumented (D) then Natural (D.Options) else 0);

   --  Point-record bytes this descriptor accounts for.
   function Described_Size (D : Descriptor) return Natural is
     (if Is_Undocumented (D) then Undocumented_Size (D)
      else Type_Size (D.Data_Type));

   --  Whole descriptors in a payload of Len bytes (truncation guard).
   function Descriptor_Count (Len : Natural) return Natural is
     (Len / Descriptor_Length);

   --  Payload holds only whole descriptors and fits our count cap.
   function Payload_Complete (Len : Natural) return Boolean is
     (Len mod Descriptor_Length = 0
      and then Descriptor_Count (Len) <= Max_Descriptors);

   function Parse (Buf : Byte_Buffer) return Descriptor
     with Pre => Buf'First = 0 and then Buf'Length >= Descriptor_Length;

   procedure Serialize (D : Descriptor; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Descriptor_Length;

end Las_Spot.Extra_Bytes;
