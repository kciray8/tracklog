:- module(tracklog_nl_grammar, [
    possessive//1,
    textq//1
    ]).

:- set_prolog_flag(double_quotes, chars).

:- use_module(core).

textq(Body) --> """", text(Body), """".

% fix them later
possessive(Person) --> {tracked(author(Person))}, !, "my".
possessive(_) --> "their".

object(Object) --> {tracked(author(Object))}, !, "me".
object(_) --> "them".

