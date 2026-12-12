with Interfaces; use Interfaces;

package body Yarlib.QOI with SPARK_Mode is

   subtype Index_Pos is Natural range 0 .. 63;

   function READ_U32 (Data : Byte_Array; Pos : Positive) return Unsigned_32 is
      (Shift_Left (Unsigned_32 (Data (Pos)), 24)
       or Shift_Left (Unsigned_32 (Data (Pos + 1)), 16)
       or Shift_Left (Unsigned_32 (Data (Pos + 2)), 8)
       or Unsigned_32 (Data (Pos + 3)));

   function Hash (C : Color) return Index_Pos is
      (Index_Pos ((Unsigned_32 (C.R) * 3
               + Unsigned_32 (C.G) * 5
               + Unsigned_32 (C.B) * 7
               + Unsigned_32 (C.A) * 11) mod 64));

   procedure Decode
      (Data : Byte_Array;
       Img : out Image;
       Ok : out Boolean)
   is
      First : constant Positive := Data'First;
      W : constant Unsigned_32 := READ_U32 (Data, First + 4);
      H : constant Unsigned_32 := READ_U32 (Data, First + 8);
      Channels : constant Unsigned_8 := Data (First + 12);
      Colorspace : constant Unsigned_8 := Data (First + 13);

   begin
      Img.Data := [others => [others => Transparent]];
      Ok := False;
      if Data (First) /= 16#71#
        or Data (First + 1) /= 16#6F#
        or Data (First + 2) /= 16#69#
        or Data (First + 3) /= 16#66#
      then
         return;
      end if;

      if W = 0 or H = 0
        or W > Unsigned_32 (Max_Width)
        or H > Unsigned_32 (Max_Height)
      then
         return;
      end if;

      if (Channels /= 3 and Channels /= 4) or Colorspace > 1 then
         return;
      end if;

      if W /= Unsigned_32 (Width (Img)) or H /= Unsigned_32 (Height (Img)) then
         return;
      end if;

      declare
         Index       : array (Index_Pos) of Color := [others => (0, 0, 0, 0)];
         Px          : Color := (0, 0, 0, 255);
         Pos         : Integer := First + 14;
         Last_Chunk  : constant Integer := Data'Last - 8;
         Total       : constant Natural := Natural (W) * Natural (H);
         Run         : Natural := 0;
         X, Y        : Natural := 0;
         B1, B2      : Unsigned_8;
      begin
         for I in 1 .. Total loop
            if Run > 0 then
               Run := Run - 1;
            else
               if Pos > Last_Chunk then
                  return;
               end if;
               B1 := Data (Pos);
               Pos := Pos + 1;

               if B1 = 16#FE# then
                  if Last_Chunk - Pos < 2 then
                     return;
                  end if;
                  Px.R := Channel (Data (Pos));
                  Px.G := Channel (Data (Pos + 1));
                  Px.B := Channel (Data (Pos + 2));
                  Pos := Pos + 3;

               elsif B1 = 16#FF# then
                  if Last_Chunk - Pos < 3 then
                     return;
                  end if;
                  Px := (R => Channel (Data (Pos)),
                     G => Channel (Data (Pos + 1)),
                     B => Channel (Data (Pos + 2)),
                     A => Channel (Data (Pos + 3)));
                  Pos := Pos + 4;

               elsif (B1 and 16#C0#) = 16#00# then
                  Px := Index (Index_Pos (B1 and 16#3F#));

               elsif (B1 and 16#C0#) = 16#40# then
                  Px.R := Px.R + Channel (Shift_Right (B1, 4) and 3) - 2;
                  Px.G := Px.G + Channel (Shift_Right (B1, 2) and 3) - 2;
                  Px.B := Px.B + Channel (B1 and 3) - 2;

               elsif (B1 and 16#C0#) = 16#80# then
                  if Pos > Last_Chunk then
                     return;
                  end if;
                  B2 := Data (Pos);
                  Pos := Pos + 1;
                  declare
                     Vg : constant Channel := Channel (B1 and 16#3F#) - 32;
                  begin
                     Px.R := Px.R + Vg - 8 + Channel (Shift_Right (B2, 4));
                     Px.G := Px.G + Vg;
                     Px.B := Px.B + Vg - 8 + Channel (B2 and 16#0F#);
                  end;
               else
                  Run := Natural (B1 and 16#3F#);
               end if;

               Index (Hash (Px)) := Px;
            end if;

            Set (Img, X, Y, Px);
            X := X + 1;
            if X = Natural (W) then
               X := 0;
               Y := Y + 1;
            end if;
         end loop;
      end;

      Ok := True;
   end Decode;
end Yarlib.QOI;