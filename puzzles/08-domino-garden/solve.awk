# POSIX AWK uses an array for occupancy, without nonportable bitwise functions.
function count(    i,j,total) {
    for(i=0;i<16 && occupied[i];i++);
    if(i==16)return 1
    total=0;occupied[i]=1
    j=i+1
    if(i%4<3 && !occupied[j]){
        occupied[j]=1;total+=count();occupied[j]=0
    }
    j=i+4
    if(i<12 && !occupied[j]){
        occupied[j]=1;total+=count();occupied[j]=0
    }
    occupied[i]=0
    return total
}
BEGIN {occupied[5]=occupied[6]=1;print count()}
