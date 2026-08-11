:- module(chrono, [
    days_between/3,
    month_name//1,
    current_date/1,
    add_days/3,
    sp//0,
    chrono//1
]).

:- set_prolog_flag(double_quotes, chars).

sp --> " ".

month_name(1)  --> "January".
month_name(2)  --> "February".
month_name(3)  --> "March".
month_name(4)  --> "April".
month_name(5)  --> "May".
month_name(6)  --> "June".
month_name(7)  --> "July".
month_name(8)  --> "August".
month_name(9)  --> "September".
month_name(10) --> "October".
month_name(11) --> "November".
month_name(12) --> "December".

days_between(date(Y1, M1, D1), date(Y2, M2, D2), Days) :-
    date_time_stamp(date(Y1, M1, D1, 0, 0, 0, 0, -, -), Stamp1),
    date_time_stamp(date(Y2, M2, D2, 0, 0, 0, 0, -, -), Stamp2),
    Days is floor((Stamp2 - Stamp1) / 86400).


days_between(ms(From), ms(To), Days) :-
    Days is (To - From)/(1000 * 60 * 60 * 24).

current_timestamp_ms(Ms) :-
    get_time(T),
    Ms is round(T * 1000).

%SWI - specific
current_date(date(Y, M, D)) :-
    get_time(T),
    stamp_date_time(T, date(Y, M, D, _, _, _, _, _, _), local).

add_days(date(Y, M, D), N, date(Y2, M2, D2)) :-
    date_time_stamp(date(Y, M, D, 0, 0, 0, 0, -, -), Stamp),
    Stamp2 is Stamp + N * 86400,
    stamp_date_time(Stamp2, date(Y2, M2, D2, _, _, _, _, _, _), 'UTC').


chrono(date(Year, Month, Day)) -->
    month_name(Month),
    " ",
    number(Day),
    ", ", 
    number(Year).

chrono(date(Year, Month)) -->
    month_name(Month),
    ", ",
    number(Year).

chrono(ms(Milliseconds)) -->
    number(Milliseconds). % change it so I have 2026-06-09T07:17:32.123Z here 
