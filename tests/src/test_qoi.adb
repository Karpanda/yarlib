with Ada.Text_IO;      use Ada.Text_IO;
with Ada.Command_Line;
with Bedrock.Buffers;  use Bedrock.Buffers;
with Bedrock.Colors;   use Bedrock.Colors;
with Yarlib.QOI;       use Yarlib.QOI;

procedure Test_QOI is

   --  4x4 checkerboard, (0,0) black. Ops: RUN DIFF INDEX
   Checker_QOI : constant Byte_Array :=
     [16#71#, 16#6F#, 16#69#, 16#66#, 16#00#, 16#00#, 16#00#, 16#04#,
      16#00#, 16#00#, 16#00#, 16#04#, 16#04#, 16#00#, 16#C0#, 16#55#,
      16#7F#, 16#26#, 16#C0#, 16#35#, 16#26#, 16#35#, 16#C0#, 16#26#,
      16#35#, 16#26#, 16#C0#, 16#35#, 16#26#, 16#35#, 16#00#, 16#00#,
      16#00#, 16#00#, 16#00#, 16#00#, 16#00#, 16#01#];  --  38 bytes

   --  8x8 solid Red (230, 41, 55, 255). Ops: RGB RUN(62) RUN(1)
   Solid_QOI : constant Byte_Array :=
     [16#71#, 16#6F#, 16#69#, 16#66#, 16#00#, 16#00#, 16#00#, 16#08#,
      16#00#, 16#00#, 16#00#, 16#08#, 16#04#, 16#00#, 16#FE#, 16#E6#,
      16#29#, 16#37#, 16#FD#, 16#C0#, 16#00#, 16#00#, 16#00#, 16#00#,
      16#00#, 16#00#, 16#00#, 16#01#];  --  28 bytes

   Failures : Natural := 0;

   procedure Expect (Name : String; X, Y : Natural; Got, Want : Color);
   procedure Expect (Name : String; X, Y : Natural; Got, Want : Color) is
   begin
      if Got /= Want then
         Failures := Failures + 1;
         Put_Line (Name & ": pixel (" & X'Image & "," & Y'Image & ") got"
                   & Got.R'Image & Got.G'Image & Got.B'Image & Got.A'Image
                   & " want"
                   & Want.R'Image & Want.G'Image & Want.B'Image & Want.A'Image);
      end if;
   end Expect;

begin
   --  Fixture 1: checkerboard
   declare
      Img : Image := Make (4, 4);
      Ok  : Boolean;
   begin
      Decode (Checker_QOI, Img, Ok);
      if not Ok then
         Put_Line ("checker: Decode returned Ok = False");
         Failures := Failures + 1;
      else
         for Y in 0 .. 3 loop
            for X in 0 .. 3 loop
               Expect ("checker", X, Y, Get (Img, X, Y),
                       (if (X + Y) mod 2 = 0 then Black else White));
            end loop;
         end loop;
      end if;
   end;

   --  Fixture 2: solid 8x8
   declare
      Img : Image := Make (8, 8);
      Ok  : Boolean;
   begin
      Decode (Solid_QOI, Img, Ok);
      if not Ok then
         Put_Line ("solid: Decode returned Ok = False");
         Failures := Failures + 1;
      else
         for Y in 0 .. 7 loop
            for X in 0 .. 7 loop
               Expect ("solid", X, Y, Get (Img, X, Y), Red);
            end loop;
         end loop;
      end if;
   end;

   if Failures = 0 then
      Put_Line ("QOI: all tests passed");
   else
      Put_Line ("QOI:" & Failures'Image & " failures");
      Ada.Command_Line.Set_Exit_Status (Ada.Command_Line.Failure);
   end if;
end Test_QOI;