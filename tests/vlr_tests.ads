with AUnit; use AUnit;
with AUnit.Test_Cases;
with AUnit.Test_Suites;

--  VLR/EVLR header checks, GeoTIFF + WKT payload views, plus
--  full file-layout E2Es, all hand-built.
package Vlr_Tests is

   type Test is new AUnit.Test_Cases.Test_Case with null record;

   overriding procedure Register_Tests (T : in out Test);

   overriding function Name (T : Test) return Message_String;

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Vlr_Tests;
