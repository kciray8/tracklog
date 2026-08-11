:- module(utils, [
    search/1,
    search_term/1,
    track/1,
    parse/1,
    parse/2,
    check_tracked_data/0,
    print_entire_kb/0,
    check_db/0,
    search_dates/4
    ]).

:- set_prolog_flag(double_quotes, chars).

:- use_module(library(readutil)).
:- use_module(library(tracklog)).

predicate_indicator_term(Atom/X, Term) :-
    functor(Term, Atom, X).

print_derived_terms_if_needed(T) :-
    (current_prolog_flag(print_derived_terms, true)->
        write(core:derived(T)),
        writeln('.')
        ; true).

search(A/_) :-
    !,
    \+((
        call(core:derived(Q)),
        Q =.. [A|_],
        print_derived_terms_if_needed(Q),
        phrase(core:text(Q), S),
        atom_chars(Atom, S),
        writeln(Atom),
        fail
    )).

search(Q) :-
    compound(Q),
    !,
    \+((
        call(core:derived(Q)), 
        print_derived_terms_if_needed(Q), 
        phrase(core:text(Q), S), 
        atom_chars(Atom, S), 
        writeln(Atom), 
        fail
    )).


search(Atom) :-
    atom(Atom),
    !,
    \+((
    call(core:derived(Q)),
    Q =.. [Atom|_],
    search(Q),
    fail)).

search_term(Term) :- 
    \+((
    core:tracked(Q),
    contains_term(Term, Q),
    phrase((core:text(Q)), S), 
    atom_chars(Atom, S), 
    writeln(Atom), 
    fail
    )).

track(Str) :- 
    phrase((core:text(Term)), Str), 
    write(core:tracked(Term)),
    nl.

parse_and_write(Str) :- track(Str).

parse(Text, Body) :- phrase(core:text(Body), Text).
parse(Text) :- parse(Text, _).

check_db :- check_tracked_data.

check_tracked_data :- 
    findall(Tracked, core:tracked(Tracked), AllTrackedThings),
    check_tracked_data_is_parseable(AllTrackedThings).

:- multifile prolog:error_message//1.
prolog:error_message(unable_to_parse(Text, Body)) -->
    [ 'Unable to parse  ~p from ~p'-[Text, Body] ].
prolog:error_message(unable_to_generate_text(Body)) -->
    [ 'Unable to generate text from: ~p'-[Body] ].

check_tracked_data_is_parseable([]).
check_tracked_data_is_parseable([H|T]) :-
    (parse(Text, H) -> 
        (parse(Text, _) -> true ; 
            (throw(error(unable_to_parse(Text, H),context(check_tracked_data_is_parseable/1, _))))
        ); 
        throw(error(unable_to_generate_text(H), context(check_tracked_data_is_parseable/1, _)))
    ),
    check_tracked_data_is_parseable(T).

:- catch(
       check_tracked_data,
       Error,
       (
            print_message(error, Error), 
            nl,
            writeln('Press Enter to exit...'),
            read_line_to_string(user_input, _),
            halt(0)
       )
   ).


search_dates(From, To, Date, Query) :-
    dif(From, To),
    copy_term(Date-Query, DateCopy-QueryCopy),
    Date = From,
    search(Query),
    add_days(From, 1, NewFrom),
    search_dates(NewFrom, To, DateCopy, QueryCopy).

search_dates(From, From, Date, Query) :-
    Date = From,
    search(Query).

print_entire_kb :- 
    \+((
    core:tracked(Q),
    phrase((core:text(Q)), S), 
    atom_chars(Atom, S), 
    writeln(Atom), 
    fail
    )).
