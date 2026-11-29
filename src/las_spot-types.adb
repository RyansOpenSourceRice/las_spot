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
   function I8_To_U8 is new Ada.Unchecked_Conversion
     (Source => Integer_8, Target => Unsigned_8);
   function U64_To_F64 is new Ada.Unchecked_Conversion
     (Source => Unsigned_64, Target => IEEE_Float_64);
   function F64_To_U64 is new Ada.Unchecked_Conversion
     (Source => IEEE_Float_64, Target => Unsigned_64);

   function Get_U16 (Buf : Byte_Buffer; Off : Natural) return Unsigned_16 is
   begin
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

end Las_Spot.Types;
