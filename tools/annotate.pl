# Annotate ndisasm output with strings referenced by immediates and known symbol names.
# Usage: perl annotate.pl <exe> <code.asm> <symbols.txt>   (symbols: "hexaddr name" per line)
use strict; my ($exe,$asm,$symf)=@ARGV; local $/; open F,"<:raw",$exe or die; my $d=<F>; close F; $/="\n";
my %sym; if($symf && open S,"<",$symf){ while(<S>){ $sym{lc $1}=$2 if /^\s*(?:0x)?([0-9a-fA-F]+)\s+(\S+)/ } }
my $ib=0x400000; my @sec=([0x1000,0x6a000,0x400],[0x6b000,0x1200,0x6a400]);
sub o{my $va=shift()-$ib; for(@sec){return $va-$_->[0]+$_->[2] if $va>=$_->[0] && $va<$_->[0]+$_->[1]} undef}
sub str{my $va=hex shift; my $o=o($va); return undef unless defined $o;
  my $len=unpack("V",substr($d,$o-4,4)); if($len>0 && $len<200){ my $s=substr($d,$o,$len); return "'$s'" if $s=~/^[\x20-\x7e]+$/ }
  my $l=ord substr($d,$o,1); if($l>2 && $l<64){ my $s=substr($d,$o+1,$l); return "ss'$s'" if $s=~/^[\x20-\x7e]+$/ } undef}
open A,"<",$asm or die; while(<A>){ chomp; my $c="";
  if(/^([0-9A-F]{8})/ && $sym{lc $1}){ print "\n; ==== $sym{lc $1} ====\n" }
  for my $h (/0x([0-9a-f]{6,8})\b/g){ if($sym{lc sprintf("%08x",hex $h)}){ $c.=" <".$sym{lc sprintf("%08x",hex $h)}.">" } elsif(defined(my $s=str($h))){ $c.=" $s" } }
  print $c ? "$_ ;$c\n" : "$_\n" }
