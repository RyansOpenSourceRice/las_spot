with Ada.Directories;
with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Interfaces; use Interfaces;
with Las_Spot; use Las_Spot;
with Las_Spot.Evlr;
with Las_Spot.Geo_Tiff;
with Las_Spot.Header;
with Las_Spot.IO;
with Las_Spot.Point_Format_0;
with Las_Spot.Point_Format_6;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Validate;
with Las_Spot.Vlr;
with Las_Spot.Wkt;

package body Vlr_Tests is

   overriding function Name (T : Test) return Message_String is
      pragma Unreferenced (T);
   begin
      return Format ("VLR/EVLR tests");
   end Name;

   procedure Check_Vlr_Round_Trip
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Vlr;
      V   : constant Vlr_Header :=
        (User_Id     => Lasf_Projection_Id,
         Record_Id   => GeoTiff_Directory_Tag,
         Data_Length => 100,
         Description => To_Description ("GeoTIFF dir"));
      Buf : Byte_Buffer (0 .. Header_Length - 1) := [others => 0];
      Back : Vlr_Header;
   begin
      Serialize (V, Buf);
      Back := Parse (Buf);
      Assert (Is_Projection (Back), "Projection user ID recognized");
      Assert (Is_GeoTiff (Back), "GeoTIFF record recognized");
      Assert (Back.Data_Length = 100, "Data length round-trip");
      Assert (User_Id_Text (Back.User_Id) = "LASF_Projection",
        "User ID text round-trip");
      Assert (Next_Offset (375, 100) = 375 + 54 + 100,
        "VLR offset math");
   end Check_Vlr_Round_Trip;

   procedure Check_Evlr_Round_Trip
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Evlr;
      V   : constant Evlr_Header :=
        (User_Id     => To_User_Id ("LASF_Spec"),
         Record_Id   => 4,
         Data_Length => 16#1_0000_0000#,
         Description => To_Description ("Extra bytes"));
      Buf : Byte_Buffer (0 .. Header_Length - 1) := [others => 0];
      Back : Evlr_Header;
   begin
      Serialize (V, Buf);
      Back := Parse (Buf);
      Assert (Back.Data_Length = 16#1_0000_0000#,
        "64-bit EVLR length round-trip");
      Assert (Next_Offset (1_000, Back.Data_Length)
        = 1_000 + 60 + 16#1_0000_0000#,
        "EVLR offset math");
   end Check_Evlr_Round_Trip;

   procedure Check_Geo_Keys
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Geo_Tiff;
      Full  : Byte_Buffer (0 .. 15) := [others => 0];
      Short : Byte_Buffer (0 .. 9) := [others => 0];
      Key   : Geo_Key;
   begin
      Put_U16 (Full, 0, 1);
      Put_U16 (Full, 2, 1);
      Put_U16 (Full, 4, 0);
      Put_U16 (Full, 6, 1);
      Put_U16 (Full, 8, GTModelType_Key);
      Put_U16 (Full, 10, 0);
      Put_U16 (Full, 12, 1);
      Put_U16 (Full, 14, Model_Geographic);
      Assert (Key_Count (Full) = 1, "One key advertised");
      Key := Get_Key (Full, 0);
      Assert (Key.Key_Id = GTModelType_Key, "Model type key ID");
      Assert (Key.Tag_Location = 0, "Inline SHORT value");
      Assert (Key.Value_Offset = Model_Geographic, "Geographic model");
      Put_U16 (Short, 6, 5);
      Assert (Key_Count (Short) = 0, "Truncated directory rejected");
   end Check_Geo_Keys;

   procedure Check_Geo_Doubles_Ascii
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Geo_Tiff;
      Dbl : Byte_Buffer (0 .. 15) := [others => 0];
      Asc : constant Byte_Buffer (0 .. 5) :=
        [Character'Pos ('A'), Character'Pos ('|'),
         Character'Pos ('B'), Character'Pos ('|'), 0, 0];
   begin
      Put_F64 (Dbl, 0, 1.5);
      Put_F64 (Dbl, 8, -2.5);
      Assert (Double_Count (Dbl) = 2, "Two doubles");
      Assert (Get_Double (Dbl, 0) = 1.5, "First double");
      Assert (Get_Double (Dbl, 1) = -2.5, "Second double");
      Assert (Ascii_Text (Asc) = "A|B|", "ASCII text");
      Assert (Param_Count ("A|B|") = 2, "Two ASCII params");
      Assert (Param_Count ("") = 0, "Empty params");
   end Check_Geo_Doubles_Ascii;

   procedure Check_E2E_Vlr_Points
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Header;
      use Las_Spot.Geo_Tiff;
      use Las_Spot.Point_Format_0;
      use Las_Spot.Vlr;
      --  Layout: header(375) + VLR0(54) + key dir(16)
      --          + VLR1(54) + point0(20) + point1(20).
      Points_At : constant Unsigned_64 := 375 + 54 + 16 + 54;
      Path      : constant String := "test_e2e_vlr.las";
      H         : constant Public_Header :=
        (File_Source_Id   => 0,
         Global_Encoding  => 0,
         Project_Guid     => [others => 0],
         Version_Major    => 1,
         Version_Minor    => 4,
         System_Id        => [others => ' '],
         Gen_Software     => [others => ' '],
         Creation_Day     => 1,
         Creation_Year    => 2026,
         Header_Size      => Las_Spot.Header.Header_Length,
         Offset_To_Points => Unsigned_32 (Points_At),
         VLR_Count        => 2,
         Point_Format     => 0,
         Point_Rec_Length => Record_Length,
         Legacy_Count     => 2,
         Legacy_By_Return => [others => 0],
         X_Scale => 0.01, Y_Scale => 0.01, Z_Scale => 0.01,
         X_Offset => 0.0, Y_Offset => 0.0, Z_Offset => 0.0,
         X_Max => 1.0, X_Min => 0.0,
         Y_Max => 1.0, Y_Min => 0.0,
         Z_Max => 1.0, Z_Min => 0.0,
         Waveform_Offset => 0,
         EVLR_Offset => 0,
         EVLR_Count => 0,
         Point_Count => 2,
         By_Return => [others => 0]);
      V0 : constant Vlr_Header :=
        (User_Id     => Lasf_Projection_Id,
         Record_Id   => GeoTiff_Directory_Tag,
         Data_Length => 16,
         Description => To_Description ("t0"));
      V1 : constant Vlr_Header :=
        (User_Id     => Lasf_Spec_Id,
         Record_Id   => Extra_Bytes_Record_Id,
         Data_Length => 0,
         Description => To_Description ("t1"));
      Vlr_Buf : Byte_Buffer (0 .. Vlr.Header_Length - 1);
      Key_Dir : Byte_Buffer (0 .. 15) := [others => 0];
      P0      : constant Point_0 :=
        (X => 10, Y => 20, Z => 30, Intensity => 1,
         Flags => 0, Classification => 2, Scan_Angle => 0,
         User_Data => 0, Source_Id => 0);
      P1      : constant Point_0 :=
        (X => -10, Y => -20, Z => -30, Intensity => 2,
         Flags => 0, Classification => 2, Scan_Angle => 0,
         User_Data => 0, Source_Id => 0);
      Pt_Buf  : Byte_Buffer (0 .. Record_Length - 1);
      Got_V   : Vlr_Header;
      Got_H   : Public_Header;
      Got_Pt  : Byte_Buffer (0 .. Record_Length - 1);
   begin
      Assert (Las_Spot.IO.Write_Header (Path, H), "Write header");
      Vlr.Serialize (V0, Vlr_Buf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375, Vlr_Buf), "Write VLR0");
      Put_U16 (Key_Dir, 0, 1);
      Put_U16 (Key_Dir, 2, 1);
      Put_U16 (Key_Dir, 4, 0);
      Put_U16 (Key_Dir, 6, 1);
      Put_U16 (Key_Dir, 8, GTModelType_Key);
      Put_U16 (Key_Dir, 10, 0);
      Put_U16 (Key_Dir, 12, 1);
      Put_U16 (Key_Dir, 14, Model_Geographic);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375 + 54, Key_Dir),
        "Write key directory");
      Vlr.Serialize (V1, Vlr_Buf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375 + 54 + 16, Vlr_Buf),
        "Write VLR1");
      Serialize (P0, Pt_Buf);
      Assert (Las_Spot.IO.Write_Point_Raw (Path, H, 0, Pt_Buf),
        "Write point 0");
      Serialize (P1, Pt_Buf);
      Assert (Las_Spot.IO.Write_Point_Raw (Path, H, 1, Pt_Buf),
        "Write point 1");

      Assert (Las_Spot.IO.Read_Header (Path, Got_H), "Read header");
      Assert (Got_H.VLR_Count = 2, "VLR count survives");
      Assert (Las_Spot.IO.Read_Vlr_Header (Path, Got_H, 0, Got_V),
        "Walk to VLR0");
      Assert (Is_GeoTiff (Got_V), "VLR0 is GeoTIFF");
      Assert (Las_Spot.IO.Read_Vlr_Header (Path, Got_H, 1, Got_V),
        "Walk to VLR1");
      Assert (Got_V.Record_Id = Extra_Bytes_Record_Id, "VLR1 record ID");
      declare
         Dummy_V : Vlr_Header;
      begin
         Assert (not Las_Spot.IO.Read_Vlr_Header (Path, Got_H, 2, Dummy_V),
           "VLR index 2 rejected");
      end;
      declare
         Data : Byte_Buffer (0 .. 15) := [others => 0];
         Key  : Geo_Key;
      begin
         Assert (Las_Spot.IO.Read_Vlr_Data (Path, Got_H, 0, Data),
           "Read VLR0 payload");
         Assert (Key_Count (Data) = 1, "Payload holds one key");
         Key := Get_Key (Data, 0);
         Assert (Key.Key_Id = GTModelType_Key, "Payload key ID");
         Assert (Key.Value_Offset = Model_Geographic, "Payload model");
      end;
      declare
         Empty : Byte_Buffer (0 .. 0) := [others => 0];
      begin
         Assert (Las_Spot.IO.Read_Vlr_Data (Path, Got_H, 1, Empty),
           "Empty payload reads true");
      end;
      Assert (Las_Spot.IO.Read_Point_Raw (Path, Got_H, 0, Got_Pt),
        "Read point 0");
      Assert (Las_Spot.Point_Format_0.Parse (Got_Pt).X = 10, "Point 0 X");
      Assert (Las_Spot.IO.Read_Point_Raw (Path, Got_H, 1, Got_Pt),
        "Read point 1");
      Assert (Las_Spot.Point_Format_0.Parse (Got_Pt).X = -10, "Point 1 X");
      Assert (not Las_Spot.IO.Read_Point_Raw (Path, Got_H, 2, Got_Pt),
        "Point index 2 rejected");
      Ada.Directories.Delete_File (Path);
   end Check_E2E_Vlr_Points;

   procedure Check_Wkt_Text
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Wkt;
      Sample : constant String :=
        "GEOGCS[""GCS_WGS_1984"",DATUM[""D_WGS_1984"","
        & "SPHEROID[""WGS_1984"",6378137.0,298.257223563]],"
        & "PRIMEM[""Greenwich"",0.0],UNIT[""Degree"",0.0174532925199433]]";
      Full   : Byte_Buffer (0 .. 199) := [others => 0];
      Bare   : Byte_Buffer (0 .. 5) := [others => 0];
   begin
      for I in Sample'Range loop
         Full (I - Sample'First) := Character'Pos (Sample (I));
      end loop;
      Assert (Text (Full (0 .. Sample'Length)) = Sample,
        "NUL-terminated text");
      Assert (Text (Full (0 .. Sample'Length - 1)) = Sample,
        "Missing terminator tolerated");
      Assert (Keyword (Sample) = "GEOGCS", "Keyword extracted");
      Assert (Keyword ("") = "", "Empty keyword");
      Assert (Balanced (Sample), "Sample balances");
      Assert (Known_Crs_Keyword (Sample), "GEOGCS known");
      Assert (Known_Crs_Keyword ("PROJCRS[""x""]"), "PROJCRS known");
      Assert (not Known_Crs_Keyword ("LOCAL_CS[""x""]"),
        "LOCAL_CS unknown");
      Assert (not Balanced (Sample (Sample'First .. Sample'Last - 1)),
        "Dropped bracket detected");
      Assert (Balanced ("GEOGCS[""A[B""]"), "Quoted bracket ignored");
      Bare := [71, 69, 79, 0, 0, 0];
      Assert (Text (Bare) = "GEO", "Interior NUL ends text");
   end Check_Wkt_Text;

   procedure Check_E2E_Wkt
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Header;
      use Las_Spot.Vlr;
      use Las_Spot.Wkt;
      Sample : constant String :=
        "GEOGCS[""GCS_WGS_1984"",DATUM[""D_WGS_1984"","
        & "SPHEROID[""WGS_1984"",6378137.0,298.257223563]],"
        & "PRIMEM[""Greenwich"",0.0],UNIT[""Degree"",0.0174532925199433]]";
      Pay_Len : constant Natural := Sample'Length + 1;
      Path    : constant String := "test_e2e_wkt.las";
      H       : Public_Header :=
        (File_Source_Id   => 0,
         Global_Encoding  => Wkt_Encoding_Bit,
         Project_Guid     => [others => 0],
         Version_Major    => 1,
         Version_Minor    => 4,
         System_Id        => [others => ' '],
         Gen_Software     => [others => ' '],
         Creation_Day     => 1,
         Creation_Year    => 2026,
         Header_Size      => Las_Spot.Header.Header_Length,
         Offset_To_Points => 375 + 54 + Unsigned_32 (Pay_Len),
         VLR_Count        => 1,
         Point_Format     => 6,
         Point_Rec_Length =>
           Las_Spot.Point_Format_6.Record_Length,
         Legacy_Count     => 0,
         Legacy_By_Return => [others => 0],
         X_Scale => 0.01, Y_Scale => 0.01, Z_Scale => 0.01,
         X_Offset => 0.0, Y_Offset => 0.0, Z_Offset => 0.0,
         X_Max => 1.0, X_Min => 0.0,
         Y_Max => 1.0, Y_Min => 0.0,
         Z_Max => 1.0, Z_Min => 0.0,
         Waveform_Offset => 0,
         EVLR_Offset => 0,
         EVLR_Count => 0,
         Point_Count => 0,
         By_Return => [others => 0]);
      V    : constant Vlr_Header :=
        (User_Id     => Lasf_Projection_Id,
         Record_Id   => Wkt_Record_Id,
         Data_Length => Unsigned_16 (Pay_Len),
         Description => To_Description ("WGS 84"));
      Vm   : constant Vlr_Header :=
        (User_Id     => Lasf_Projection_Id,
         Record_Id   => Math_Transform_Record_Id,
         Data_Length => 0,
         Description => To_Description ("mt"));
      VBuf : Byte_Buffer (0 .. Vlr.Header_Length - 1) :=
        [others => 0];
      Pay  : Byte_Buffer (0 .. 255) := [others => 0];
      Got  : Byte_Buffer (0 .. 255) := [others => 0];
      Back : Public_Header;
      R    : Validate.Report;
   begin
      Assert (Uses_Wkt (H.Global_Encoding), "WKT bit detected");
      Assert (Is_Coordinate_System (V), "2112 recognized");
      Assert (Is_Wkt (V), "2112 is WKT");
      Assert (not Is_Math_Transform (V), "2112 is not math transform");
      Assert (Is_Math_Transform (Vm), "2111 recognized");
      for I in Sample'Range loop
         Pay (I - Sample'First) := Character'Pos (Sample (I));
      end loop;
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header written");
      Serialize (V, VBuf);
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375, VBuf),
        "WKT VLR written");
      Assert (Las_Spot.IO.Write_Raw_At
        (Path, 375 + 54, Pay (0 .. Pay_Len - 1)), "WKT payload written");
      Assert (Las_Spot.IO.Read_Vlr_Data
        (Path, H, 0, Got (0 .. Pay_Len - 1)), "WKT payload read");
      Assert (Text (Got (0 .. Pay_Len - 1)) = Sample, "WKT text intact");
      Assert (Known_Crs_Keyword (Text (Got (0 .. Pay_Len - 1))),
        "WKT keyword known");
      Assert (Las_Spot.IO.Validate_File (Path, Back, R),
        "Validation ran");
      Assert (Validate.Is_Valid (R), "WKT file valid");
      Assert (R.Crs_Ok, "CRS coherent");
      --  A second WKT (E)VLR is a file error (R15 section 2.2).
      H.VLR_Count := 2;
      H.Offset_To_Points :=
        375 + 2 * 54 + 2 * Unsigned_32 (Pay_Len);
      Assert (Las_Spot.IO.Write_Header (Path, H), "Header rewritten");
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375, VBuf),
        "First WKT VLR written");
      Assert (Las_Spot.IO.Write_Raw_At (Path, 375 + 54,
        Pay (0 .. Pay_Len - 1)), "First payload written");
      Assert (Las_Spot.IO.Write_Raw_At
        (Path, 375 + 54 + Unsigned_64 (Pay_Len), VBuf),
        "Second WKT VLR written");
      Assert (Las_Spot.IO.Write_Raw_At
        (Path, 375 + 2 * 54 + Unsigned_64 (Pay_Len),
         Pay (0 .. Pay_Len - 1)), "Second payload written");
      Assert (Las_Spot.IO.Validate_File (Path, Back, R),
        "Validation ran");
      Assert (not R.Crs_Ok, "Double WKT trips CRS flag");
      Assert (not Validate.Is_Valid (R), "Double WKT fails");
      Ada.Directories.Delete_File (Path);
   end Check_E2E_Wkt;

   overriding procedure Register_Tests (T : in out Test) is
      use Registration;
   begin
      Register_Routine (T, Check_Vlr_Round_Trip'Access, "VLR round-trip");
      Register_Routine (T, Check_Geo_Keys'Access, "GeoTIFF keys");
      Register_Routine
        (T, Check_Geo_Doubles_Ascii'Access, "GeoTIFF doubles+ASCII");
      Register_Routine (T, Check_Wkt_Text'Access, "WKT text");
      Register_Routine (T, Check_E2E_Wkt'Access, "E2E WKT");
      Register_Routine
        (T, Check_Evlr_Round_Trip'Access, "EVLR round-trip");
      Register_Routine
        (T, Check_E2E_Vlr_Points'Access, "E2E VLR + points");
   end Register_Tests;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      use AUnit.Test_Suites;
      Result : constant Access_Test_Suite := New_Suite;
      pragma Warnings (Off, "use of an anonymous access type allocator");
   begin
      Result.Add_Test (new Test);
      return Result;
   end Suite;

end Vlr_Tests;
