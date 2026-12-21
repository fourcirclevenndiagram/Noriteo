#!/usr/bin/env zsh
# Zsh uses 1-based arrays and arithmetic expressions for row masks.
typeset -a lens=(3 2 3 2 3) clues=(1 31 111 13 1) rows

valid() {
    local -i c r run
    local got
    for ((c=0;c<5;c++)); do
        got="";run=0
        for ((r=1;r<=6;r++)); do
            if ((r<=5 && (rows[r] & (1<<c)))); then
                ((run++))
            elif ((run)); then
                got+=$run;run=0
            fi
        done
        [[ $got == ${clues[c+1]} ]] || return 1
    done
    return 0
}
search() {
    local -i r=$1 s y x
    local -a output
    local bits
    if ((r==6)); then
        if valid; then
            for ((y=1;y<=5;y++)); do
                bits=""
                for ((x=0;x<5;x++)); do bits+=$(( (rows[y]>>x)&1 )); done
                output+=("$bits")
            done
            print -r -- "${(j: :)output}"
        fi
        return
    fi
    for ((s=0;s<=5-lens[r];s++)); do
        rows[r]=$(( ((1<<lens[r])-1)<<s ))
        search $((r+1))
    done
}
search 1
