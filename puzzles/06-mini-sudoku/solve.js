"use strict";
const board=[1,2,0,4,0,4,1,0,0,1,4,0,4,0,0,1];
function search() {
  const i=board.indexOf(0);
  if(i===-1) {
    console.log(Array.from({length:4},(_,r)=>board.slice(r*4,r*4+4).join("")).join(" "));
    return;
  }
  const r=Math.floor(i/4),c=i%4;
  for(let n=1;n<=4;n++) {
    let ok=true;
    for(let j=0;j<4;j++) {
      const box=(Math.floor(r/2)*2+Math.floor(j/2))*4+Math.floor(c/2)*2+j%2;
      if(board[r*4+j]===n||board[j*4+c]===n||board[box]===n) ok=false;
    }
    if(ok){board[i]=n;search();board[i]=0;}
  }
}
search();
