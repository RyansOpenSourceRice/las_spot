with Ada.Command_Line;
with Ada.Strings.Fixed;
with Ada.Text_IO;
with Interfaces;
with Las_Spot.Header;
with Las_Spot.IO;
with Las_Spot.Validate;
with Validate_Flags;

--  las_info FILE.las — print a human-readable header summary plus
--  the validation verdict. Read-only; exit 0 on success, 2 when the
--  file cannot be read.
procedure Las_Info is
   use Ada.Text_IO;
   use Interfaces;

   function Img (V : Unsigned_64) return String is
     (Ada.Strings.Fixed.Trim (V'Image, Ada.Strings.Both));

   function Img8 (V : Unsigned_8) return String is
     (Ada.Strings.Fixed.Trim (V'Image, Ada.Strings.Both));

   function Img16 (V : Unsigned_16) return String is
     (Ada.Strings.Fixed.Trim (V'Image, Ada.Strings.Both));

   function Yes_No (B : Boolean) return String is
     (if B then "yes" else "no");

   Path  : constant String :=
     (if Ada.Command_Line.Argument_Count = 1
      then Ada.Command_Line.Argument (1)
      else "");
   H     : Las_Spot.Header.Public_Header;
   Back  : Las_Spot.Header.Public_Header;
   R     : Las_Spot.Validate.Report;
   Bytes : Unsigned_64 := 0;
begin
   if Path = "" then
      Put_Line (Standard_Error, "usage: las_info FILE.las");
      Ada.Command_Line.Set_Exit_Status (2);
      return;
   end if;
   if not Las_Spot.IO.Read_Header (Path, H) then
      Put_Line (Standard_Error, "las_info: cannot read header: " & Path);
      Ada.Command_Line.Set_Exit_Status (2);
      return;
   end if;
   if Las_Spot.IO.File_Size (Path, Bytes) then
      null;
   end if;
   Put_Line ("file: " & Path & " (" & Img (Bytes) & " bytes)");
   Put_Line
     ("LAS " & Img8 (H.Version_Major) & "." & Img8 (H.Version_Minor)
      & " PDRF" & Img8 (H.Point_Format) & ", "
      & Img16 (H.Point_Rec_Length) & "-byte records, "
      & Img (H.Point_Count) & " points");
   Put_Line
     ("VLRs:" & Img (Unsigned_64 (H.VLR_Count)) & ", EVLRs:"
      & Img (Unsigned_64 (H.EVLR_Count)));
   if Las_Spot.IO.Validate_File (Path, Back, R) then
      Put_Line ("valid: " & Yes_No (Las_Spot.Validate.Is_Valid (R)));
      if not Las_Spot.Validate.Is_Valid (R) then
         Put_Line ("failed:" & Validate_Flags.Failed (R));
      end if;
      if R.Is_Laz then
         Put_Line
           ("LAZ marker: yes, compressor" & Img16 (R.Laz_Compressor));
      end if;
      Put_Line
        ("raw points: " & Yes_No (Las_Spot.Validate.Points_Readable (R)));
   else
      Put_Line ("valid: unknown (validation did not run)");
   end if;
end Las_Info;
