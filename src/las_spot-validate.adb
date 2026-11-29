package body Las_Spot.Validate
  with SPARK_Mode => On
is
   function Check_Header
     (H : Header.Public_Header; File_Size : Unsigned_64) return Report
   is
      R   : Report := Unchecked;
      Rec : constant Unsigned_64 := Unsigned_64 (H.Point_Rec_Length);
      Min : constant Natural :=
        (if H.Point_Format <= 10 then Min_Record_Length (H.Point_Format)
         else 0);
      Off : constant Unsigned_64 := Unsigned_64 (H.Offset_To_Points);
   begin
      R.Format_Ok := H.Point_Format <= 10;
      R.Length_Ok :=
        R.Format_Ok and then H.Point_Rec_Length >= Unsigned_16 (Min);
      R.Version_Ok := H.Version_Major = 1 and H.Version_Minor = 4;
      R.Header_Size_Ok := H.Header_Size >= Header.Header_Length;
      R.Offset_Ok :=
        Off >= Unsigned_64 (H.Header_Size) and then Off >= Header.Header_Length;

      R.Legacy_Ok :=
        (if H.Point_Count > Max_U32 then H.Legacy_Count = 0
         else H.Legacy_Count = Unsigned_32 (H.Point_Count))
        and then
          (for all I in 1 .. 5 =>
             (if H.By_Return (I) > Max_U32 then H.Legacy_By_Return (I) = 0
              else
                H.Legacy_By_Return (I) = Unsigned_32 (H.By_Return (I))));

      if H.Point_Rec_Length = 0 then
         R.Points_Fit_Ok := H.Point_Count = 0 and then Off <= File_Size;
      elsif Off > File_Size then
         R.Points_Fit_Ok := False;
      else
         R.Points_Fit_Ok :=
           H.Point_Count <= (File_Size - Off) / Rec;
      end if;

      R.Waveform_Ok :=
        H.Waveform_Offset = 0 or else H.Waveform_Offset < File_Size;

      R.Encoding_Ok :=
        (H.Global_Encoding and 16#FFE0#) = 0
        and then (H.Global_Encoding and 16#0006#) /= 16#0006#;

      if H.EVLR_Count = 0 then
         R.Evlr_Offset_Ok := H.EVLR_Offset = 0;
      elsif H.EVLR_Offset < Off then
         R.Evlr_Offset_Ok := False;
      else
         R.Evlr_Offset_Ok := H.EVLR_Offset <= File_Size;
      end if;

      --  Chain walk, CRS coherence and Extra Bytes scan belong to
      --  IO.Validate_File; optimistic here, refined there.
      R.Vlr_Chain_Ok := True;
      R.Evlr_Chain_Ok := True;
      R.Extra_Ok := True;
      R.Crs_Ok := True;
      R.Is_Laz := False;
      R.Laz_Info_Ok := False;
      R.Laz_Compressor := Laz_Compressor_Unknown;

      return R;
   end Check_Header;

end Las_Spot.Validate;
