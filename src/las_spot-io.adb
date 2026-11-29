with Ada.Streams.Stream_IO;
with Las_Spot.Extra_Bytes;
with Las_Spot.Wkt;

package body Las_Spot.IO
  with SPARK_Mode => Off
is
   use Ada.Streams.Stream_IO;

   procedure Close_If_Open (File : in out File_Type) is
   begin
      if Is_Open (File) then
         Close (File);
      end if;
   end Close_If_Open;

   function Read_Raw_At
     (Path   : String;
      Offset : Unsigned_64;
      Buf    : in out Byte_Buffer) return Boolean
   is
      File : File_Type;
   begin
      Open (File, In_File, Path);
      if Size (File) < Count (Offset) + Count (Buf'Length) then
         Close (File);
         return False;
      end if;
      Set_Index (File, Count (Offset + 1));
      Byte_Buffer'Read (Stream (File), Buf);
      Close (File);
      return True;
   exception
      when others =>
         Close_If_Open (File);
         return False;
   end Read_Raw_At;

   function Write_Raw_At
     (Path   : String;
      Offset : Unsigned_64;
      Buf    : Byte_Buffer) return Boolean
   is
      File : File_Type;
   begin
      --  Append mode allows both reading and writing after Set_Index;
      --  it also creates the file when missing.
      Open (File, Append_File, Path);
      Set_Index (File, Count (Offset + 1));
      Byte_Buffer'Write (Stream (File), Buf);
      Close (File);
      return True;
   exception
      when others =>
         Close_If_Open (File);
         return False;
   end Write_Raw_At;

   function Read_Header
     (Path : String; H : out Header.Public_Header) return Boolean
   is
      Buf : Byte_Buffer (0 .. Header.Header_Length - 1) := [others => 0];
   begin
      if not Read_Raw_At (Path, 0, Buf) then
         return False;
      end if;
      if not Header.Valid_Signature (Buf) then
         return False;
      end if;
      H := Header.Parse (Buf);
      return Header.Is_Supported (H);
   end Read_Header;

   function Write_Header (Path : String; H : Header.Public_Header)
     return Boolean
   is
      File : File_Type;
      Buf  : Byte_Buffer (0 .. Header.Header_Length - 1) := [others => 0];
   begin
      Create (File, Out_File, Path);
      Header.Serialize (H, Buf);
      Byte_Buffer'Write (Stream (File), Buf);
      Close (File);
      return True;
   exception
      when others =>
         Close_If_Open (File);
         return False;
   end Write_Header;

    function File_Size
      (Path : String; Bytes : out Unsigned_64) return Boolean
    is
       File : File_Type;
    begin
       Bytes := 0;
       Open (File, In_File, Path);
       Bytes := Unsigned_64 (Size (File));
       Close (File);
       return True;
    exception
       when others =>
          Close_If_Open (File);
          Bytes := 0;
          return False;
    end File_Size;

    --  Walk to the Index-th VLR. On Found, V is its header and
    --  Payload_At the absolute offset of its first payload byte.
    procedure Locate_Vlr
      (Path       : String;
       H          : Header.Public_Header;
       Index      : Natural;
       V          : out Vlr.Vlr_Header;
       Payload_At : out Unsigned_64;
       Found      : out Boolean)
    is
       Off : Unsigned_64 := Unsigned_64 (H.Header_Size);
       Buf : Byte_Buffer (0 .. Vlr.Header_Length - 1) := [others => 0];
    begin
       V := (User_Id     => [others => 0],
             Record_Id   => 0,
             Data_Length => 0,
             Description => [others => 0]);
       Payload_At := 0;
       Found := False;
       if Unsigned_64 (Index) >= Unsigned_64 (H.VLR_Count) then
          return;
       end if;
       for I in 0 .. Index loop
          if not Read_Raw_At (Path, Off, Buf) then
             return;
          end if;
          V := Vlr.Parse (Buf);
          if Off > Unsigned_64'Last - 54 - Unsigned_64 (V.Data_Length) then
             return;
          end if;
          Off := Vlr.Next_Offset (Off, V.Data_Length);
       end loop;
       Payload_At := Off - Unsigned_64 (V.Data_Length);
       Found := True;
    end Locate_Vlr;

    --  Walk to the Index-th EVLR. Same contract as Locate_Vlr.
    procedure Locate_Evlr
      (Path       : String;
       H          : Header.Public_Header;
       Index      : Natural;
       V          : out Evlr.Evlr_Header;
       Payload_At : out Unsigned_64;
       Found      : out Boolean)
    is
       Off : Unsigned_64 := H.EVLR_Offset;
       Buf : Byte_Buffer (0 .. Evlr.Header_Length - 1) := [others => 0];
    begin
       V := (User_Id     => [others => 0],
             Record_Id   => 0,
             Data_Length => 0,
             Description => [others => 0]);
       Payload_At := 0;
       Found := False;
       if Unsigned_64 (Index) >= Unsigned_64 (H.EVLR_Count) then
          return;
       end if;
       for I in 0 .. Index loop
          if not Read_Raw_At (Path, Off, Buf) then
             return;
          end if;
          V := Evlr.Parse (Buf);
          if Off > Unsigned_64'Last - 60
            or else V.Data_Length > Unsigned_64'Last - 60 - Off
          then
             return;
          end if;
          Off := Evlr.Next_Offset (Off, V.Data_Length);
       end loop;
       Payload_At := Off - V.Data_Length;
       Found := True;
    end Locate_Evlr;

    function Read_Vlr_Header
     (Path  : String;
      H     : Header.Public_Header;
      Index : Natural;
      V     : out Vlr.Vlr_Header) return Boolean
   is
      Off : Unsigned_64 := Unsigned_64 (H.Header_Size);
      Buf : Byte_Buffer (0 .. Vlr.Header_Length - 1) := [others => 0];
   begin
      if Unsigned_64 (Index) >= Unsigned_64 (H.VLR_Count) then
         return False;
      end if;
      for I in 0 .. Index loop
         if not Read_Raw_At (Path, Off, Buf) then
            return False;
         end if;
         V := Vlr.Parse (Buf);
         Off := Vlr.Next_Offset (Off, V.Data_Length);
      end loop;
      return True;
   end Read_Vlr_Header;

   function Read_Evlr_Header
     (Path  : String;
      H     : Header.Public_Header;
      Index : Natural;
      V     : out Evlr.Evlr_Header) return Boolean
   is
      Off : Unsigned_64 := H.EVLR_Offset;
      Buf : Byte_Buffer (0 .. Evlr.Header_Length - 1) := [others => 0];
   begin
      if Unsigned_64 (Index) >= Unsigned_64 (H.EVLR_Count) then
         return False;
      end if;
      for I in 0 .. Index loop
         if not Read_Raw_At (Path, Off, Buf) then
            return False;
         end if;
         V := Evlr.Parse (Buf);
         Off := Evlr.Next_Offset (Off, V.Data_Length);
      end loop;
      return True;
   end Read_Evlr_Header;

    function Read_Vlr_Data
      (Path  : String;
       H     : Header.Public_Header;
       Index : Natural;
       Buf   : in out Byte_Buffer) return Boolean
    is
       V          : Vlr.Vlr_Header;
       Payload_At : Unsigned_64;
       Found      : Boolean;
       Len        : Natural;
    begin
       Locate_Vlr (Path, H, Index, V, Payload_At, Found);
       if not Found then
          return False;
       end if;
       Len := Natural (V.Data_Length);
       if Buf'First /= 0 or Buf'Length < Len then
          return False;
       end if;
       if Len = 0 then
          return True;
       end if;
       return Read_Raw_At (Path, Payload_At, Buf (0 .. Len - 1));
    end Read_Vlr_Data;

    function Points_That_Fit
      (H : Header.Public_Header; Buf_Size : Natural) return Natural
    is
    begin
       if H.Point_Rec_Length = 0 or Buf_Size = 0 then
          return 0;
       end if;
       return Buf_Size / Natural (H.Point_Rec_Length);
    end Points_That_Fit;

    function Read_Points_Raw
      (Path  : String;
       H     : Header.Public_Header;
       First : Unsigned_64;
       Buf   : in out Byte_Buffer;
       Got   : out Natural) return Boolean
    is
       Rec   : constant Unsigned_64 :=
         Unsigned_64 (H.Point_Rec_Length);
       Cap   : Natural;
       Avail : Unsigned_64;
       N     : Natural;
       Off   : Unsigned_64;
       Span  : Natural;
    begin
       Got := 0;
       if H.Point_Rec_Length = 0 or Buf'First /= 0 then
          return False;
       end if;
       if First >= H.Point_Count then
          return True;
       end if;
       Cap := Points_That_Fit (H, Buf'Length);
       if Cap = 0 then
          return False;
       end if;
       Avail := H.Point_Count - First;
       if Avail > Unsigned_64 (Natural'Last) then
          N := Cap;
       elsif Natural (Avail) > Cap then
          N := Cap;
       else
          N := Natural (Avail);
       end if;
       if First > (Unsigned_64'Last - Unsigned_64 (H.Offset_To_Points)) / Rec
       then
          return False;
       end if;
       Off := Unsigned_64 (H.Offset_To_Points) + First * Rec;
       Span := N * Natural (H.Point_Rec_Length);
       if Read_Raw_At (Path, Off, Buf (0 .. Span - 1)) then
          Got := N;
          return True;
       end if;
       return False;
    end Read_Points_Raw;

    function Read_Vlr_Data_Chunk
      (Path  : String;
       H     : Header.Public_Header;
       Index : Natural;
       From  : Unsigned_64;
       Buf   : in out Byte_Buffer;
       Got   : out Natural) return Boolean
    is
       V          : Vlr.Vlr_Header;
       Payload_At : Unsigned_64;
       Found      : Boolean;
       Len        : Unsigned_64;
       Remain     : Unsigned_64;
       Want       : Natural;
    begin
       Got := 0;
       if Buf'First /= 0 then
          return False;
       end if;
       Locate_Vlr (Path, H, Index, V, Payload_At, Found);
       if not Found then
          return False;
       end if;
       Len := Unsigned_64 (V.Data_Length);
       if From > Len then
          return False;
       end if;
       Remain := Len - From;
       if Remain = 0 or Buf'Length = 0 then
          return True;
       end if;
       if Payload_At > Unsigned_64'Last - From then
          return False;
       end if;
       if Remain > Unsigned_64 (Buf'Length) then
          Want := Buf'Length;
       else
          Want := Natural (Remain);
       end if;
       if Read_Raw_At (Path, Payload_At + From, Buf (0 .. Want - 1)) then
          Got := Want;
          return True;
       end if;
       return False;
    end Read_Vlr_Data_Chunk;

    function Read_Evlr_Data_Chunk
      (Path  : String;
       H     : Header.Public_Header;
       Index : Natural;
       From  : Unsigned_64;
       Buf   : in out Byte_Buffer;
       Got   : out Natural) return Boolean
    is
       V          : Evlr.Evlr_Header;
       Payload_At : Unsigned_64;
       Found      : Boolean;
       Remain     : Unsigned_64;
       Want       : Natural;
    begin
       Got := 0;
       if Buf'First /= 0 then
          return False;
       end if;
       Locate_Evlr (Path, H, Index, V, Payload_At, Found);
       if not Found then
          return False;
       end if;
       if From > V.Data_Length then
          return False;
       end if;
       Remain := V.Data_Length - From;
       if Remain = 0 or Buf'Length = 0 then
          return True;
       end if;
       if Payload_At > Unsigned_64'Last - From then
          return False;
       end if;
       if Remain > Unsigned_64 (Buf'Length) then
          Want := Buf'Length;
       else
          Want := Natural (Remain);
       end if;
       if Read_Raw_At (Path, Payload_At + From, Buf (0 .. Want - 1)) then
          Got := Want;
          return True;
       end if;
       return False;
    end Read_Evlr_Data_Chunk;

    function Point_Offset
     (H : Header.Public_Header; Index : Unsigned_64) return Unsigned_64
   is
      Rec : constant Unsigned_64 :=
        Unsigned_64 (H.Point_Rec_Length);
   begin
      if Index >= H.Point_Count then
         raise Constraint_Error with "point index out of range";
      end if;
      return Unsigned_64 (H.Offset_To_Points) + Index * Rec;
   end Point_Offset;

   function Read_Point_Raw
     (Path  : String;
      H     : Header.Public_Header;
      Index : Unsigned_64;
      Buf   : in out Byte_Buffer) return Boolean
   is
      Rec : constant Natural := Natural (H.Point_Rec_Length);
   begin
      if Buf'First /= 0 or Buf'Length < Rec then
         return False;
      end if;
      declare
         Slice : Byte_Buffer renames Buf (0 .. Rec - 1);
      begin
         return Read_Raw_At (Path, Point_Offset (H, Index), Slice);
      end;
   exception
      when others =>
         return False;
   end Read_Point_Raw;

   function Write_Point_Raw
     (Path  : String;
      H     : Header.Public_Header;
      Index : Unsigned_64;
      Buf   : Byte_Buffer) return Boolean
   is
      Rec : constant Natural := Natural (H.Point_Rec_Length);
   begin
      if Buf'First /= 0 or Buf'Length < Rec then
         return False;
      end if;
      return Write_Raw_At (Path, Point_Offset (H, Index),
                           Buf (0 .. Rec - 1));
    exception
       when others =>
          return False;
    end Write_Point_Raw;

    function Validate_File
      (Path : String;
       H    : out Header.Public_Header;
       R    : out Validate.Report) return Boolean
    is
       Size      : Unsigned_64;
       Off       : Unsigned_64;
       End_Off   : Unsigned_64;
       Wkt_Count : Natural := 0;
    begin
       R := Validate.Unchecked;
       if not Read_Header (Path, H) then
          return False;
       end if;
       if not File_Size (Path, Size) then
          return False;
       end if;
       R := Validate.Check_Header (H, Size);

       --  VLR chain: every header readable, every payload inside
       --  Offset_To_Points; scan for the LAZ marker on the way.
       R.Vlr_Chain_Ok := True;
       if Unsigned_64 (H.VLR_Count) > Unsigned_64 (Natural'Last)
         or Unsigned_64 (H.VLR_Count) > Size / 54 + 1
       then
         R.Vlr_Chain_Ok := False;
       else
          Off := Unsigned_64 (H.Header_Size);
          for I in 1 .. Natural (H.VLR_Count) loop
             declare
                Hdr : Byte_Buffer (0 .. Vlr.Header_Length - 1) :=
                  [others => 0];
                V   : Vlr.Vlr_Header;
                Len : Unsigned_64;
             begin
                if not Read_Raw_At (Path, Off, Hdr) then
                   R.Vlr_Chain_Ok := False;
                   exit;
                end if;
                V := Vlr.Parse (Hdr);
                Len := Unsigned_64 (V.Data_Length);
                if Off > Unsigned_64'Last - 54 - Len then
                   R.Vlr_Chain_Ok := False;
                   exit;
                end if;
                End_Off := Vlr.Next_Offset (Off, V.Data_Length);
                if End_Off > Unsigned_64 (H.Offset_To_Points) then
                   R.Vlr_Chain_Ok := False;
                   exit;
                end if;
                if not R.Is_Laz
                  and then V.User_Id = Validate.Laz_User_Id
                  and then V.Record_Id = Validate.Laz_Record_Id
                then
                   R.Is_Laz := True;
                   if V.Data_Length >= 2
                     and then Off <= Unsigned_64'Last - 54
                   then
                      declare
                         CBuf : Byte_Buffer (0 .. 1) := [others => 0];
                      begin
                         if Read_Raw_At (Path, Off + 54, CBuf) then
                            R.Laz_Compressor := Get_U16 (CBuf, 0);
                            R.Laz_Info_Ok := True;
                         end if;
                      end;
                   end if;
                end if;
                if Wkt.Is_Wkt (V) then
                   Wkt_Count := Wkt_Count + 1;
                end if;
                Off := End_Off;
             end;
          end loop;
       end if;

       --  EVLR chain: every header readable, every payload in-file.
       R.Evlr_Chain_Ok := True;
       if Unsigned_64 (H.EVLR_Count) > Unsigned_64 (Natural'Last)
         or Unsigned_64 (H.EVLR_Count) > Size / 60 + 1
       then
         R.Evlr_Chain_Ok := False;
       else
          Off := H.EVLR_Offset;
          for I in 1 .. Natural (H.EVLR_Count) loop
             declare
                Hdr : Byte_Buffer (0 .. Evlr.Header_Length - 1) :=
                  [others => 0];
                V   : Evlr.Evlr_Header;
             begin
                if not Read_Raw_At (Path, Off, Hdr) then
                   R.Evlr_Chain_Ok := False;
                   exit;
                end if;
                V := Evlr.Parse (Hdr);
                if Off > Unsigned_64'Last - 60
                  or else V.Data_Length > Unsigned_64'Last - 60 - Off
                then
                   R.Evlr_Chain_Ok := False;
                   exit;
                end if;
                End_Off := Evlr.Next_Offset (Off, V.Data_Length);
                if End_Off > Size then
                   R.Evlr_Chain_Ok := False;
                   exit;
                end if;
                if V.User_Id = Vlr.Lasf_Projection_Id
                  and then (V.Record_Id = Vlr.Wkt_Record_Id
                    or V.Record_Id = Vlr.Math_Transform_Record_Id)
                then
                   Wkt_Count := Wkt_Count + 1;
                end if;
                Off := End_Off;
             end;
          end loop;
       end if;

       --  CRS coherence (R15 section 2.2, Table 2).
       R.Crs_Ok :=
         Wkt_Count <= 1
         and (if H.Point_Format >= 6
              then Wkt.Uses_Wkt (H.Global_Encoding))
         and (if Wkt.Uses_Wkt (H.Global_Encoding)
              then Wkt_Count = 1
              else True);

        --  Extra Bytes: sum described bytes across every LASF_Spec
        --  record-4 VLR and compare against the record's actual
        --  trailing bytes. A proven over-description invalidates the
        --  VLR (LAS 1.4-R15 section 4.3).
        R.Extra_Ok := True;
        if R.Vlr_Chain_Ok and R.Format_Ok and H.VLR_Count > 0 then
           declare
              Rec   : constant Natural :=
                Natural (H.Point_Rec_Length);
              Min   : constant Natural :=
                Validate.Min_Record_Length (H.Point_Format);
              Have  : constant Natural :=
                (if Rec >= Min then Rec - Min else 0);
              Total : Natural := 0;
              Done  : Boolean := False;
           begin
              for I in 0 .. Natural (H.VLR_Count) - 1 loop
                 declare
                    V          : Vlr.Vlr_Header;
                    Payload_At : Unsigned_64;
                    Found      : Boolean;
                    Len        : Natural;
                    Count      : Natural;
                    Cell       : Byte_Buffer (0 .. 191) := [others => 0];
                    Got        : Natural;
                    D          : Extra_Bytes.Descriptor;
                 begin
                    Locate_Vlr (Path, H, I, V, Payload_At, Found);
                    exit when not Found;
                    if V.User_Id = Vlr.Lasf_Spec_Id
                      and then V.Record_Id = Vlr.Extra_Bytes_Record_Id
                    then
                       Len := Natural (V.Data_Length);
                       if not Extra_Bytes.Payload_Complete (Len) then
                          R.Extra_Ok := False;
                          Done := True;
                       else
                          Count := Extra_Bytes.Descriptor_Count (Len);
                          for J in 1 .. Count loop
                             if not Read_Vlr_Data_Chunk
                               (Path, H, I,
                                Unsigned_64 ((J - 1) * 192), Cell, Got)
                               or else Got /= 192
                             then
                                R.Extra_Ok := False;
                                Done := True;
                                exit;
                             end if;
                             D := Extra_Bytes.Parse (Cell);
                             Total :=
                               Total + Extra_Bytes.Described_Size (D);
                             if Total > Have then
                                R.Extra_Ok := False;
                                Done := True;
                                exit;
                             end if;
                          end loop;
                       end if;
                    end if;
                    exit when Done;
                 end;
              end loop;
           end;
        end if;

        return True;
     end Validate_File;

end Las_Spot.IO;
