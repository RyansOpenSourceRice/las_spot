with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Interfaces; use Interfaces;
with Las_Spot; use Las_Spot;
with Las_Spot.Evlr;
with Las_Spot.Extra_Bytes;
with Las_Spot.Header;
with Las_Spot.IO;
with Las_Spot.Point_Format_0;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Validate;
with Las_Spot.Vlr;
with Las_Spot.Wkt;

package body Validate_Tests is

   overriding function Name (T : Test) return Message_String is
      pragma Unreferenced (T);
   begin
      return Format ("Validation tests");
   end Name;

   function To_32 (Text : String) return Header.Char_32 is
      Result : Header.Char_32 := [others => ' '];
   begin
      for I in Text'Range loop
         exit when I - Text'First > 31;
         Result (I - Text'First + 1) := Text (I);
      end loop;
      return Result;
   end To_32;

   function Sample_Header return Header.Public_Header is
      H : Header.Public_Header;
   begin
      H.File_Source_Id   := 1;
      H.Global_Encoding  := 1;
      H.Project_Guid     := [others => 0];
      H.Version_Major    := 1;
      H.Version_Minor    := 4;
      H.System_Id        := To_32 ("MARS SYSTEM");
      H.Gen_Software     := To_32 ("las_spot 0.1.0");
      H.Creation_Day     := 333;
      H.Creation_Year    := 2026;
      H.Header_Size      := Header.Header_Length;
      H.Offset_To_Points := Header.Header_Length;
      H.VLR_Count        := 0;
      H.Point_Format     := 0;
      H.Point_Rec_Length := Las_Spot.Point_Format_0.Record_Length;
      H.Legacy_Count     := 2;
      H.Legacy_By_Return := [2, 0, 0, 0, 0];
      H.X_Scale := 0.01;
      H.Y_Scale := 0.01;
      H.Z_Scale := 0.01;
      H.X_Offset := 0.0;
      H.Y_Offset := 0.0;
      H.Z_Offset := 0.0;
      H.X_Max := 100.0;
      H.X_Min := 0.0;
      H.Y_Max := 100.0;
      H.Y_Min := 0.0;
      H.Z_Max := 50.0;
      H.Z_Min := 0.0;
      H.Waveform_Offset := 0;
      H.EVLR_Offset     := 0;
      H.EVLR_Count      := 0;
      H.Point_Count     := 2;
      H.By_Return       := [2, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
      return H;
   end Sample_Header;

   procedure Write_Points
     (Path : String; H : Header.Public_Header; Count : Natural)
   is
      use Las_Spot.Point_Format_0;
      P   : Point_0 :=
        (X => 0, Y => 0, Z => 0, Intensity => 0, Flags => 0,
         Classification => 0, Scan_Angle => 0, User_Data => 0,
         Source_Id => 0);
      Buf : Byte_Buffer (0 .. Record_Length - 1) := [others => 0];
      Ok  : Boolean := True;
   begin
      for I in 1 .. Count loop
         P.X := Integer_32 (I);
         Serialize (P, Buf);
         Ok := Ok
           and Las_Spot.IO.Write_Point_Raw
             (Path, H, Unsigned_64 (I - 1), Buf);
      end loop;
      Assert (Ok, "Points written");
   end Write_Points;

   procedure Check_Valid_File
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path  : constant String := "test_validate.las";
      H     : constant Header.Public_Header := Sample_Header;
      Back  : Header.Public_Header;
      R     : Validate.Report;
      Bytes : Unsigned_64;
   begin
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Write_Points (Path, H, 2);
      Assert (Las_Spot.IO.File_Size (Path, Bytes), "Size readable");
      Assert (Bytes = 375 + 2 * 20, "Size is header + points");
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (Validate.Is_Valid (R), "Valid file passes");
      Assert (Validate.Points_Readable (R), "Points readable");
      Assert (Back.Point_Count = 2, "Header round-trips");
      Assert (not Las_Spot.IO.Validate_File ("no_such_file_xyz.las", Back, R),
        "Missing file fails validation");
   end Check_Valid_File;

   procedure Check_Legacy_Mismatch
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path : constant String := "test_validate_legacy.las";
      H    : Header.Public_Header := Sample_Header;
      Back : Header.Public_Header;
      R    : Validate.Report;
   begin
      H.Legacy_Count := 999;
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Write_Points (Path, H, 2);
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (not Validate.Is_Valid (R), "Legacy mismatch fails");
      Assert (not R.Legacy_Ok, "Legacy flag trips");
      Assert (R.Points_Fit_Ok, "Fit still holds");
   end Check_Legacy_Mismatch;

   procedure Check_Offset_Too_Small
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path : constant String := "test_validate_offset.las";
      H    : Header.Public_Header := Sample_Header;
      Back : Header.Public_Header;
      R    : Validate.Report;
   begin
      H.Offset_To_Points := 100;
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (not R.Offset_Ok, "Offset flag trips");
      Assert (not Validate.Is_Valid (R), "Small offset fails");
   end Check_Offset_Too_Small;

   procedure Check_Points_Dont_Fit
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path : constant String := "test_validate_fit.las";
      H    : Header.Public_Header := Sample_Header;
      Back : Header.Public_Header;
      R    : Validate.Report;
   begin
      H.Point_Count := 1_000_000;
      H.Legacy_Count := 0;
      H.By_Return := [others => 0];
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (not R.Points_Fit_Ok, "Fit flag trips");
      Assert (not Validate.Is_Valid (R), "Oversized count fails");
   end Check_Points_Dont_Fit;

   procedure Write_Laz_File (Path : String; Compressor : Unsigned_16) is
      use Las_Spot.Vlr;
      H       : Header.Public_Header := Sample_Header;
      V       : constant Vlr_Header :=
        (User_Id     => Validate.Laz_User_Id,
         Record_Id   => Validate.Laz_Record_Id,
         Data_Length => 40,
         Description => To_Description ("LAZ special"));
      Vlr_Buf : Byte_Buffer (0 .. Vlr.Header_Length - 1) := [others => 0];
      Pay     : Byte_Buffer (0 .. 39) := [others => 0];
   begin
      H.VLR_Count := 1;
      H.Offset_To_Points := Header.Header_Length + 54 + 40;
      H.Point_Count := 0;
      H.Legacy_Count := 0;
      H.Legacy_By_Return := [others => 0];
      H.By_Return := [others => 0];
      Put_U16 (Pay, 0, Compressor);
      Put_U16 (Pay, 2, 0);
      Pay (4) := 1;
      Pay (5) := 4;
      Put_U16 (Pay, 6, 0);
      Put_U32 (Pay, 8, 0);
      Put_U32 (Pay, 12, 50_000);
      Put_U64 (Pay, 16, 16#FFFF_FFFF_FFFF_FFFF#);
      Put_U64 (Pay, 24, 16#FFFF_FFFF_FFFF_FFFF#);
      Put_U16 (Pay, 32, 1);
      Put_U16 (Pay, 34, 6);
      Put_U16 (Pay, 36, 20);
      Put_U16 (Pay, 38, 2);
      Assert (Las_Spot.IO.Write_Header (Path, H), "LAZ header written");
      Serialize (V, Vlr_Buf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375, Vlr_Buf),
        "LAZ VLR written");
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375 + 54, Pay),
        "LAZ payload written");
   end Write_Laz_File;

   procedure Check_Laz_Detected
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path : constant String := "test_laz.las";
      Back : Header.Public_Header;
      R    : Validate.Report;
   begin
      Write_Laz_File (Path, 2);
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (R.Is_Laz, "LAZ marker found");
      Assert (R.Laz_Info_Ok, "Compressor readable");
      Assert (R.Laz_Compressor = 2, "Compressor is chunked");
      Assert (Validate.Is_Valid (R), "Structure still valid");
      Assert (not Validate.Points_Readable (R), "Points not raw-readable");
      Write_Laz_File (Path, 0);
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (R.Is_Laz, "Marker still found");
      Assert (R.Laz_Compressor = 0, "Compressor is none");
      Assert (Validate.Points_Readable (R), "Uncompressed LAZ reads as LAS");
   end Check_Laz_Detected;

   procedure Write_Eb_File
     (Path      : String;
      Rec       : Unsigned_16;
      Data_Type : Unsigned_8;
      Options   : Unsigned_8)
   is
      use Las_Spot.Vlr;
      H    : Header.Public_Header := Sample_Header;
      V    : constant Vlr_Header :=
        (User_Id     => Lasf_Spec_Id,
         Record_Id   => Extra_Bytes_Record_Id,
         Data_Length => Extra_Bytes.Descriptor_Length,
         Description => To_Description ("extra bytes"));
      D    : constant Extra_Bytes.Descriptor :=
        (Data_Type   => Data_Type,
         Options     => Options,
         Name        => To_Description ("echo width"),
         No_Data_Raw => 0,
         Min_Raw     => 0,
         Max_Raw     => 0,
         Scale       => 0.5,
         Offset      => 0.0,
         Description => To_Description ("test attr"));
      VBuf : Byte_Buffer (0 .. Vlr.Header_Length - 1) := [others => 0];
      PBuf : Byte_Buffer (0 .. Extra_Bytes.Descriptor_Length - 1) :=
        [others => 0];
   begin
      H.VLR_Count := 1;
      H.Offset_To_Points :=
        Header.Header_Length + Vlr.Header_Length
        + Extra_Bytes.Descriptor_Length;
      H.Point_Format := 0;
      H.Point_Rec_Length := Rec;
      H.Legacy_Count := 0;
      H.Legacy_By_Return := [others => 0];
      H.Point_Count := 0;
      H.By_Return := [others => 0];
      Assert (Las_Spot.IO.Write_Header (Path, H), "EB header written");
      Serialize (V, VBuf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375, VBuf), "EB VLR written");
      Extra_Bytes.Serialize (D, PBuf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375 + 54, PBuf),
        "EB payload written");
   end Write_Eb_File;

   procedure Check_Extra_Descriptor
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Extra_Bytes;
      D    : constant Descriptor :=
        (Data_Type   => Float_Type,
         Options     => No_Data_Bit or Scale_Bit,
         Name        => To_Description ("echo width"),
         No_Data_Raw => 16#7FF8_0000_0000_0000#,
         Min_Raw     => 0,
         Max_Raw     => 0,
         Scale       => 0.5,
         Offset      => 0.0,
         Description => To_Description ("test attr"));
      Buf  : Byte_Buffer (0 .. Descriptor_Length - 1) := [others => 0];
      Back : Descriptor;
   begin
      Assert (Type_Size (Float_Type) = 4, "Float is 4 bytes");
      Assert (Type_Size (Double_Type) = 8, "Double is 8 bytes");
      Assert (Type_Size (11) = 0, "Deprecated types unmeasurable");
      --  192 bytes per R15 section 4.3; pinned by the offsets below.
      Serialize (D, Buf);
      Back := Parse (Buf);
      Assert (Back.Data_Type = Float_Type, "Type round-trips");
      Assert (Description_Text (Back.Name) = "echo width",
        "Name round-trips");
      Assert (Has_No_Data (Back) and Has_Scale (Back), "Option bits set");
      Assert (not Has_Min (Back) and not Has_Offset (Back),
        "Option bits clear");
      Assert (Back.No_Data_Raw = 16#7FF8_0000_0000_0000#,
        "No-data bits round-trip");
      Assert (Back.Scale = 0.5 and Back.Offset = 0.0,
        "Scale/offset round-trip");
      Assert (Described_Size (Back) = 4, "Float describes 4 bytes");
      Assert (Undocumented_Size
        ((Data_Type   => Undocumented_Type,
          Options     => 7,
          Name        => To_Description ("raw"),
          No_Data_Raw => 0,
          Min_Raw     => 0,
          Max_Raw     => 0,
          Scale       => 0.0,
          Offset      => 0.0,
          Description => To_Description ("u"))) = 7,
        "Undocumented size rides in options");
      Assert (Payload_Complete (384), "Two descriptors complete");
      Assert (not Payload_Complete (100), "Short payload incomplete");
   end Check_Extra_Descriptor;

   procedure Check_Extra_Mismatch
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Extra_Bytes;
      Back : Header.Public_Header;
      R    : Validate.Report;
   begin
      Write_Eb_File ("test_extra_bad.las", 20,
        Float_Type, No_Data_Bit or Scale_Bit);
      Assert (Las_Spot.IO.Validate_File ("test_extra_bad.las", Back, R),
        "Validation ran");
      Assert (not R.Extra_Ok, "Over-description trips Extra flag");
      Assert (R.Length_Ok, "Length still fine in isolation");
      Assert (not Validate.Is_Valid (R), "Mismatch fails validation");
      Write_Eb_File ("test_extra_ok.las", 24,
        Float_Type, No_Data_Bit or Scale_Bit);
      Assert (Las_Spot.IO.Validate_File ("test_extra_ok.las", Back, R),
        "Validation ran");
      Assert (R.Extra_Ok, "Exact description passes");
      Assert (Validate.Is_Valid (R), "Matching file valid");
      Assert (Validate.Points_Readable (R), "Points readable");
      Write_Eb_File ("test_extra_undoc.las", 24,
        Undocumented_Type, 4);
      Assert (Las_Spot.IO.Validate_File ("test_extra_undoc.las", Back, R),
        "Validation ran");
      Assert (R.Extra_Ok, "Undocumented bytes accounted");
      Assert (Validate.Is_Valid (R), "Undocumented file valid");
   end Check_Extra_Mismatch;

   procedure Check_Streaming_Points
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path : constant String := "test_stream.las";
      H    : Header.Public_Header := Sample_Header;
      Back : Header.Public_Header;
      R    : Validate.Report;
      Buf  : Byte_Buffer (0 .. 59) := [others => 0];
      Got  : Natural;
   begin
      H.Point_Count := 5;
      H.Legacy_Count := 5;
      H.Legacy_By_Return := [5, 0, 0, 0, 0];
      H.By_Return :=
        [5, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Write_Points (Path, H, 5);
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (Validate.Is_Valid (R), "Stream file valid");
      Assert (Las_Spot.IO.Read_Points_Raw (Path, Back, 1, Buf, Got),
        "Middle chunk reads");
      Assert (Got = 3, "Three points fit in 60 bytes");
      Assert (Get_I32 (Buf, 0) = 2, "First streamed X is 2");
      Assert (Get_I32 (Buf, 20) = 3, "Second streamed X is 3");
      Assert (Get_I32 (Buf, 40) = 4, "Third streamed X is 4");
      Assert (Las_Spot.IO.Read_Points_Raw (Path, Back, 4, Buf, Got),
        "Tail chunk reads");
      Assert (Got = 1 and Get_I32 (Buf, 0) = 5, "Last point is 5");
      Assert (Las_Spot.IO.Read_Points_Raw (Path, Back, 5, Buf, Got),
        "Past-end reads true");
      Assert (Got = 0, "Past-end yields zero points");
      declare
         Small : Byte_Buffer (0 .. 9) := [others => 0];
      begin
         Assert (not Las_Spot.IO.Read_Points_Raw (Path, Back, 0, Small, Got),
           "Undersized buffer fails");
      end;
   end Check_Streaming_Points;

   procedure Check_Streaming_Evlr
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Evlr;
      Path    : constant String := "test_stream_evlr.las";
      H       : Header.Public_Header := Sample_Header;
      V       : constant Evlr_Header :=
        (User_Id     => To_User_Id ("test"),
         Record_Id   => 1,
         Data_Length => 200,
         Description => To_Description ("stream me"));
      Back    : Header.Public_Header;
      R       : Validate.Report;
      Hdr_Buf : Byte_Buffer (0 .. Evlr.Header_Length - 1) := [others => 0];
      Sent    : Byte_Buffer (0 .. 199) := [others => 0];
      Got_All : Byte_Buffer (0 .. 199) := [others => 0];
      Chunk   : Byte_Buffer (0 .. 63) := [others => 0];
      Got     : Natural;
      Cursor  : Unsigned_64 := 0;
   begin
      H.VLR_Count := 0;
      H.Offset_To_Points := Header.Header_Length;
      H.Point_Format := 0;
      H.Point_Rec_Length := Las_Spot.Point_Format_0.Record_Length;
      H.Point_Count := 0;
      H.Legacy_Count := 0;
      H.Legacy_By_Return := [others => 0];
      H.By_Return := [others => 0];
      H.EVLR_Offset := Header.Header_Length;
      H.EVLR_Count := 1;
      for I in Sent'Range loop
         Sent (I) := Byte (I mod 256);
      end loop;
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Serialize (V, Hdr_Buf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375, Hdr_Buf),
        "EVLR header written");
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375 + 60, Sent),
        "EVLR payload written");
      Assert (Las_Spot.IO.Validate_File (Path, Back, R), "Validation ran");
      Assert (Validate.Is_Valid (R), "EVLR file valid");
      Assert (R.Evlr_Chain_Ok, "EVLR chain holds");
      while Cursor < 200 loop
         Assert (Las_Spot.IO.Read_Evlr_Data_Chunk
           (Path, Back, 0, Cursor, Chunk, Got), "Chunk reads");
         Assert (Got > 0, "Chunk non-empty");
         Got_All (Natural (Cursor) .. Natural (Cursor) + Got - 1) :=
           Chunk (0 .. Got - 1);
         Cursor := Cursor + Unsigned_64 (Got);
      end loop;
      Assert (Cursor = 200, "Whole payload streamed");
      Assert (Got_All = Sent, "Streamed bytes match");
      Assert (Las_Spot.IO.Read_Evlr_Data_Chunk (Path, Back, 0, 200, Chunk, Got),
        "End offset reads true");
      Assert (Got = 0, "End offset yields zero bytes");
      Assert (not Las_Spot.IO.Read_Evlr_Data_Chunk
        (Path, Back, 0, 201, Chunk, Got), "Past-end fails");
   end Check_Streaming_Evlr;

   function Wire_Size (Format : Unsigned_8; Rec : Unsigned_16) return Boolean;

   procedure Check_Wire_Sizes
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
   begin
      --  Wire byte counts pin the Min_Record_Length table end to end:
      --  format -> header -> file bytes -> File_Size -> Validate.
      Assert (Wire_Size (4, 57), "Format 4 spans 57 wire bytes");
      Assert (Wire_Size (5, 63), "Format 5 spans 63 wire bytes");
      Assert (Wire_Size (9, 59), "Format 9 spans 59 wire bytes");
      Assert (Wire_Size (10, 67), "Format 10 spans 67 wire bytes");
      Assert (not Wire_Size (4, 56), "Short format-4 record rejected");
   end Check_Wire_Sizes;

    function Wire_Size (Format : Unsigned_8; Rec : Unsigned_16) return Boolean
    is
       --  PDRF 6-10 require a WKT CRS (R15 Table 2), so those wire
       --  files carry a minimal WKT VLR to stay fully valid.
       Need_Wkt  : constant Boolean := Format >= 6;
       Wkt_Pay   : constant Natural := (if Need_Wkt then 12 else 0);
       Vlr_Bytes : constant Natural :=
         (if Need_Wkt then Vlr.Header_Length + Wkt_Pay else 0);
       Points_At : constant Unsigned_64 :=
         375 + Unsigned_64 (Vlr_Bytes);
       Path : constant String := "test_wire.las";
       H    : Header.Public_Header := Sample_Header;
       Back : Header.Public_Header;
       R    : Validate.Report;
       One  : constant Byte_Buffer (0 .. 255) := [others => 0];
       Bytes : Unsigned_64;
    begin
       H.Point_Format := Format;
       H.Point_Rec_Length := Rec;
       H.Offset_To_Points := Unsigned_32 (Points_At);
       H.Point_Count := 1;
       H.Legacy_Count := 1;
       H.Legacy_By_Return := [1, 0, 0, 0, 0];
       H.By_Return := [1, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
       if Need_Wkt then
          H.VLR_Count := 1;
          H.Global_Encoding :=
            H.Global_Encoding + Wkt.Wkt_Encoding_Bit;
       end if;
       if not Las_Spot.IO.Write_Header (Path, H) then
          return False;
       end if;
       if Need_Wkt then
          declare
             V : constant Vlr.Vlr_Header :=
               (User_Id     => Vlr.Lasf_Projection_Id,
                Record_Id   => Vlr.Wkt_Record_Id,
                Data_Length => Unsigned_16 (Wkt_Pay),
                Description => To_Description ("crs"));
             VBuf : Byte_Buffer (0 .. Vlr.Header_Length - 1) :=
               [others => 0];
             WPay : constant Byte_Buffer (0 .. 11) :=
               [71, 69, 79, 71, 67, 83, 91, 34, 120, 34, 93, 0];
          begin
             Vlr.Serialize (V, VBuf);
             if not Las_Spot.IO.Write_Raw_At (Path, 375, VBuf) then
                return False;
             end if;
             if not Las_Spot.IO.Write_Raw_At (Path, 375 + 54, WPay) then
                return False;
             end if;
          end;
       end if;
       if not Las_Spot.IO.Write_Point_Raw
         (Path, H, 0, One (0 .. Natural (Rec) - 1))
       then
          return False;
       end if;
       if not Las_Spot.IO.File_Size (Path, Bytes) then
          return False;
       end if;
       if Bytes /= Points_At + Unsigned_64 (Rec) then
          return False;
       end if;
       if not Las_Spot.IO.Validate_File (Path, Back, R) then
          return False;
       end if;
       return Validate.Is_Valid (R);
    end Wire_Size;

   overriding procedure Register_Tests (T : in out Test) is
      use Registration;
   begin
      Register_Routine (T, Check_Valid_File'Access, "Valid file passes");
      Register_Routine (T, Check_Wire_Sizes'Access, "Wire sizes");
      Register_Routine (T, Check_Legacy_Mismatch'Access, "Legacy mismatch");
      Register_Routine (T, Check_Offset_Too_Small'Access, "Small offset");
      Register_Routine (T, Check_Points_Dont_Fit'Access, "Oversized count");
      Register_Routine (T, Check_Laz_Detected'Access, "LAZ marker");
      Register_Routine (T, Check_Extra_Descriptor'Access, "EB descriptor");
      Register_Routine (T, Check_Extra_Mismatch'Access, "EB mismatch");
      Register_Routine (T, Check_Streaming_Points'Access, "Point streaming");
      Register_Routine (T, Check_Streaming_Evlr'Access, "EVLR streaming");
   end Register_Tests;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      use AUnit.Test_Suites;
      Result : constant Access_Test_Suite := New_Suite;
      pragma Warnings (Off, "use of an anonymous access type allocator");
   begin
      Result.Add_Test (new Test);
      return Result;
   end Suite;

end Validate_Tests;
