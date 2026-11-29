with AUnit.Test_Suites; use AUnit.Test_Suites;
with Fuzz_Tests;
with Header_Tests;
with Point_Tests;
with Validate_Tests;
with Vlr_Tests;

package body All_Suites is

   function Suite return AUnit.Test_Suites.Access_Test_Suite is
      Result : constant Access_Test_Suite := New_Suite;
   begin
      Result.Add_Test (Fuzz_Tests.Suite);
      Result.Add_Test (Header_Tests.Suite);
      Result.Add_Test (Point_Tests.Suite);
      Result.Add_Test (Validate_Tests.Suite);
      Result.Add_Test (Vlr_Tests.Suite);
      return Result;
   end Suite;

end All_Suites;
