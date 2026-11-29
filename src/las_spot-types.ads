with Interfaces; use Interfaces;

--  Little-endian byte codecs shared by all LAS structures.
--  Pure functions over explicit buffers; the file layer (Las_Spot.IO)
--  owns all side effects so this package stays provable.
package Las_Spot.Types
  with SPARK_Mode => On
is
   subtype Byte is Unsigned_8;

   type Byte_Buffer is array (Natural range <>) of Byte;

   --  Fixed-width ASCII identifiers (VLR user IDs, descriptions).
   --  Stored as bytes; padded with NUL on write, trimmed on read.
   subtype User_Id is Byte_Buffer (0 .. 15);
   subtype Description_32 is Byte_Buffer (0 .. 31);

   function To_User_Id (Text : String) return User_Id
     with Pre => Text'Length <= 16;

   function User_Id_Text (Id : User_Id) return String;

   function To_Description (Text : String) return Description_32
     with Pre => Text'Length <= 32;

   function Description_Text (D : Description_32) return String;

   function Get_U16 (Buf : Byte_Buffer; Off : Natural) return Unsigned_16
     with Pre => Buf'First <= Off
       and then Off < Natural'Last
       and then Off + 1 <= Buf'Last;

   function Get_U32 (Buf : Byte_Buffer; Off : Natural) return Unsigned_32
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 3
       and then Off + 3 <= Buf'Last;

   function Get_U64 (Buf : Byte_Buffer; Off : Natural) return Unsigned_64
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 7
       and then Off + 7 <= Buf'Last;

   function Get_I32 (Buf : Byte_Buffer; Off : Natural) return Integer_32
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 3
       and then Off + 3 <= Buf'Last;

   function Get_I8 (Buf : Byte_Buffer; Off : Natural) return Integer_8
     with Pre => Buf'First <= Off and then Off <= Buf'Last;

   function Get_I16 (Buf : Byte_Buffer; Off : Natural) return Integer_16
     with Pre => Buf'First <= Off
       and then Off < Natural'Last
       and then Off + 1 <= Buf'Last;

    function Get_F32 (Buf : Byte_Buffer; Off : Natural) return IEEE_Float_32
      with Pre => Buf'First <= Off
        and then Off <= Natural'Last - 3
        and then Off + 3 <= Buf'Last;

    function Get_F64 (Buf : Byte_Buffer; Off : Natural) return IEEE_Float_64
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 7
       and then Off + 7 <= Buf'Last;

   --  Fixed-width ASCII field, space-padded on write, trimmed on read.
   function Get_Chars
     (Buf : Byte_Buffer; Off : Natural; Len : Positive) return String
     with Pre => Buf'First <= Off
       and then Len <= 64
       and then Off <= Natural'Last - (Len - 1)
       and then Off + (Len - 1) <= Buf'Last;

   procedure Put_U16
     (Buf : in out Byte_Buffer; Off : Natural; V : Unsigned_16)
     with Pre => Buf'First <= Off
       and then Off < Natural'Last
       and then Off + 1 <= Buf'Last;

   procedure Put_U32
     (Buf : in out Byte_Buffer; Off : Natural; V : Unsigned_32)
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 3
       and then Off + 3 <= Buf'Last;

   procedure Put_U64
     (Buf : in out Byte_Buffer; Off : Natural; V : Unsigned_64)
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 7
       and then Off + 7 <= Buf'Last;

   procedure Put_I32
     (Buf : in out Byte_Buffer; Off : Natural; V : Integer_32)
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 3
       and then Off + 3 <= Buf'Last;

   procedure Put_I8
     (Buf : in out Byte_Buffer; Off : Natural; V : Integer_8)
     with Pre => Buf'First <= Off and then Off <= Buf'Last;

   procedure Put_I16
     (Buf : in out Byte_Buffer; Off : Natural; V : Integer_16)
     with Pre => Buf'First <= Off
       and then Off < Natural'Last
       and then Off + 1 <= Buf'Last;

    procedure Put_F32
      (Buf : in out Byte_Buffer; Off : Natural; V : IEEE_Float_32)
      with Pre => Buf'First <= Off
        and then Off <= Natural'Last - 3
        and then Off + 3 <= Buf'Last;

    procedure Put_F64
     (Buf : in out Byte_Buffer; Off : Natural; V : IEEE_Float_64)
     with Pre => Buf'First <= Off
       and then Off <= Natural'Last - 7
       and then Off + 7 <= Buf'Last;

   procedure Put_Chars
     (Buf : in out Byte_Buffer; Off : Natural; Width : Positive;
      Text : String)
     with Pre => Width <= 64
       and then Text'Length <= Width
       and then Buf'First <= Off
       and then Width > 0
       and then Off <= Natural'Last - (Width - 1)
       and then Off + (Width - 1) <= Buf'Last;

end Las_Spot.Types;
