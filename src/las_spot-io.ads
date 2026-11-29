with Las_Spot.Header;

--  Thin file-system boundary. All parsing stays in SPARK packages;
--  this package only moves bytes between files and buffers.
package Las_Spot.IO
  with SPARK_Mode => Off
is
   --  Reads and validates the 375-byte public header.
   --  Returns True on success (file present, long enough, LASF
   --  signature, supported version/format).
   function Read_Header
     (Path : String; H : out Header.Public_Header) return Boolean;

   --  Writes exactly Header_Length bytes. Overwrites existing files.
   function Write_Header (Path : String; H : Header.Public_Header)
     return Boolean;

end Las_Spot.IO;
