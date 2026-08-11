:- module(tracklog,[ 
    number//1,
    number_rounded//1,
    peek_sp//0,
    peek//1,
    days_between/3,
    month_name//1,
    current_date/1,
    add_days/3,
    possessive//1,
    textq//1,
    seq//1,
    sp//0,
    chrono//1,
    atom_text//1,
    hours_in_total//1,
    hours//1
]).

:- use_module(tracklog/core).
:- use_module(tracklog/chrono).
:- use_module(tracklog/dcg).
:- use_module(tracklog/dcg_english).
:- use_module(tracklog/io).
:- use_module(tracklog/nl_grammar).

