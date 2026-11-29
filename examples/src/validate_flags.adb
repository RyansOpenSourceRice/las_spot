with Ada.Strings.Unbounded; use Ada.Strings.Unbounded;

package body Validate_Flags is

   function Failed (R : Las_Spot.Validate.Report) return String is
      Result : Unbounded_String;
      procedure Flag (Bad : Boolean; Name : String) is
      begin
         if Bad then
            Append (Result, " " & Name);
         end if;
      end Flag;
   begin
      Flag (not R.Version_Ok, "version");
      Flag (not R.Header_Size_Ok, "header-size");
      Flag (not R.Offset_Ok, "offset");
      Flag (not R.Format_Ok, "format");
      Flag (not R.Length_Ok, "length");
      Flag (not R.Legacy_Ok, "legacy-counts");
      Flag (not R.Points_Fit_Ok, "points-fit");
      Flag (not R.Waveform_Ok, "waveform");
      Flag (not R.Evlr_Offset_Ok, "evlr-offset");
      Flag (not R.Encoding_Ok, "encoding");
      Flag (not R.Crs_Ok, "crs");
      Flag (not R.Vlr_Chain_Ok, "vlr-chain");
      Flag (not R.Evlr_Chain_Ok, "evlr-chain");
      Flag (not R.Extra_Ok, "extra-bytes");
      return To_String (Result);
   end Failed;

end Validate_Flags;
