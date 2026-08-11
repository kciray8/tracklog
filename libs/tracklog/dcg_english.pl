:- module(dcg_english, [
    hours_in_total//1,
    hours//1
]).

:- set_prolog_flag(double_quotes, chars).
:- use_module(core).
:- use_module(dcg).

hours_word(Hours) --> {dif(Hours, 1)}, "hours".
hours_word(Hours) --> {Hours == 1}, "hour".

hours_in_total(Hours) --> 
    number(Hours), " ",  
    hours_word(Hours), " in total".

hours(Hours) --> number(Hours), " ", hours_word(Hours).

