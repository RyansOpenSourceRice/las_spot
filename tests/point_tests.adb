with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Interfaces; use Interfaces;
with Las_Spot.Point_Format_0;
with Las_Spot.Point_Format_1;
with Las_Spot.Point_Format_2;
with Las_Spot.Point_Format_3;
with Las_Spot.Point_Format_4;
with Las_Spot.Point_Format_5;
with Las_Spot.Point_Format_6; use Las_Spot.Point_Format_6;
with Las_Spot.Point_Format_7;
with Las_Spot.Point_Format_8;
with Las_Spot.Point_Format_9;
with Las_Spot.Point_Format_10;
with Las_Spot.Wave_Packet;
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

    function Sample_Wave return Las_Spot.Wave_Packet.Packet is
    begin
       return (Descriptor  => 1,
               Data_Offset => 12_345,
               Data_Size   => 100,
               Location    => 1.5,
               Dx          => 0.5,
               Dy          => -0.5,
               Dz          => 2.0);
    end Sample_Wave;

    procedure Check_Format_4_5
      (T : in out AUnit.Test_Cases.Test_Case'Class)
    is
       pragma Unreferenced (T);
       use Las_Spot.Point_Format_4;
       use Las_Spot.Point_Format_5;
       use Las_Spot.Wave_Packet;
       P4  : constant Point_4 :=
         (Base => (Base => Sample_Base_0, Gps_Time => 1.5),
          Wave => Sample_Wave);
       Buf4 : Byte_Buffer
         (0 .. Las_Spot.Point_Format_4.Record_Length - 1) := [others => 0];
       Back4 : Point_4;
       P5  : constant Point_5 :=
         (Base => (Base => (Base => Sample_Base_0, Gps_Time => 2.5),
                   Red => 1, Green => 2, Blue => 3),
          Wave => Sample_Wave);
       Buf5 : Byte_Buffer
         (0 .. Las_Spot.Point_Format_5.Record_Length - 1) := [others => 0];
       Back5 : Point_5;
    begin
       --  57 bytes: 28 (format 1) + 29 (wave packet).
       --  63 bytes: 34 (format 3) + 29 (wave packet).
       Serialize (P4, Buf4);
       Back4 := Parse (Buf4);
       Assert (Has_Waveform (Back4.Wave), "Waveform present");
       Assert (Back4.Wave.Data_Offset = 12_345, "Wave offset round-trip");
       Assert (Back4.Wave.Data_Size = 100, "Wave size round-trip");
       Assert (Back4.Wave.Location = 1.5, "Wave location round-trip");
       Assert (Back4.Base.Gps_Time = 1.5, "GPS survives wave extension");
       Serialize (P5, Buf5);
       Back5 := Parse (Buf5);
       Assert (Back5.Base.Blue = 3, "RGB survives wave extension");
       Assert (Back5.Wave.Dx = 0.5 and Back5.Wave.Dy = -0.5
         and Back5.Wave.Dz = 2.0, "Wave direction round-trip");
       Assert (not Has_Waveform ((Descriptor  => 0,
                                  Data_Offset => 0,
                                  Data_Size   => 0,
                                  Location    => 0.0,
                                  Dx          => 0.0,
                                  Dy          => 0.0,
                                  Dz          => 0.0)),
         "Zero descriptor means no waveform");
    end Check_Format_4_5;

    procedure Check_Format_9_10
      (T : in out AUnit.Test_Cases.Test_Case'Class)
    is
       pragma Unreferenced (T);
       use Las_Spot.Point_Format_9;
       use Las_Spot.Point_Format_10;
       Base6 : constant Las_Spot.Point_Format_6.Point_6 :=
         (X => 1, Y => 2, Z => 3, Intensity => 4,
          Returns => 16#11#, Flags => 16#22#, Classification => 6,
          User_Data => 0, Scan_Angle => 100, Source_Id => 1,
          Gps_Time => 0.5);
       P9  : constant Point_9 := (Base => Base6, Wave => Sample_Wave);
       Buf9 : Byte_Buffer
         (0 .. Las_Spot.Point_Format_9.Record_Length - 1) := [others => 0];
       Back9 : Point_9;
       P10  : constant Point_10 :=
         (Base => (Base =>
                     (Base => Base6, Red => 100, Green => 200, Blue => 300),
                   Nir => 4_000),
          Wave => Sample_Wave);
       Buf10 : Byte_Buffer
         (0 .. Las_Spot.Point_Format_10.Record_Length - 1) := [others => 0];
       Back10 : Point_10;
    begin
       --  59 bytes: 30 (format 6) + 29 (wave packet).
       --  67 bytes: 38 (format 8) + 29 (wave packet).
       Serialize (P9, Buf9);
       Back9 := Parse (Buf9);
       Assert (Back9.Base.Classification = 6, "Class survives wave");
       Assert (Back9.Wave.Data_Size = 100, "Wave size round-trip");
       Serialize (P10, Buf10);
       Back10 := Parse (Buf10);
       Assert (Back10.Base.Nir = 4_000, "NIR survives wave extension");
       Assert (Back10.Base.Base.Red = 100, "RGB survives nesting");
       Assert (Back10.Wave.Location = 1.5, "Wave location round-trip");
    end Check_Format_9_10;

    overriding procedure Register_Tests (T : in out Test) is
       use Registration;
    begin
       Register_Routine (T, Check_Format_1'Access, "Format 1 GPS");
       Register_Routine (T, Check_Format_2'Access, "Format 2 RGB");
       Register_Routine (T, Check_Format_3'Access, "Format 3 GPS+RGB");
       Register_Routine (T, Check_Format_4_5'Access, "Formats 4/5 waveform");
       Register_Routine (T, Check_Format_6'Access, "Format 6 flags");
       Register_Routine (T, Check_Format_7_8'Access, "Formats 7/8 color+NIR");
       Register_Routine (T, Check_Format_9_10'Access, "Formats 9/10 waveform");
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
