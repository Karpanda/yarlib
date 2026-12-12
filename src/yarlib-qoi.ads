with Interfaces;
with Bedrock.Buffers; use Bedrock.Buffers;

package Yarlib.QOI with SPARK_MODE, Pure is
   type Byte_Array is array (Positive range <>) of Interfaces.Unsigned_8;

   procedure Decode
      (Data : Byte_Array;
       Img : out Image;
       Ok : out Boolean)
   with Pre => Data'Length >= 14;

end Yarlib.QOI;