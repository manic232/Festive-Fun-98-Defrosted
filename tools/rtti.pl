# Dump published properties (with getter/setter) of Delphi classes, including ancestors.
# Usage: perl rtti.pl <exe> <ClassName>...
use strict; local $/; open F,"<:raw",$ARGV[0] or die; my $d=<F>;
my $pe=unpack("V",substr($d,0x3c,4)); my $n=unpack("v",substr($d,$pe+6,2)); my $oh=unpack("v",substr($d,$pe+20,2)); my $ib=unpack("V",substr($d,$pe+24+28,4)); my @s;
for my $i(0..$n-1){my ($nm,$vs,$va,$rs,$rp)=unpack("a8VVVV",substr($d,$pe+24+$oh+40*$i,24)); push @s,[$vs,$va,$rs,$rp]}
sub o{my $va=shift()-$ib; for(@s){return $va-$_->[1]+$_->[3] if $va>=$_->[1] && $va<$_->[1]+$_->[2]} undef}
sub dw{my $o=o(shift); defined $o ? unpack("V",substr($d,$o,4)) : 0}
sub ss{my $o=o(shift); return "?" unless defined $o; substr($d,$o+1,ord substr($d,$o,1))}
my %vmt; for(my $off=0;$off<length($d)-4;$off+=4){ my $v=unpack("V",substr($d,$off,4)); next unless $v>$ib && $v<$ib+0x80000; my $va; for(@s){ $va=$off-$_->[3]+$_->[1]+$ib if $off>=$_->[3] && $off<$_->[3]+$_->[2] } next unless defined $va && $v==$va+76; my $cn=ss(dw($v-44)); $vmt{$cn}=$v if $cn=~/^T\w+$/ }
sub acc{my $a=shift; return sprintf("%08x",$a) if $a && ($a>>24)!=0xff && ($a>>24)!=0xfe; return sprintf("field+%x",$a&0xffffff) if ($a>>24)==0xff; return sprintf("virt+%x",$a&0xffff) if ($a>>24)==0xfe; "-"}
for my $cn (@ARGV[1..$#ARGV]){
  my $vmt=$vmt{$cn} or die "no class $cn\n"; my $ti=dw($vmt-60); print "== $cn (VMT $vmt)\n";
  while($ti){ my $p=$ti; my $kind=unpack("C",substr($d,o($p),1)); my $name=ss($p+1); $p+=2+length($name);
    my ($ct,$parent,$pc)=unpack("VVv",substr($d,o($p),10)); $p+=10; my $un=ss($p); $p+=1+length($un);
    my $cnt=unpack("v",substr($d,o($p),2)); $p+=2;
    for(1..$cnt){ my ($pt,$g,$st,$sp,$ix,$df,$ni)=unpack("VVVVVVv",substr($d,o($p),26)); my $pn=ss($p+26);
      printf "  %-22s get=%-12s set=%-12s (%s)\n",$pn,acc($g),acc($st),$name; $p+=27+length($pn) }
    $ti=$parent ? dw($parent) : 0 }
}
