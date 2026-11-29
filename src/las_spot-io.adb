with Ada.Streams.Stream_IO;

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

end Las_Spot.IO;
