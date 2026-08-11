:- module(prototracker,[ 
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

:- use_module(prototracker/utils).