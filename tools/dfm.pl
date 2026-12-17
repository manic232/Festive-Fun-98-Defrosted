use strict; local $/; open F,"<:raw",$ARGV[0] or die; my $d=<F>; my $p=4; die "not TPF0" unless substr($d,0,4) eq "TPF0";
sub b{ord substr($d,$p++,1)} sub ss{my $l=b(); my $s=substr($d,$p,$l); $p+=$l; $s}
sub val{my $t=b();
 if($t==0){return "<null>"} if($t==1){my @a; while(ord substr($d,$p,1)){push @a,val()} $p++; return "(".join(", ",@a).")"}
 if($t==2){return unpack("c",substr($d,$p++,1))} if($t==3){my $v=unpack("s<",substr($d,$p,2));$p+=2;return $v}
 if($t==4){my $v=unpack("l<",substr($d,$p,4));$p+=4;return $v} if($t==5){$p+=10;return "<ext>"}
 if($t==6){return "'".ss()."'"} if($t==7){return ss()} if($t==8){return "False"} if($t==9){return "True"}
 if($t==10){my $l=unpack("V",substr($d,$p,4)); $p+=4; my $s=substr($d,$p,$l); $p+=$l; return "{binary $l bytes ".(substr($s,4,2) eq "BM" || substr($s,0,2) eq "BM" ? "BM":"").substr($s,0,12)=~s/[^\x20-\x7e]/./gr."}"}
 if($t==11){my @a; while(1){my $s=ss(); last if $s eq ""; push @a,$s} return "[".join(",",@a)."]"}
 if($t==12){my $l=unpack("V",substr($d,$p,4)); $p+=4; my $s=substr($d,$p,$l); $p+=$l; return "'$s'"}
 if($t==13){return "nil"} if($t==14){my @a; while(ord substr($d,$p,1)){$p++; my @pp; while(ord substr($d,$p,1)){my $n=ss(); push @pp,"$n=".val()} $p++; push @a,"item(".join(" ",@pp).")"} $p++; return "<".join(" ",@a).">"}
 if($t==18){my $l=unpack("V",substr($d,$p,4)); $p+=4; my $s=substr($d,$p,$l*2); $p+=$l*2; $s=~s/\0//g; return "'$s'"}
 return "<type$t>"}
sub obj{my $ind=shift; my $f=ord substr($d,$p,1); if(($f&0xf0)==0xf0){$p++; $p++ if $f&2;} my $cls=ss(); my $nm=ss(); print "  "x$ind,"object $nm: $cls\n";
 while(ord substr($d,$p,1)){my $n=ss(); my $v=val(); $v=substr($v,0,200); print "  "x($ind+1),"$n = $v\n"} $p++;
 while(ord substr($d,$p,1)){obj($ind+1)} $p++; print "  "x$ind,"end\n"}
obj(0);
