#!/usr/bin/perl
# Builds the patched Festive Fun 98 screensaver from the original.
#
#   perl tools/build.pl [original.scr] [output.scr]
#
# Steps:
#   1. apply the in-place patches in patches/NN_*.asm (blocks marked ;@ VA=..)
#   2. assemble patches/cave.asm into a new PE section ".ff98" (VA 0x57F000)
#   3. append the "Splash Screens" group + 2 checkboxes to the TFRMCONFIGURE
#      form resource, store the new form in .ff98 and repoint the resource
#      and give the About box (TFRMINFO, the Info button) the version in VERSION
#   4. fix up the PE header (section count, image size)
use strict; use warnings; use File::Temp qw(tempdir); use File::Basename qw(dirname);
use Cwd qw(abs_path); use File::Glob qw(bsd_glob); use File::Path qw(make_path);

my $root = abs_path(dirname(abs_path($0)) . "/..");
my $in   = $ARGV[0] // "$root/original/Festive Fun 98.scr";
my $out  = $ARGV[1] // "$root/build/Festive Fun 98.scr";
my $nasm = "$root/tools/nasm/nasm.exe";
my $tmp  = tempdir(CLEANUP => 1);
{ # run nasm from a path without spaces
  open my $N, "<:raw", $nasm or die "$nasm: $!"; local $/; my $nb = <$N>; close $N;
  open my $W, ">:raw", "$tmp/nasm.exe" or die; print $W $nb; close $W; chmod 0755, "$tmp/nasm.exe"; $nasm = "$tmp/nasm.exe" }

# The one place the version is set; installer/build_installer.ps1 reads it too.
open my $VF, "<", "$root/VERSION" or die "VERSION: $!"; my $version = <$VF>; close $VF; $version =~ s/\s+//g;
die "VERSION must look like 1.6 or 1.6.4, not '$version'\n" unless $version =~ /^\d+\.\d+(\.\d+)?$/;

local $/; open my $F, "<:raw", $in or die "$in: $!"; my $d = <$F>; close $F;

