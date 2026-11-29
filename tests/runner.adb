with AUnit.Run;
with AUnit.Reporter.Text;
with Header_Tests;

procedure Runner is
   procedure Run_All is new AUnit.Run.Test_Runner (Header_Tests.Suite);
   Reporter : AUnit.Reporter.Text.Text_Reporter;
begin
   Run_All (Reporter);
end Runner;
