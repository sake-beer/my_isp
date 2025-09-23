#!/bin/perl
use strict;
use warnings;

my $INPUT_FILE = "image.ppm";
my $OUTPUT_FILE = "source.ppm";

open my $in, "<$INPUT_FILE" or die "Cannot open input file '$INPUT_FILE': $!";
open my $out, ">$OUTPUT_FILE" or die "Cannot open output file '$OUTPUT_FILE': $!";

my @d;
my $index   = 0;
my $width   = 0;
my $height  = 0;
my $max     = 0;
my $x       = 0;
my $y       = 0;
my $c       = 0;
while(<$in>){
    s/[\r\n]+//g;
    s/^\s+//;
    s/\s+$//;
    # print "$_\n";
    my @a = split( /\s+/, $_ );
    # print "@a\n";
    foreach (@a){
        if( $index==0 ){
            if( ($_ ne "p3") && ($_ ne "P3") ){
                die "[Error] Bad header $_\n";
            }
            $index++;
        } elsif( $index == 1 ){
            $width = $_;
            $index++;
        } elsif( $index == 2 ){
            $height = $_;
            $index++;
        } elsif( $index == 3 ){
            $max = $_;
            $index++;
        } else {
            $d[$y][$x][$c] = $_;
            $c++;
            $index++;
            if( $c == 3 ){
                $c=0;
                $x++;
                if( $x == $width ){
                    $x = 0;
                    $y++;
                }
            }
        }
    }
}
close($in);
print "$width x $height (max=$max)\n";

$width  = int($width / 4);
$height = int($height / 4);
$max    = $max*16 + 15;
printf $out "P3 $width $height $max\n";
for( $y=0; $y<$height; $y++ ){
    for( $x=0; $x<$width; $x++ ){
        for( my $c=0; $c<3; $c++ ){
            my $dd = 0;
            for( my $y0=0; $y0<4; $y0++ ){
                for( my $x0=0; $x0<4; $x0++ ){
                    $dd += $d[$y*4+$y0][$x*4+$x0][$c];
                }
            }
            printf $out "%6d", $dd;
        }
        print $out "\n";
    }
}
close($out);
