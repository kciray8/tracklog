:- module(tracklog_io, [
    writes/1
]).

:- set_prolog_flag(double_quotes, chars).

writes(Chars) :-
    atom_chars(Atom, Chars),
    write(Atom).