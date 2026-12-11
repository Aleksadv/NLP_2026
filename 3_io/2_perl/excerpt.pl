use strict;
use warnings;
use open qw(:std :encoding(UTF-8));
$|=1;
sub ask { print $_[0]; defined(my $v=<STDIN>) or die "missing input\n"; chomp $v; return $v }
my $path=ask("File: ");
my $first=ask("From: ");
my $last=ask("To: ");
die "invalid range\n" unless $first =~ /^\d+$/ && $last =~ /^\d+$/ && $first>=1 && $last>=$first;
open my $in, '<', $path or die "$path: $!";
die "same file\n" if -e 'excerpt.txt' && (stat $in)[1] == (stat 'excerpt.txt')[1] && (stat $in)[0] == (stat 'excerpt.txt')[0];
open my $out, '>', 'excerpt.txt' or die $!;
my $n=0;
while (my $s=<$in>) {
    ++$n; next if $n<$first;
    chomp $s;
    my $row="$n: $s\n";
    print $row; print {$out} $row;
    last if $n==$last;
}
close $out or die $!;
