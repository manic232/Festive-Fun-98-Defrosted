use strict; local $/; open F,"<:raw",$ARGV[0] or die; my $d=<F>;
my $pe=unpack("V",substr($d,0x3c,4)); my $n=unpack("v",substr($d,$pe+6,2)); my $ts=unpack("V",substr($d,$pe+8,4));
my $oh=unpack("v",substr($d,$pe+20,2)); my $o=$pe+24; my $ib=unpack("V",substr($d,$o+28,4));
printf "timestamp %s  imagebase %x  entry %x\n", scalar gmtime($ts), $ib, unpack("V",substr($d,$o+16,4));
my @s; my $sec=$o+$oh;
for my $i(0..$n-1){my ($nm,$vs,$va,$rs,$rp)=unpack("a8VVVV",substr($d,$sec+40*$i,24)); $nm=~s/\0//g; push @s,[$nm,$vs,$va,$rs,$rp]; printf "%-8s va=%6x vs=%6x raw=%6x rs=%6x\n",$nm,$va,$vs,$rp,$rs}
sub r2o{my $r=shift; for(@s){return $r-$_->[2]+$_->[4] if $r>=$_->[2] && $r<$_->[2]+($_->[1]>$_->[3]?$_->[1]:$_->[3])} -1}
sub cstr{my $x=shift; my $e=index($d,"\0",$x); substr($d,$x,$e-$x)}
my $imp=unpack("V",substr($d,$o+96+8,4));
my $i=r2o($imp);
while(1){my ($ilt,$t,$f,$nm,$iat)=unpack("V5",substr($d,$i,20)); last unless $nm; my $dll=cstr(r2o($nm)); my @fn; my $p=r2o($ilt||$iat);
 while(1){my $e=unpack("V",substr($d,$p,4)); last unless $e; push @fn, ($e&0x80000000)?"#".($e&0xffff):cstr(r2o($e)+2); $p+=4}
 print "\n[$dll] ",join(", ",@fn),"\n"; $i+=20}
