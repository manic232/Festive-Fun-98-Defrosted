# List Delphi classes (VMTs) with their published methods and fields.
# Usage: perl vmt.pl <exe> [ClassName...]
use strict; local $/; open F,"<:raw",$ARGV[0] or die; my $d=<F>; my %want=map{$_=>1}@ARGV[1..$#ARGV];
my $pe=unpack("V",substr($d,0x3c,4)); my $n=unpack("v",substr($d,$pe+6,2)); my $oh=unpack("v",substr($d,$pe+20,2)); my $ib=unpack("V",substr($d,$pe+24+28,4)); my @s;
for my $i(0..$n-1){my ($nm,$vs,$va,$rs,$rp)=unpack("a8VVVV",substr($d,$pe+24+$oh+40*$i,24)); push @s,[$vs,$va,$rs,$rp]}
sub o{my $va=shift()-$ib; for(@s){return $va-$_->[1]+$_->[3] if $va>=$_->[1] && $va<$_->[1]+$_->[2]} undef}
sub dw{my $o=o(shift); defined $o ? unpack("V",substr($d,$o,4)) : undef}
sub ss{my $o=o(shift); return undef unless defined $o; substr($d,$o+1,ord substr($d,$o,1))}
for(my $off=0; $off<length($d)-4; $off+=4){
  my $v=unpack("V",substr($d,$off,4)); next unless $v>$ib && $v<$ib+0x80000;
  # candidate: dword at off is vmtSelfPtr pointing to VMT = va(off)+76
  my $va; for(@s){ if($off>=$_->[3] && $off<$_->[3]+$_->[2]){ $va=$off-$_->[3]+$_->[1]+$ib } } next unless defined $va;
  next unless $v==$va+76; my $vmt=$v;
  my $cn=ss(dw($vmt-44)); next unless defined $cn && $cn=~/^T\w+$/;
  next if %want && !$want{$cn};
  my $par=dw($vmt-36); my $pn= $par ? ss(dw(dw($par)-44)) : "";
  printf "%s  VMT=%08x  parent=%s  size=%d\n",$cn,$vmt,$pn//"?",dw($vmt-40);
  next unless %want;
  my $mt=dw($vmt-52); if($mt){ my $c=unpack("v",substr($d,o($mt),2)); my $p=$mt+2; for(1..$c){ my ($sz,$addr)=unpack("vV",substr($d,o($p),6)); printf "   method %08x %s\n",$addr,ss($p+6); $p+=$sz } }
  my $ft=dw($vmt-56); if($ft){ my $c=unpack("v",substr($d,o($ft),2)); my $p=$ft+6; for(1..$c){ my ($fo,$ci)=unpack("Vv",substr($d,o($p),6)); printf "   field +%04x %s\n",$fo,ss($p+6); $p+=7+length(ss($p+6)) } }
  # virtual methods (first few after vmt)
}
