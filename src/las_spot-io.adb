with Ada.Streams.Stream_IO;
with Las_Spot.Types; use Las_Spot.Types;

package body Las_Spot.IO
  with SPARK_Mode => Off
is

   function Read_Header
     (Path : String; H : out Header.Public_Header) return Boolean
   is
      use Ada.Streams.Stream_IO;
      File : File_Type;
      Buf  : Byte_Buffer (0 .. Header.Header_Length - 1) := [others => 0];
   begin
      Open (File, In_File, Path);
      if Size (File) < Count (Header.Header_Length) then
         Close (File);
         return False;
      end if;
      Byte_Buffer'Read (Stream (File), Buf);
      Close (File);
      if not Header.Valid_Signature (Buf) then
         return False;
      end if;
      H := Header.Parse (Buf);
      return Header.Is_Supported (H);
   exception
      when others =>
         if Is_Open (File) then
            Close (File);
         end if;
         return False;
   end Read_Header;

   function Write_Header (Path : String; H : Header.Public_Header)
     return Boolean
   is
      use Ada.Streams.Stream_IO;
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
         if Is_Open (File) then
            Close (File);
         end if;
         return False;
   end Write_Header;

end Las_Spot.IO;
