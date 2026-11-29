with Ada.Directories;
with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Interfaces; use Interfaces;
with Las_Spot; use Las_Spot;
with Las_Spot.Header; use type Las_Spot.Header.Char_32;
with Las_Spot.IO;
with Las_Spot.Point_Format_0;
with Las_Spot.Types; use Las_Spot.Types;

package body Header_Tests is

   overriding function Name (T : Test) return Message_String is
      pragma Unreferenced (T);
   begin
      return Format ("LAS core tests");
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

   function Serialized (H : Header.Public_Header) return Byte_Buffer is
      Buf : Byte_Buffer (0 .. Header.Header_Length - 1) := [others => 0];
   begin
      Header.Serialize (H, Buf);
      return Buf;
   end Serialized;

   procedure Check_Signature
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Buf : constant Byte_Buffer := Serialized (Sample_Header);
   begin
      Assert (Header.Valid_Signature (Buf), "LASF signature accepted");
   end Check_Signature;

   procedure Check_Reject_Bad_Signature
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Buf : Byte_Buffer := Serialized (Sample_Header);
   begin
      Buf (0) := Character'Pos ('X');
      Assert (not Header.Valid_Signature (Buf), "Bad signature rejected");
   end Check_Reject_Bad_Signature;

   procedure Check_Header_Round_Trip
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      H     : constant Header.Public_Header := Sample_Header;
      Again : constant Header.Public_Header :=
        Header.Parse (Serialized (H));
   begin
      Assert (Header.Is_Supported (Again), "Sample header supported");
      Assert (Serialized (Again) = Serialized (H), "Header round-trip stable");
      Assert (Again.System_Id = To_32 ("MARS SYSTEM"),
        "Interior spaces survive round-trip");
   end Check_Header_Round_Trip;

   procedure Check_Point_0_Round_Trip
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Point_Format_0;
      P   : Point_0 :=
        (X => -12_345, Y => 67_890, Z => -3, Intensity => 1_000,
         Flags => 0, Classification => 2, Scan_Angle => -5,
         User_Data => 7, Source_Id => 42);
      Buf : Byte_Buffer (0 .. Record_Length - 1) := [others => 0];
      Back : Point_0;
   begin
      P := With_Flags (P, 1, 2, Scan_Dir => True, Edge => False);
      Serialize (P, Buf);
      Back := Parse (Buf);
      Assert (Back.X = P.X and Back.Y = P.Y and Back.Z = P.Z,
        "Point coordinates round-trip");
      Assert (Return_Number (Back) = 1, "Return number bit field");
      Assert (Number_Of_Returns (Back) = 2, "Return count bit field");
      Assert (Scan_Direction (Back), "Scan direction bit");
      Assert (not Edge_Of_Flight_Line (Back), "Edge bit clear");
      Assert (Back.Classification = 2, "Classification round-trip");
   end Check_Point_0_Round_Trip;

   procedure Check_E2E_File
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      Path : constant String := "test_e2e_header.las";
      H    : constant Header.Public_Header := Sample_Header;
      Back : Header.Public_Header;
      Dummy : Header.Public_Header;
   begin
      Assert (Las_Spot.IO.Write_Header (Path, H), "Write header file");
      Assert (Las_Spot.IO.Read_Header (Path, Back), "Read header file");
      Assert (Serialized (Back) = Serialized (H), "E2E bytes identical");
      Assert (not Las_Spot.IO.Read_Header ("no_such_file.las", Dummy),
        "Missing file reported");
      Ada.Directories.Delete_File (Path);
   end Check_E2E_File;

   overriding procedure Register_Tests (T : in out Test) is
   begin
      Registration.Register_Routine
        (T, Check_Signature'Access, "Signature accepted");
      Registration.Register_Routine
        (T, Check_Reject_Bad_Signature'Access, "Bad signature rejected");
      Registration.Register_Routine
        (T, Check_Header_Round_Trip'Access, "Header round-trip");
      Registration.Register_Routine
        (T, Check_Point_0_Round_Trip'Access, "Point format 0 round-trip");
      Registration.Register_Routine
        (T, Check_E2E_File'Access, "E2E file write/read");
   end Register_Tests;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      use AUnit.Test_Suites;
      Result : constant Access_Test_Suite := New_Suite;
      pragma Warnings (Off, "use of an anonymous access type allocator");
   begin
      Result.Add_Test (new Test);
      return Result;
   end Suite;

end Header_Tests;
