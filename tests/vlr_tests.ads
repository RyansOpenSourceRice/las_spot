with AUnit; use AUnit;
with AUnit.Test_Cases;
with AUnit.Test_Suites;

--  VLR/EVLR header checks plus a full file-layout E2E:
--  header + 2 VLRs + payload + 2 raw points, all hand-built.
package Vlr_Tests is

   type Test is new AUnit.Test_Cases.Test_Case with null record;

   overriding procedure Register_Tests (T : in out Test);

   overriding function Name (T : Test) return Message_String;

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Vlr_Tests;
