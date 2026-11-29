with Ada.Directories;
with AUnit.Assertions; use AUnit.Assertions;
with AUnit.Test_Cases; use AUnit.Test_Cases;
with Las_Spot; use Las_Spot;
with Las_Spot.Evlr;
with Las_Spot.Header;
with Las_Spot.IO;
with Las_Spot.Types; use Las_Spot.Types;
with Las_Spot.Validate;
with Las_Spot.Vlr;

package body Fuzz_Tests is

   overriding function Name (T : Test) return Message_String is
      pragma Unreferenced (T);
   begin
      return Format ("Fuzz corpus tests");
   end Name;

   --  Run every public reader over one seed. Any escaping exception
   --  fails the test via AUnit's unexpected-error path; the bounded
   --  asserts pin postconditions, survival is the rest of the check.
   procedure Probe_Seed (Path : String) is
      H     : Header.Public_Header;
      Back  : Header.Public_Header;
      R     : Validate.Report;
      V     : Vlr.Vlr_Header;
      E     : Evlr.Evlr_Header;
      Small : Byte_Buffer (0 .. 63) := [others => 0];
      Got   : Natural;
   begin
      if Las_Spot.IO.Read_Header (Path, H) then
         if Las_Spot.IO.Validate_File (Path, Back, R) then
            null;
         end if;
         if Las_Spot.IO.Read_Vlr_Header (Path, H, 0, V) then
            null;
         end if;
         if Las_Spot.IO.Read_Evlr_Header (Path, H, 0, E) then
            null;
         end if;
         if Las_Spot.IO.Read_Point_Raw (Path, H, 0, Small) then
            null;
         end if;
         if Las_Spot.IO.Read_Points_Raw (Path, H, 0, Small, Got) then
            Assert (Got <= 3, "Chunk bounded for " & Path);
         end if;
         if Las_Spot.IO.Read_Vlr_Data_Chunk (Path, H, 0, 0, Small, Got) then
            Assert (Got <= 64, "VLR slice bounded for " & Path);
         end if;
         if Las_Spot.IO.Read_Evlr_Data_Chunk (Path, H, 0, 0, Small, Got)
         then
            Assert (Got <= 64, "EVLR slice bounded for " & Path);
         end if;
      end if;
   end Probe_Seed;

   procedure Check_Corpus_Safe
     (T : in out AUnit.Test_Cases.Test_Case'Class)
   is
      pragma Unreferenced (T);
      use Ada.Directories;
      Search : Search_Type;
      Count  : Natural := 0;
   begin
      Start_Search
        (Search, "../fuzz/seeds", "*.las",
         [Ordinary_File => True, others => False]);
      while More_Entries (Search) loop
         declare
            Item : Directory_Entry_Type;
         begin
            Get_Next_Entry (Search, Item);
            Probe_Seed (Full_Name (Item));
            Count := Count + 1;
         end;
      end loop;
      End_Search (Search);
      Assert (Count > 0, "Corpus non-empty");
   end Check_Corpus_Safe;

   overriding procedure Register_Tests (T : in out Test) is
      use Registration;
   begin
      Register_Routine (T, Check_Corpus_Safe'Access, "Corpus handled");
   end Register_Tests;

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      use AUnit.Test_Suites;
      Result : constant Access_Test_Suite := New_Suite;
      pragma Warnings (Off, "use of an anonymous access type allocator");
   begin
      Result.Add_Test (new Test);
      return Result;
   end Suite;

end Fuzz_Tests;
