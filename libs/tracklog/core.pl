:- module(core, [
    derived/1,
    tracked/1,
    text//1
    ]).

:- use_module(dcg).
:- use_module(chrono).

:- multifile derived/1.
:- multifile tracked/1.
:- multifile text//1.

derived(P) :- tracked(P).
