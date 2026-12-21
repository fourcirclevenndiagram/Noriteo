use strict;
use warnings;
sub count_tiles {
    my ($mask)=@_;
    return 1 if $mask==65535;
    my $i=0;$i++ while $mask&(1<<$i);
    my $total=0;
    if($i%4<3&&!($mask&(1<<($i+1)))){
        $total+=count_tiles($mask|(1<<$i)|(1<<($i+1)));
    }
    if($i<12&&!($mask&(1<<($i+4)))){
        $total+=count_tiles($mask|(1<<$i)|(1<<($i+4)));
    }
    return $total;
}
print count_tiles((1<<5)|(1<<6)),"\n";
