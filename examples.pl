
/*
How to run this file: swipl examples.pl

You should see something like that in the terminal:
    Mindfulness in Plain English is identified by the Amazon Standard Identification Number (ASIN) B003XF1LKW
    I started reading Chapter 2 of Mindfulness in Plain English on June 3, 2026
    I read all of Chapter 2 of Mindfulness in Plain English between June 3, 2026 and June 12, 2026
    Tim Roughgarden is identified by https://timroughgarden.org
    Game Theory is identified by https://en.wikipedia.org/wiki/Game_theory
    Tim Roughgarden has lectures on Game Theory on https://www.youtube.com/playlist?list=PLEGCF-WLh2RJBqmxvZ0_ie-mleCFhi2N4
    (...)


How to search the knowledge base by term:
    ?- search_term(jack).

How to search by predicate
    ?- search(implemented_on(jack, _, _)).
*/

:- asserta(user:file_search_path(library, prototracker/libs)).
:- asserta(user:file_search_path(library, libs)).
:- set_prolog_flag(double_quotes, chars).

:- use_module(library(tracklog)).
:- use_module(library(prototracker)).

:- multifile user:file_search_path/2.
user:file_search_path(library, Lib) :-
    prolog_load_context(directory, Dir),
    directory_file_path(Dir, libs, Lib).

run :-  
    check_db,
    print_entire_kb.
:- initialization(run).

:- discontiguous text/3.
:- discontiguous tracked/1.

% we hook up our local predicates with library predicates
core:tracked(Fact) :- tracked(Fact).
core:text(Formula) --> text(Formula).

text(name(jack)) --> "I", peek_sp.

% === Example #1: Learning Tracker ===

% Assume that you want to track when you started reading some book
% Step 1: define all the used atoms
% If you bought the book on Kindle, I recommend you to use ASIN (Amazon Standard Identification Number)
% Otherwise (for PDF or printed books), use ISBN-13
tracked(def(mindfulness_in_plain_english, asin("B003XF1LKW"))).
% It will be generated as "mindfulness_in_plain_english is identified by the Amazon Standard Identification Number B003XF1LKW"
text(def(Thing, asin(ASIN))) -->
    text(name(Thing)), 
    " is identified by the Amazon Standard Identification Number (ASIN) ",
    seq(ASIN).

% Step 2: define the name of the book
text(name(mindfulness_in_plain_english)) --> "Mindfulness in Plain English".

% Step 3: define parsing grammar
text(started_reading_chapter_on(Person, Chapter, Book, Date)) -->
    text(name(Person)), " started reading Chapter ",
    number(Chapter), " of ",
    text(name(Book)), " on ",
    chrono(Date).

% Step 4: track it as "I started reading chapter 2 of Mindfulness in Plain English on June 3, 2026"
tracked(started_reading_chapter_on(jack, 2, mindfulness_in_plain_english, date(2026, 06, 3))).

% Now assume that you finished reading the entire chapter and want to track that fact
text(read_the_entire_chapter_from_to(Person, Chapter, Book, From, To)) -->
    text(name(Person)), " read all of Chapter ",
    number(Chapter),  " of ",
    text(name(Book)),  " between ",
    chrono(From), " and ",
    chrono(To).

% Tracked as "I read all of Chapter 2 of Mindfulness in Plain English between June 3, 2026 and June 12, 2026"
tracked(read_the_entire_chapter_from_to(jack, 2, mindfulness_in_plain_english, date(2026, 06, 3), date(2026, 06, 12))).
% It can be very useful for motivation and planning
% When you want to return to the book, you can easily find all of your past progress regarding this book if you search by atom

% Now let's assume that you found a high quality lecture recordings and want to save them (bookmark) for later 
% You can use youtube bookmarks or your browser bookmarks, but they tend to become messy and hard to search
% What you really want is to have atoms for each subject and link these lectures to this atom

% My Computer Science professor has his own website, so we can identify him with URL
tracked(def(tim_roughgarden, "https://timroughgarden.org")).
text(name(tim_roughgarden)) --> "Tim Roughgarden".

% I recommend you to use English Wikipedia as often as possible to identify your atoms
% English Wikipedia is one of the greatest achievements of humanity: it has 7.21 million articles
tracked(def(game_theory, "https://en.wikipedia.org/wiki/Game_theory")).
text(name(game_theory)) --> "Game Theory".

text(def(Thing, String)) -->
    {is_list(String)},
    text(name(Thing)), 
    " is identified by ",
    seq(String).

text(url(Link)) --> seq(Link).
text(has_lectures_on_on(Person, Topic, Link)) -->
    text(name(Person)), " has lectures on ",
    text(name(Topic)), " on ",
    text(url(Link)).

% "Tim Roughgarden has lectures on Game Theory on https://www.youtube.com/playlist?list=PLEGCF-WLh2RJBqmxvZ0_ie-mleCFhi2N4"
tracked(has_lectures_on_on(tim_roughgarden, game_theory, "https://www.youtube.com/playlist?list=PLEGCF-WLh2RJBqmxvZ0_ie-mleCFhi2N4")).

% Now you can easily search for all such saved lectures (and other stuff) by subject
% ?- search_term(game_theory).

% === Example #2: Item Tracker ===
% Assume you want to track your devices: when you bought them and how much you paid for it
% You also want the tracker to derive how many years passed since you bought this item, 
% so you can make a weighed decision about buying a new one

text(bought_on_for(Person, Device, When, Price)) --> 
    text(name(Person)), 
    " bought ", text(name(Device)), 
    " on ", chrono(When), 
    " for ", text(currency(Price)).

text(currency(egp(Value))) --> number(Value), " EGP".

