use strict;
use warnings;
my @b=(1,2,0,4,0,4,1,0,0,1,4,0,4,0,0,1);
sub search {
    my ($i)=@_;
    $i++ while $i<16 && $b[$i];
    if($i==16){
        print join(" ",map { join("",@b[4*$_..4*$_+3]) } 0..3),"\n";
        return;
    }
    my ($r,$c)=(int($i/4),$i%4);
    N: for my $n(1..4){
        for my $j(0..3){
            my $box=(int($r/2)*2+int($j/2))*4+int($c/2)*2+$j%2;
            next N if $b[$r*4+$j]==$n||$b[$j*4+$c]==$n||$b[$box]==$n;
        }
        $b[$i]=$n;search($i+1);$b[$i]=0;
    }
}
search(0);
