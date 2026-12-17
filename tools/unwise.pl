use strict; use Compress::Raw::Zlib;
my ($in,$out)=@ARGV; local $/; open F,"<:raw",$in or die; my $d=<F>; close F;
my $pos=0x6e00; my $idx=0; my $len=length $d;
while($pos<$len-4){
  my ($inf,$st)=Compress::Raw::Zlib::Inflate->new(-WindowBits=>-MAX_WBITS, -Bufsize=>1<<20);
  my $chunk=substr($d,$pos); my $o; my $orig=length $chunk;
  $st=$inf->inflate($chunk,$o);
  if($st==Z_STREAM_END && length($o)>0){
    my $used=$orig-length($chunk);
    my $fn=sprintf("%s/%03d_%08x.bin",$out,$idx++,$pos);
    open O,">:raw",$fn; print O $o; close O;
    printf "%08x used=%d out=%d\n",$pos,$used,length $o;
    $pos+=$used; next;
  }
  $pos++;
}
