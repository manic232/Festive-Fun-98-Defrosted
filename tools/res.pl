use strict; local $/; open F,"<:raw",$ARGV[0] or die; my $d=<F>; my $out=$ARGV[1];
my $pe=unpack("V",substr($d,0x3c,4)); my $n=unpack("v",substr($d,$pe+6,2)); my $oh=unpack("v",substr($d,$pe+20,2)); my $o=$pe+24;
my @s; my $sec=$o+$oh; for my $i(0..$n-1){my ($nm,$vs,$va,$rs,$rp)=unpack("a8VVVV",substr($d,$sec+40*$i,24)); push @s,[$nm,$vs,$va,$rs,$rp]}
sub r2o{my $r=shift; for(@s){return $r-$_->[2]+$_->[4] if $r>=$_->[2] && $r<$_->[2]+$_->[1]} -1}
my $rva=unpack("V",substr($d,$o+96+16,4)); my $base=r2o($rva);
my %types=(1=>"CURSOR",2=>"BITMAP",3=>"ICON",4=>"MENU",5=>"DIALOG",6=>"STRING",10=>"RCDATA",12=>"GROUP_CURSOR",14=>"GROUP_ICON",16=>"VERSION",23=>"HTML",24=>"MANIFEST");
sub nm{my $v=shift; if($v&0x80000000){my $p=$base+($v&0x7fffffff); my $l=unpack("v",substr($d,$p,2)); my $s=substr($d,$p+2,$l*2); $s=~s/\0//g; return $s} return $v}
sub dir{my ($off,$path)=@_; my ($nn,$ni)=unpack("vv",substr($d,$base+$off+12,4));
 for my $k(0..$nn+$ni-1){my ($name,$val)=unpack("VV",substr($d,$base+$off+16+8*$k,8)); my $nmv=nm($name);
  if($val&0x80000000){dir($val&0x7fffffff,[@$path,$nmv])} else { my ($drva,$sz)=unpack("VV",substr($d,$base+$val,8)); my $t=$path->[0]; $t=$types{$t}//$t;
   printf "%-12s %-24s lang=%-5s size=%d\n",$t,$path->[1],$nmv,$sz;
   if($out){my $fn="$out/$t-$path->[1]"; $fn=~s/[^\w\/\-.:]/_/g; open O,">:raw",$fn; print O substr($d,r2o($drva),$sz); close O}}}}
dir(0,[]);
