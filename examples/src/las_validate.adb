with Ada.Command_Line;
with Ada.Text_IO;
with Las_Spot.Header;
with Las_Spot.IO;
with Las_Spot.Types;
with Las_Spot.Validate;
with Validate_Flags;

--  las_validate FILE... — exit-code validator for scripts and CI.
--  Prints one line per file; exit 0 when every file is valid,
--  1 when any file is invalid or unreadable, 2 on missing arguments.
procedure Las_Validate is
   use Ada.Text_IO;

   Code : Ada.Command_Line.Exit_Status := 0;

   procedure Check (Path : String) is
      H    : Las_Spot.Header.Public_Header;
      R    : Las_Spot.Validate.Report;
      Sig  : Las_Spot.Types.Byte_Buffer (0 .. 3) := [others => 0];
   begin
      if not Las_Spot.IO.Read_Header (Path, H) then
         --  Distinguish "not a LAS file" from "LAS we cannot use".
         if Las_Spot.IO.Read_Raw_At (Path, 0, Sig)
           and then Las_Spot.Header.Valid_Signature (Sig)
         then
            Put_Line (Path & ": UNSUPPORTED");
         else
            Put_Line (Path & ": UNREADABLE");
         end if;
         Code := 1;
         return;
      end if;
      if not Las_Spot.IO.Validate_File (Path, H, R) then
         Put_Line (Path & ": UNREADABLE");
         Code := 1;
         return;
      end if;
      if Las_Spot.Validate.Is_Valid (R) then
         Put_Line (Path & ": VALID");
      else
         Put_Line (Path & ": INVALID:" & Validate_Flags.Failed (R));
         Code := 1;
      end if;
   end Check;
begin
   if Ada.Command_Line.Argument_Count < 1 then
      Put_Line (Standard_Error, "usage: las_validate FILE.las [...]");
      Ada.Command_Line.Set_Exit_Status (2);
      return;
   end if;
   for I in 1 .. Ada.Command_Line.Argument_Count loop
      Check (Ada.Command_Line.Argument (I));
   end loop;
   Ada.Command_Line.Set_Exit_Status (Code);
end Las_Validate;
