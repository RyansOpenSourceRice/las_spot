with AUnit.Test_Suites;

--  Combined suite: header tests plus point-format tests.
package All_Suites is

   function Suite return AUnit.Test_Suites.Access_Test_Suite;

end All_Suites;
