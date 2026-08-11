:- module(dcg, [
    number//1,
    number_rounded//1,
    peek_sp//0,
    peek//1,
    seq//1,
    atom_text//1
]).

:- set_prolog_flag(double_quotes, chars).

number(N) -->
    { nonvar(N) },
    !,
    { number_chars(N, Chars) },
    Chars.

number(N) -->
    { var(N) },
    !,
    digits(Chars),
    { Chars \= [] },
    { number_chars(N, Chars) }.


number_rounded(N) -->
    { nonvar(N) },
    !,
    { format(chars(Chars), '~2f', [N]) },
    Chars.

number_rounded(N) -->
    { var(N) },
    !,
    digits(Chars),
    { Chars \= [] },
    { number_chars(N, Chars) }.

digits([D|Ds]) -->
    digit(D),
    digits(Ds).

digits([]) -->
    [].

digit(D) -->
    [D],
    { char_type(D, digit) ; D == '.' }.


peek(C), [C] --> [C].
peek_sp --> peek(' ').

seq([])     --> [].
seq([E|Es]) --> [E], seq(Es).

atom_name(Atom) -->
    [C],
    { code_type(C, lower) },
    atom_name_rest(Cs),
    { atom_codes(Atom, [C|Cs]) }.

atom_name_rest([C|Cs]) -->
    [C],
    { code_type(C, alnum) ; C == '_' },
    !,
    atom_name_rest(Cs).
atom_name_rest([]) -->
    [].

atom_text(A) --> 
    { nonvar(A) },
    !,
    { atom_chars(A, S) }, 
    seq(S).

atom_text(A) --> 
    { var(A) },
    !,
    atom_name(A).
