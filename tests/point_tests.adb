with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Interfaces; use Interfaces;
with Las_Spot.Point_Format_0;
with Las_Spot.Point_Format_1;
with Las_Spot.Point_Format_2;
with Las_Spot.Point_Format_3;
with Las_Spot.Point_Format_6; use Las_Spot.Point_Format_6;
with Las_Spot.Point_Format_7;
with Las_Spot.Point_Format_8;
with Las_Spot.Types; use Las_Spot.Types;

package body Point_Tests is

   overriding function Name (T : Test) return Message_String is
      pragma Unreferenced (T);
   begin
      return Format ("Point format tests");
   end Name;

   function Sample_Base_0 return Las_Spot.Point_Format_0.Point_0 is
      use Las_Spot.Point_Format_0;
      P : Point_0 :=
        (X => 1_000, Y => -2_000, Z => 300, Intensity => 100,
         Flags => 0, Classification => 2, Scan_Angle => 3,
         User_Data => 0, Source_Id => 9);
   begin
      P := With_Flags (P, 2, 3, Scan_Dir => False, Edge => True);
      return P;
   end Sample_Base_0;

   procedure Check_Format_1
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Point_Format_1;
      P   : constant Point_1 := (Base => Sample_Base_0, Gps_Time => 1.5);
      Buf : Byte_Buffer
        (0 .. Las_Spot.Point_Format_1.Record_Length - 1) := [others => 0];
      Back : Point_1;
   begin
      Serialize (P, Buf);
      Back := Parse (Buf);
      Assert (Back.Gps_Time = 1.5, "GPS time round-trip");
      Assert (Back.Base.X = 1_000, "Base X survives GPS extension");
   end Check_Format_1;

   procedure Check_Format_2
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Point_Format_2;
      P   : constant Point_2 :=
        (Base => Sample_Base_0, Red => 10, Green => 20, Blue => 30);
      Buf : Byte_Buffer
        (0 .. Las_Spot.Point_Format_2.Record_Length - 1) := [others => 0];
      Back : Point_2;
   begin
      Serialize (P, Buf);
      Back := Parse (Buf);
      Assert (Back.Red = 10 and Back.Green = 20 and Back.Blue = 30,
        "RGB round-trip");
   end Check_Format_2;

   procedure Check_Format_3
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Point_Format_3;
      P   : constant Point_3 :=
        (Base => (Base => Sample_Base_0, Gps_Time => 2.5),
         Red => 1, Green => 2, Blue => 3);
      Buf : Byte_Buffer
        (0 .. Las_Spot.Point_Format_3.Record_Length - 1) := [others => 0];
      Back : Point_3;
   begin
      Serialize (P, Buf);
      Back := Parse (Buf);
      Assert (Back.Base.Gps_Time = 2.5, "GPS time survives RGB extension");
      Assert (Back.Blue = 3, "Blue round-trip");
   end Check_Format_3;

   procedure Check_Format_6
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      P   : Point_6 :=
        (X => -7, Y => 8, Z => -9, Intensity => 11,
         Returns => 0, Flags => 0, Classification => 5,
         User_Data => 1, Scan_Angle => -300, Source_Id => 4,
         Gps_Time => 3.25);
      Buf : Byte_Buffer
        (0 .. Las_Spot.Point_Format_6.Record_Length - 1) := [others => 0];
      Back : Point_6;
   begin
      P.Returns :=
        Compose_Returns (Return_Num => 9, Num_Returns => 12);
      P.Flags :=
        Compose_Flags (Class_Flags => 8, Channel => 2,
                       Scan_Dir => True, Edge => False);
      Serialize (P, Buf);
      Back := Parse (Buf);
      Assert (Return_Number (Back) = 9, "4-bit return number");
      Assert (Number_Of_Returns (Back) = 12, "4-bit return count");
      Assert (Classification_Flags (Back) = 8, "Classification flags");
      Assert (Scanner_Channel (Back) = 2, "Scanner channel");
      Assert (Scan_Direction (Back), "Scan direction set");
      Assert (not Edge_Of_Flight_Line (Back), "Edge clear");
      Assert (Back.Scan_Angle = -300, "16-bit scan angle");
      Assert (Back.Gps_Time = 3.25, "GPS time round-trip");
   end Check_Format_6;

   procedure Check_Format_7_8
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Las_Spot.Point_Format_7;
      use Las_Spot.Point_Format_8;
      P7  : constant Point_7 :=
        (Base =>
           (X => 1, Y => 2, Z => 3, Intensity => 4,
            Returns => 16#21#, Flags => 16#48#, Classification => 6,
            User_Data => 0, Scan_Angle => 100, Source_Id => 1,
            Gps_Time => 0.5),
         Red => 100, Green => 200, Blue => 300);
      P8  : constant Point_8 := (Base => P7, Nir => 4_000);
      Buf : Byte_Buffer
        (0 .. Las_Spot.Point_Format_8.Record_Length - 1) := [others => 0];
      Back : Point_8;
   begin
      Serialize (P8, Buf);
      Back := Parse (Buf);
      Assert (Back.Base.Red = 100, "RGB survives NIR extension");
      Assert (Back.Nir = 4_000, "NIR round-trip");
      Assert (Back.Base.Base.Classification = 6, "Class survives nesting");
   end Check_Format_7_8;

   overriding procedure Register_Tests (T : in out Test) is
      use Registration;
   begin
      Register_Routine (T, Check_Format_1'Access, "Format 1 GPS");
      Register_Routine (T, Check_Format_2'Access, "Format 2 RGB");
      Register_Routine (T, Check_Format_3'Access, "Format 3 GPS+RGB");
      Register_Routine (T, Check_Format_6'Access, "Format 6 flags");
      Register_Routine (T, Check_Format_7_8'Access, "Formats 7/8 color+NIR");
   end Register_Tests;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      use AUnit.Test_Suites;
      Result : constant Access_Test_Suite := New_Suite;
      pragma Warnings (Off, "use of an anonymous access type allocator");
   begin
      Result.Add_Test (new Test);
      return Result;
   end Suite;

end Point_Tests;