text(bought_years_ago(D, I, Y)) --> 
    "As of ", chrono(D), ", ", 
    text(name(I)), " was bought ", 
    text(years(Y)), " years ago".

text(years(Years)) --> number_rounded(Years).
core:derived(bought_years_ago(D, I, Y)) :-
    nonvar(D),
    core:derived(bought_on_for(_, I, Date, _)),
    days_between(Date, D, Days), 
    Y is Days/365.

text(name(my_xiaomi_13T)) --> "My Xiaomi 13T".
% "I bought My Xiaomi 13T on October 19, 2023 for 22999 EGP"
tracked(bought_on_for(jack, my_xiaomi_13T, date(2023, 10, 19), egp(22999))).

% Now you can add an utility function to call it from the terminal
check_my_xiaomi :-
    current_date(D), 
    search(bought_years_ago(D, my_xiaomi_13T, _)).

% ?- check_my_xiaomi.
% "As of August 10, 2026, My Xiaomi 13T was bought 2.81 years ago"


% === Example #3: Exercise Tracker ===

tracked(def(la7_gym, "https://la7gym.com/el-gouna")).
text(name(la7_gym)) --> "LA7 Gym (El Gouna)".

tracked(def(strength_training, "https://en.wikipedia.org/wiki/Strength_training")).
text(name(strength_training)) --> "strength training".

text(did_workout_at_on(Person, WorkoutType, Gym, Date)) -->
    text(name(Person)), " did a ",
    text(name(WorkoutType)),  " workout at ",
    text(name(Gym)),  " on ",
    chrono(Date).
tracked(did_workout_at_on(jack, strength_training, la7_gym, date(2026, 06, 10))).

% You can also track arbitrary sentences without structure
% Technically, there is nothing wrong with them, but you have to manually add rules to derive from them

text(arbitrary_sentence) --> "Arbitrary sentence". % I'm Jack's arbitrary sentence
tracked(arbitrary_sentence).

% Assume you attend bachata dancing classes and want to track it

text(name(bachata)) --> "bachata".
tracked(def(bachata, "https://en.wikipedia.org/wiki/Bachata_(dance)")).

text(name(adams_dance_studio)) --> "Adams Dance Studio".
tracked(def(adams_dance_studio, "https://www.instagram.com/adamsdancestudio")).

text(attended_lessons_in_total_on(Person, DancingStyle, School, Date, HowLong)) --> 
    text(name(Person)), " attended ",
    text(name(DancingStyle)), " lessons of ",
    text(name(School)), " for ", 
    hours_in_total(HowLong), " on ",
    chrono(Date).

% "I attended bachata lessons of Adams Dance Studio for 1 hour in total on June 10, 2026"
tracked(attended_lessons_in_total_on(jack, bachata, adams_dance_studio, date(2026, 06, 10), 1)).

% === Example #4: Programming Tracker ===
% Let's assume you want to track when you implemented some algorithm for the first time

tracked(def(java, "https://en.wikipedia.org/wiki/Java_(programming_language)")).
text(name(java)) --> "Java".

tracked(def(bellman_ford_algorithm, "https://en.wikipedia.org/wiki/Bellman%E2%80%93Ford_algorithm")).
text(name(bellman_ford_algorithm)) --> "Bellman-Ford algorithm".

text(implemented_first_time_on(Person, Algorythm, Date, Lang)) --> 
    text(name(Person)), " implemented ",
    text(name(Algorythm)), " for the first time on ", 
    chrono(Date), ". The implementation was in ",
    text(name(Lang)).

% I implemented Bellman-Ford algorithm for the first time on July 7, 2024. The implementation was in Java
tracked(implemented_first_time_on(jack, bellman_ford_algorithm, date(2024, 07, 07), java)).

% Now let's assume that you don't implement algorithm for the first time

tracked(def(kahns_algorithm, "https://en.wikipedia.org/wiki/Topological_sorting#Kahn's_algorithm")).
text(name(kahns_algorithm)) --> "Kahn's algorithm".

text(implemented_on(Person, Algorythm, Lang, Date)) --> 
    text(name(Person)), " implemented ",
    text(name(Algorythm)), " in ",
    text(name(Lang)), " on ", 
    chrono(Date).

% I implemented Kahn's algorithm in Java on July 7, 2024
tracked(implemented_on(jack, kahns_algorithm, java, date(2025, 07, 07))).

% Let's assume we want to collect all statistics about implemented algorithms
% We can use Prolog magic to derive one fact from another
% If you implemented some algorithm for the first time, you can conclude that you also just implemented it on the same day

core:derived(implemented_on(Person, Algorythm, Lang, Date)) :- core:derived(implemented_first_time_on(Person, Algorythm, Date, Lang)).

/*
?- search(implemented_on(jack, _, _, _)).       
I implemented Kahn's algorithm in Java on July 7, 2025
I implemented Bellman-Ford algorithm in Java on July 7, 2024
*/

% You can refine your data derivation further to make it independent from the programming language

text(implemented_on(Person, Algorythm, Date)) --> 
    text(name(Person)), " implemented ",
    text(name(Algorythm)), " on ", 
    chrono(Date).

core:derived(implemented_on(Person, Algorythm, Date)) :- core:derived(implemented_on(Person, Algorythm, _, Date)).

/*
?- search(implemented_on(jack, _, _)).       
I implemented Kahn's algorithm on July 7, 2025
I implemented Bellman-Ford algorithm on July 7, 2024
*/

% This derivation hierarchy chain can be as long as you want and save you hundreds (if not thousands) lines of code
% This is where the true power of prolog comes in
% The ordinary projects (not based on logic programming) will have exponential explosion in complexity and support cost