# ---------------------------------------------------------------- PE helpers
my $pe   = unpack("V", substr($d, 0x3c, 4));
my $nsec = unpack("v", substr($d, $pe+6, 2));
my $ohsz = unpack("v", substr($d, $pe+20, 2));
my $opt  = $pe + 24;
my $ib   = unpack("V", substr($d, $opt+28, 4));
my $salign = unpack("V", substr($d, $opt+32, 4));
my $falign = unpack("V", substr($d, $opt+36, 4));
my $sechdr = $opt + $ohsz;
my @s; for my $i (0..$nsec-1) { my ($nm,$vs,$va,$rs,$rp) = unpack("a8VVVV", substr($d, $sechdr+40*$i, 24)); push @s, [$vs,$va,$rs,$rp] }
sub rva2off { my $r = shift; for (@s) { return $r-$_->[1]+$_->[3] if $r >= $_->[1] && $r < $_->[1]+$_->[2] } die sprintf("RVA %x not in file\n", $r) }
sub align { my ($v,$a) = @_; int(($v+$a-1)/$a)*$a }
sub assemble { my ($src, $org) = @_;
  open my $A, ">", "$tmp/a.asm" or die; print $A $org ? "bits 32\norg $org\n$src" : $src; close $A;
  system($nasm, "-f", "bin", "-o", "$tmp/a.bin", "$tmp/a.asm") == 0 or die "nasm failed\n";
  open my $B, "<:raw", "$tmp/a.bin"; my $b = <$B>; close $B; $b // "" }

# ---------------------------------------------------- 1. in-place patches
opendir(my $PD, "$root/patches") or die "patches: $!";
my @patches = map { "$root/patches/$_" } sort grep { /^\d\d_.*\.asm$/ } readdir $PD; closedir $PD;
for my $pf (@patches) {
  open my $P, "<", $pf or die "$pf: $!"; my $src = <$P>; close $P;
  while ($src =~ /^;@\s*VA=(0x[0-9a-fA-F]+)(?:\s+EXPECT=([0-9a-fA-F]+))?[^\n]*\n(.*?)^;@\s*END/msg) {
    my ($va, $exp, $code) = (hex $1, $2, $3);
    my $bin = assemble($code, $va); my $off = rva2off($va - $ib);
    if (defined $exp) {
      my $orig = substr($d, $off, length($exp)/2);
      die sprintf("%s: original bytes at %x differ (found %s)\n", $pf, $va, uc unpack("H*", $orig)) unless lc unpack("H*", $orig) eq lc $exp;
      die sprintf("%s: patch at %x is %d bytes, more than the %d replaced\n", $pf, $va, length $bin, length($exp)/2) if length($bin) > length($exp)/2;
    }
    substr($d, $off, length $bin) = $bin;
    printf "  patch  %-24s %08x  %3d bytes\n", (split m{/}, $pf)[-1], $va, length $bin;
  }
}

# ---------------------------------------------------- 2. new section code
my $newrva = align($s[-1][1] + ($s[-1][0] > $s[-1][2] ? $s[-1][0] : $s[-1][2]), $salign);
open my $C, "<", "$root/patches/cave.asm" or die; my $cave_src = <$C>; close $C;
$cave_src =~ /^org\s+(0x[0-9a-fA-F]+)/m or die "cave.asm needs an org\n";
die sprintf("cave.asm org %s but new section is at %x\n", $1, $newrva+$ib) unless hex($1) == $newrva + $ib;
my $sect = assemble($cave_src, undef);
for my $k (0..37) { die "cave.asm entry $k is not a 5-byte jmp at +".(5*$k)."\n" unless substr($sect, 5*$k, 1) eq "\xE9" }
printf "  cave   %d bytes at %08x\n", length $sect, $newrva + $ib;

# ---------------------------------------------------- 3. Settings form
sub ss { my $s = shift; chr(length $s) . $s }
sub int_val { my $v = shift; return "\x02" . pack("c", $v) if $v >= -128 && $v <= 127; return "\x03" . pack("s<", $v) if $v >= -32768 && $v <= 32767; "\x04" . pack("l<", $v) }
sub prop { my ($n, $v) = @_; my $val;
  if (ref $v eq 'ARRAY') { $val = "\x01" . join("", map { "\x06" . ss($_) } @$v) . "\0" }  # string list
  elsif (ref $v eq 'SCALAR') { $val = $$v eq 'True' ? "\x09" : $$v eq 'False' ? "\x08" : "\x07" . ss($$v) }  # bool/ident
  elsif ($v =~ /^-?\d+$/) { $val = int_val($v) } else { $val = "\x06" . ss($v) }
  ss($n) . $val }
sub obj { my ($cls, $name, $props, @kids) = @_;
  ss($cls) . ss($name) . join("", map { prop(@$_) } @$props) . "\0" . join("", @kids) . "\0" }

my $chk1 = obj("TCheckBox", "chkSkipStartup", [[Left=>15],[Top=>20],[Width=>140],[Height=>17],
              [Caption=>"Skip at start-up"],[TabOrder=>0]]);
my $chk2 = obj("TCheckBox", "chkSkipSettings", [[Left=>170],[Top=>20],[Width=>140],[Height=>17],
              [Caption=>"Skip in Settings"],[TabOrder=>1]]);
my $gb   = obj("TGroupBox", "gbSplash", [[Left=>15],[Top=>355],[Width=>320],[Height=>45],
              [Caption=>" Splash Screens : "],[TabOrder=>12],[Visible=>\"False"]], $chk1, $chk2);
my $cbx  = obj("TComboBox", "cbxDisplays", [[Left=>15],[Top=>18],[Width=>290],[Height=>21],
              [Style=>\"csDropDownList"],[ItemHeight=>13],
              ["Items.Strings"=>["Main display only (uses Display Mode)",
                                 "Each display, at its native resolution",
                                 "One picture across all displays (native)"]],[TabOrder=>0]]);
my $gb2  = obj("TGroupBox", "gbDisplays", [[Left=>15],[Top=>405],[Width=>320],[Height=>50],
              [Caption=>" Multiple Displays : "],[TabOrder=>13],[Visible=>\"False"]], $cbx);
my @chars;
{ my $i = 0;
  for (["chkAngels","Angels",10,52], ["chkPenguins","Penguins",68,62], ["chkStars","Stars",134,46],
       ["chkTeddies","Teddy bears",184,78], ["chkHolly","Holly",266,44]) {
    push @chars, obj("TCheckBox", $_->[0], [[Left=>$_->[2]],[Top=>18],[Width=>$_->[3]],[Height=>17],
                     [Caption=>$_->[1]],[TabOrder=>$i++]]) } }
my $chkTog = obj("TCheckBox", "chkTogether", [[Left=>10],[Top=>40],[Width=>182],[Height=>17],
              [Caption=>"Keep them together in one scene"],[TabOrder=>5]]);
my $lbA1 = obj("TLabel", "lblAmtFewer", [[Left=>10],[Top=>66],[Width=>30],[Height=>13],[Caption=>"Fewer"]]);
my $lbA2 = obj("TLabel", "lblAmtMore", [[Left=>154],[Top=>66],[Width=>24],[Height=>13],[Caption=>"More"]]);
my $tbA  = obj("TTrackBar", "tbAmount", [[Left=>40],[Top=>61],[Width=>112],[Height=>26],[Max=>6],
              [Orientation=>\"trHorizontal"],[Frequency=>1],[Position=>3],[TabOrder=>7],
              [ThumbLength=>20],[TickMarks=>\"tmBottomRight"],[TickStyle=>\"tsAuto"]]);
my $chkW = obj("TCheckBox", "chkWander", [[Left=>196],[Top=>65],[Width=>115],[Height=>17],
              [Caption=>"Let them wander"],[TabOrder=>8]]);
my $chkE = obj("TCheckBox", "chkSpread", [[Left=>196],[Top=>40],[Width=>115],[Height=>17],
              [Caption=>"Spread out evenly"],[TabOrder=>6]]);
my $chkH = obj("TCheckBox", "chkHollyTurn", [[Left=>10],[Top=>90],[Width=>240],[Height=>17],
              [Caption=>"Holly's own scene takes turns too"],[TabOrder=>9]]);
my $gb3  = obj("TGroupBox", "gbScene", [[Left=>15],[Top=>460],[Width=>320],[Height=>114],
              [Caption=>" Characters : "],[TabOrder=>14],[Visible=>\"False"]], @chars, $chkTog, $lbA1, $lbA2, $tbA, $chkW, $chkE, $chkH);
my $cbx4 = obj("TComboBox", "cbxBackground", [[Left=>10],[Top=>18],[Width=>135],[Height=>21],
              [Style=>\"csDropDownList"],[ItemHeight=>13],
              ["Items.Strings"=>["Original", "Christmas tree", "Ice", "Starry sky",
                                 "Red", "Black", "Random"]],[TabOrder=>0]]);
my $gb4  = obj("TGroupBox", "gbBackground", [[Left=>15],[Top=>579],[Width=>155],[Height=>50],
              [Caption=>" Background : "],[TabOrder=>15],[Visible=>\"False"]], $cbx4);
my $lv1  = obj("TLabel", "lblVolOff", [[Left=>7],[Top=>20],[Width=>16],[Height=>13],[Caption=>"Off"]]);
my $lv2  = obj("TLabel", "lblVolMax", [[Left=>123],[Top=>20],[Width=>20],[Height=>13],[Caption=>"Max"]]);
my $tbv  = obj("TTrackBar", "tbVolume", [[Left=>32],[Top=>17],[Width=>90],[Height=>26],[Max=>10],
              [Orientation=>\"trHorizontal"],[Frequency=>1],[Position=>10],[TabOrder=>0],
              [ThumbLength=>20],[TickMarks=>\"tmBottomRight"],[TickStyle=>\"tsAuto"]]);
my $gb5  = obj("TGroupBox", "gbVolume", [[Left=>180],[Top=>579],[Width=>155],[Height=>50],
              [Caption=>" Music Volume : "],[TabOrder=>16],[Visible=>\"False"]], $lv1, $lv2, $tbv);
my $btnD = obj("TButton", "btnDefaults", [[Left=>97],[Top=>365],[Width=>75],[Height=>25],
              [Caption=>"&Defaults"],[TabOrder=>17],[Visible=>\"False"]]);

# locate RCDATA / TFRMCONFIGURE in the resource directory
my $rsrc_rva = unpack("V", substr($d, $opt+96+8*2, 4)); my $rbase = rva2off($rsrc_rva);
sub rname { my $v = shift; return $v unless $v & 0x80000000; my $p = $rbase + ($v & 0x7fffffff); my $l = unpack("v", substr($d,$p,2)); my $s = substr($d,$p+2,$l*2); $s =~ s/\0//g; $s }
sub rdir { my ($off, $want) = @_; my ($nn,$ni) = unpack("vv", substr($d, $rbase+$off+12, 4));
  for my $k (0..$nn+$ni-1) { my ($n,$v) = unpack("VV", substr($d, $rbase+$off+16+8*$k, 8)); return $v if !defined $want || rname($n) eq $want } die "resource $want not found\n" }
sub form { my $name = shift; my $e = rdir(rdir(rdir(0, 10) & 0x7fffffff, $name) & 0x7fffffff, undef);  # -> entry, size, data
  die "unexpected resource layout\n" if $e & 0x80000000;
  my ($rva, $size) = unpack("VV", substr($d, $rbase+$e, 8)); ($rbase+$e, $size, substr($d, rva2off($rva), $size)) }
sub store_form { my ($name, $entry, $old_size, $new) = @_;          # append to .ff98, repoint the resource
  $sect .= "\0" x (align(length $sect, 16) - length $sect);
  my $rva = $newrva + length $sect; $sect .= $new;
  substr($d, $entry, 8) = pack("VV", $rva, length $new);
  printf "  form   %-13s %d -> %d bytes at %08x\n", $name, $old_size, length $new, $rva + $ib }
my ($entry, $dfm_size, $dfm) = form("TFRMCONFIGURE");
die "TFRMCONFIGURE does not end with the root terminator\n" unless substr($dfm, -1) eq "\0";
my $newdfm = substr($dfm, 0, -1) . $gb . $gb2 . $gb3 . $gb4 . $gb5 . $btnD . "\0";

store_form("TFRMCONFIGURE", $entry, $dfm_size, $newdfm);

# About box: "Version 1.6" in the original. The label sizes itself to its text,
# so its left edge moves too, to keep it centred in the 222-pixel box.
{ my ($ie, $isize, $info) = form("TFRMINFO");
  my $text = "Version $version"; my $w = 53 - 3 - 2*6;              # "Version " alone; a dot is 3 wide, a digit 6
  $w += $_ eq "." ? 3 : 6 for split //, $version;
  my $label = ss("TLabel") . ss("lblVersion");
  my $n = $info =~ s/(\Q$label\E)\x04Left\x02\x54(.*?)\x07Caption\x06\x0BVersion 1\.6/$1 . prop(Left => int((222-$w)\/2)) . $2 . prop(Caption => $text)/se;
  die "TFRMINFO: version label not as expected\n" unless $n;
  store_form("TFRMINFO", $ie, $isize, $info) }

# ---------------------------------------------------- 4. add the section
my $vsize = length $sect; my $rawsize = align($vsize, $falign);
my $rawptr = align(length $d, $falign);
my $hdr = $sechdr + 40*$nsec;
die "no room for another section header\n" if $hdr + 40 > $s[0][3];
{ my ($hn,$hvs,$hva,$hrs) = unpack("a8VVV", substr($d, $hdr, 20));   # Borland leaves an unused, empty
  die "section header area not empty\n" if $hn =~ /[^\0]/ || $hvs || $hrs; }  # header here: allowed
substr($d, $hdr, 40) = pack("a8VVVVVVvvV", ".ff98", $vsize, $newrva, $rawsize, $rawptr, 0, 0, 0, 0, 0xE0000060);
$d .= "\0" x ($rawptr - length $d);
$d .= $sect . "\0" x ($rawsize - $vsize);
substr($d, $pe+6, 2) = pack("v", $nsec+1);
substr($d, $opt+56, 4) = pack("V", align($newrva + $vsize, $salign));   # SizeOfImage

make_path(dirname($out));
open my $O, ">:raw", $out or die "$out: $!"; print $O $d; close $O;
printf "built %s (%d bytes)\n", $out, length $d;
