with AUnit; use AUnit;
with AUnit.Test_Cases;
with AUnit.Test_Suites;

--  Fuzz-corpus harness: every seed in fuzz/seeds must be handled
--  without an escaping exception. Survival is the assertion; the
--  SPECIFICATION no-raise contract depends on it.
package Fuzz_Tests is

   type Test is new AUnit.Test_Cases.Test_Case with null record;

   overriding procedure Register_Tests (T : in out Test);

   overriding function Name (T : Test) return Message_String;

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end Fuzz_Tests;
