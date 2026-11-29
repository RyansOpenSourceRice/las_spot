with Ada.Unchecked_Conversion;

package body Las_Spot.Types
  with SPARK_Mode => On
is
   function U32_To_I32 is new Ada.Unchecked_Conversion
     (Source => Unsigned_32, Target => Integer_32);
   function I32_To_U32 is new Ada.Unchecked_Conversion
     (Source => Integer_32, Target => Unsigned_32);
   function U8_To_I8 is new Ada.Unchecked_Conversion
     (Source => Unsigned_8, Target => Integer_8);
   function U16_To_I16 is new Ada.Unchecked_Conversion
     (Source => Unsigned_16, Target => Integer_16);
   function I16_To_U16 is new Ada.Unchecked_Conversion
     (Source => Integer_16, Target => Unsigned_16);
   function I8_To_U8 is new Ada.Unchecked_Conversion
     (Source => Integer_8, Target => Unsigned_8);
    function U64_To_F64 is new Ada.Unchecked_Conversion
      (Source => Unsigned_64, Target => IEEE_Float_64);
    function F64_To_U64 is new Ada.Unchecked_Conversion
      (Source => IEEE_Float_64, Target => Unsigned_64);
    function U32_To_F32 is new Ada.Unchecked_Conversion
      (Source => Unsigned_32, Target => IEEE_Float_32);
    function F32_To_U32 is new Ada.Unchecked_Conversion
      (Source => IEEE_Float_32, Target => Unsigned_32);

   function Get_U16 (Buf : Byte_Buffer; Off : Natural) return Unsigned_16 is   begin
      return Unsigned_16 (Buf (Off))
        or Shift_Left (Unsigned_16 (Buf (Off + 1)), 8);
   end Get_U16;

   function Get_U32 (Buf : Byte_Buffer; Off : Natural) return Unsigned_32 is
   begin
      return Unsigned_32 (Buf (Off))
        or Shift_Left (Unsigned_32 (Buf (Off + 1)), 8)
        or Shift_Left (Unsigned_32 (Buf (Off + 2)), 16)
        or Shift_Left (Unsigned_32 (Buf (Off + 3)), 24);
   end Get_U32;

   function Get_U64 (Buf : Byte_Buffer; Off : Natural) return Unsigned_64 is
   begin
      return Unsigned_64 (Buf (Off))
        or Shift_Left (Unsigned_64 (Buf (Off + 1)), 8)
        or Shift_Left (Unsigned_64 (Buf (Off + 2)), 16)
        or Shift_Left (Unsigned_64 (Buf (Off + 3)), 24)
        or Shift_Left (Unsigned_64 (Buf (Off + 4)), 32)
        or Shift_Left (Unsigned_64 (Buf (Off + 5)), 40)
        or Shift_Left (Unsigned_64 (Buf (Off + 6)), 48)
        or Shift_Left (Unsigned_64 (Buf (Off + 7)), 56);
   end Get_U64;

   function Get_I32 (Buf : Byte_Buffer; Off : Natural) return Integer_32 is
   begin
      return U32_To_I32 (Get_U32 (Buf, Off));
   end Get_I32;

   function Get_I8 (Buf : Byte_Buffer; Off : Natural) return Integer_8 is
   begin
      return U8_To_I8 (Buf (Off));
   end Get_I8;

   function Get_I16 (Buf : Byte_Buffer; Off : Natural) return Integer_16 is
   begin
      return U16_To_I16 (Get_U16 (Buf, Off));
   end Get_I16;

    function Get_F32 (Buf : Byte_Buffer; Off : Natural) return IEEE_Float_32 is
    begin
       return U32_To_F32 (Get_U32 (Buf, Off));
    end Get_F32;

    function Get_F64 (Buf : Byte_Buffer; Off : Natural) return IEEE_Float_64 is
   begin
      return U64_To_F64 (Get_U64 (Buf, Off));
   end Get_F64;

   function Get_Chars
     (Buf : Byte_Buffer; Off : Natural; Len : Positive) return String
   is
      Result : String (1 .. Len) := (others => ' ');
      Last   : Natural := 0;
   begin
      for I in 0 .. Len - 1 loop
         pragma Loop_Invariant (Last <= I);
         if Buf (Off + I) = 0 then
            exit;
         end if;
         Last := Last + 1;
         Result (Last) := Character'Val (Buf (Off + I));
      end loop;
      return Result (1 .. Last);
   end Get_Chars;

   procedure Put_U16
     (Buf : in out Byte_Buffer; Off : Natural; V : Unsigned_16)
   is
   begin
      Buf (Off)     := Byte (V and 16#FF#);
      Buf (Off + 1) := Byte (Shift_Right (V, 8) and 16#FF#);
   end Put_U16;

   procedure Put_U32
     (Buf : in out Byte_Buffer; Off : Natural; V : Unsigned_32)
   is
   begin
      Buf (Off)     := Byte (V and 16#FF#);
      Buf (Off + 1) := Byte (Shift_Right (V, 8) and 16#FF#);
      Buf (Off + 2) := Byte (Shift_Right (V, 16) and 16#FF#);
      Buf (Off + 3) := Byte (Shift_Right (V, 24) and 16#FF#);
   end Put_U32;

   procedure Put_U64
     (Buf : in out Byte_Buffer; Off : Natural; V : Unsigned_64)
   is
   begin
      Buf (Off)     := Byte (V and 16#FF#);
      Buf (Off + 1) := Byte (Shift_Right (V, 8) and 16#FF#);
      Buf (Off + 2) := Byte (Shift_Right (V, 16) and 16#FF#);
      Buf (Off + 3) := Byte (Shift_Right (V, 24) and 16#FF#);
      Buf (Off + 4) := Byte (Shift_Right (V, 32) and 16#FF#);
      Buf (Off + 5) := Byte (Shift_Right (V, 40) and 16#FF#);
      Buf (Off + 6) := Byte (Shift_Right (V, 48) and 16#FF#);
      Buf (Off + 7) := Byte (Shift_Right (V, 56) and 16#FF#);
   end Put_U64;

   procedure Put_I32
     (Buf : in out Byte_Buffer; Off : Natural; V : Integer_32)
   is
   begin
      Put_U32 (Buf, Off, I32_To_U32 (V));
   end Put_I32;

   procedure Put_I8
     (Buf : in out Byte_Buffer; Off : Natural; V : Integer_8)
   is
   begin
      Buf (Off) := I8_To_U8 (V);
   end Put_I8;

   procedure Put_I16
     (Buf : in out Byte_Buffer; Off : Natural; V : Integer_16)
   is
   begin
      Put_U16 (Buf, Off, I16_To_U16 (V));
   end Put_I16;

    procedure Put_F32
      (Buf : in out Byte_Buffer; Off : Natural; V : IEEE_Float_32)
    is
    begin
       Put_U32 (Buf, Off, F32_To_U32 (V));
    end Put_F32;

    procedure Put_F64
     (Buf : in out Byte_Buffer; Off : Natural; V : IEEE_Float_64)
   is
   begin
      Put_U64 (Buf, Off, F64_To_U64 (V));
   end Put_F64;

   procedure Put_Chars
     (Buf : in out Byte_Buffer; Off : Natural; Width : Positive;
      Text : String)
   is
      Idx : Natural := Off;
   begin
      for C of Text loop
         pragma Loop_Invariant (Idx >= Off and Idx <= Off + Width);
         exit when Idx >= Off + Width;
         Buf (Idx) := Character'Pos (C);
         Idx := Idx + 1;
      end loop;
      while Idx < Off + Width loop
         pragma Loop_Invariant (Idx >= Off and Idx <= Off + Width);
         Buf (Idx) := 0;
         Idx := Idx + 1;
      end loop;
   end Put_Chars;

   function To_User_Id (Text : String) return User_Id is
      Result : User_Id := [others => 0];
   begin
      for I in Text'Range loop
         exit when I - Text'First > 15;
         Result (I - Text'First) := Character'Pos (Text (I));
      end loop;
      return Result;
   end To_User_Id;

   function Trimmed (Buf : Byte_Buffer) return String is
      Last : Integer := -1;
   begin
      for I in Buf'Range loop
         if Buf (I) /= 0 and Buf (I) /= Character'Pos (' ') then
            Last := I;
         end if;
      end loop;
      if Last < Buf'First then
         return "";
      end if;
      declare
         Result : String (1 .. Last - Buf'First + 1);
      begin
         for I in Buf'First .. Last loop
            Result (I - Buf'First + 1) := Character'Val (Buf (I));
         end loop;
         return Result;
      end;
   end Trimmed;

   function User_Id_Text (Id : User_Id) return String is
   begin
      return Trimmed (Id);
   end User_Id_Text;

   function To_Description (Text : String) return Description_32 is
      Result : Description_32 := [others => 0];
   begin
      for I in Text'Range loop
         exit when I - Text'First > 31;
         Result (I - Text'First) := Character'Pos (Text (I));
      end loop;
      return Result;
   end To_Description;

   function Description_Text (D : Description_32) return String is
   begin
      return Trimmed (D);
   end Description_Text;

end Las_Spot.Types;
