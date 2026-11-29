with Interfaces; use Interfaces;
with Las_Spot.Types; use Las_Spot.Types;

--  Waveform packet descriptor shared by PDRF 4/5 (Wavepacket13)
--  and PDRF 9/10 (Wavepacket14). Layouts are byte-identical;
--  field tables: LAZ 1.4 R1 Tables 46 / A.7-A.8 / A.14-A.15.
--  A Descriptor of zero means no waveform for that return.
package Las_Spot.Wave_Packet
  with SPARK_Mode => On
is
   Record_Length : constant := 29;

   type Packet is record
      Descriptor  : Unsigned_8;
      Data_Offset : Unsigned_64;
      Data_Size   : Unsigned_32;
      Location    : IEEE_Float_32;
      Dx          : IEEE_Float_32;
      Dy          : IEEE_Float_32;
      Dz          : IEEE_Float_32;
   end record;

   function Has_Waveform (W : Packet) return Boolean is
     (W.Descriptor /= 0);

   function Parse (Buf : Byte_Buffer) return Packet
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

   procedure Serialize (W : Packet; Buf : out Byte_Buffer)
     with Pre => Buf'First = 0 and then Buf'Length >= Record_Length;

end Las_Spot.Wave_Packet;
