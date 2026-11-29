with AUnit; use AUnit;
with AUnit.Test_Cases;
with AUnit.Test_Suites;

--  Round-trip + accessor checks for PDRF 1/2/3 and 6/7/8.
--  All vectors hand-built; no real LiDAR data, no secrets.
package Point_Tests is

   type Test is new AUnit.Test_Cases.Test_Case with null record;

   overriding procedure Register_Tests (T : in out Test);

   overriding function Name (T : Test) return Message_String;

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Point_Tests;
