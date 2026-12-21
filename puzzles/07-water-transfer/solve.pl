use strict;
use warnings;
my @cap=(10,7,3);
my @q=([ [10,0,0], [] ]);
my %seen=("10,0,0"=>1);
while(@q){
    my ($s,$path)=@{shift @q};
    if(join(",",@$s) eq "5,5,0"){
        print join(" ",scalar(@$path),@$path),"\n";exit;
    }
    for my $i(0..2){for my $j(0..2){
        next if $i==$j;
        my $room=$cap[$j]-$s->[$j];
        my $amount=$s->[$i]<$room?$s->[$i]:$room;
        next unless $amount;
        my @t=@$s;$t[$i]-=$amount;$t[$j]+=$amount;
        next if $seen{join(",",@t)}++;
        my $move=chr(65+$i).chr(65+$j);
        push @q,[\@t,[@$path,$move]];
    }}
}
print "NO SOLUTION\n";
