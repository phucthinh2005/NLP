:- encoding(utf8).
:- use_module(library(http/json)).
:- use_module(library(time)).
:- ensure_loaded('../grammar').
:- ensure_loaded('../corpus_seed').
:- ensure_loaded('../derived').
:- ensure_loaded('../tests').

baseline(seed, Id, Tokens, Gold) :-
    seed(Id, _, Tokens, Main), findall(A, seed_alternative(Id, A), Alts), Gold = [Main|Alts].
baseline(derived, Id, Tokens, Gold) :- derived(Id, _, _, Tokens, Gold).
baseline(existing_tests, Id, Tokens, Gold) :- test_case(Id, Tokens, Gold).

leaves(Tree, [Tree]) :- atomic(Tree), !.
leaves(Tree, Leaves) :- Tree =.. [_|Args], maplist(leaves, Args, Lists), append(Lists, Leaves).
term_string_q(T, S) :- with_output_to(string(S), write_term(T, [quoted(true),numbervars(true)])).

compare_trees(Suite, Id, Tokens, Gold, Result) :-
    call_with_time_limit(3, findall(T, phrase(s(T), Tokens), Actual)),
    include(in_list(Actual), Gold, Matched),
    length(Gold, Expected), length(Actual, Returned), length(Matched, Match),
    Missing is Expected-Match, Extra is Returned-Match,
    sort(Actual, Unique), length(Unique, Distinct), Duplicates is Returned-Distinct,
    (Missing =:= 0, Extra =:= 0 -> Pass = true ; Pass = false),
    (forall(member(G, Gold), (ground(G), leaves(G, Tokens))) -> ValidYield = true ; ValidYield = false),
    maplist(term_string_q, Actual, AStrings), maplist(term_string_q, Gold, GStrings),
    Result = _{suite:Suite,id:Id,tokens:Tokens,expected:Expected,returned:Returned,matched:Match,
               missing:Missing,extra:Extra,duplicates:Duplicates,pass:Pass,valid_yield:ValidYield,
               gold:GStrings,actual:AStrings}.
in_list(List, T) :- memberchk(T, List).

% Independent hand-written expectations, based on the supplied conventions.
hard(valid01, [lan,'đang','thích','sách'], 1).
hard(valid02, [lan,'đã','thích','sách','ở','nhà'], 2).
hard(valid03, [lan,'rất','thích','học'], 1).
hard(valid04, [lan,'thích','học','bài'], 1).
hard(valid05, [lan,'thích','học'], 1).
hard(valid06, ['hôm qua',',','anh ấy','đã','không','thích','đọc','một','cuốn','sách','rất','hay','đó','tại','thư viện','này'], 2).
hard(valid07, ['những','giảng viên','mới','đó','chưa','làm','bài','khó','trong','lớp','này'], 2).
hard(valid08, [lan,'mượn','tờ','báo','rất','hay','này'], 1).
hard(valid09, [lan,'mượn','ba','quyển','sách','cũ','đó'], 1).
hard(valid10, ['anh','thủ thư','này','không','thích','nghỉ','ở','nhà'], 2).
hard(valid11, [lan,'học'], 1).
hard(valid12, [lan,'học','bài'], 1).
hard(valid13, [lan,'học','ở','nhà'], 2).
hard(valid14, [lan,'học','bài','ở','nhà'], 2).
hard(valid15, [lan,'rất','không','thích','đọc','sách'], 1).
hard(valid16, [lan,'rất','không','thích','sách','ở','nhà'], 2).
hard(valid17, ['mỗi','sinh viên','đó','đang','nghỉ'], 1).
hard(valid18, [lan,'mượn','cuốn','tạp chí','mới'], 1).
hard(invalid43, ['một','cuốn','sách','mới','đó','ở','nhà'], 0).
hard(invalid01, [], 0).
hard(invalid02, [lan], 0).
hard(invalid03, ['đọc','sách'], 0).
hard(invalid04, [lan,'đọc'], 0).
hard(invalid05, [lan,'thích'], 0).
hard(invalid06, [lan,'nghỉ','sách'], 0).
hard(invalid07, [lan,'mỉm cười','bài'], 0).
hard(invalid08, [lan,'đọc','nghỉ'], 0).
hard(invalid09, [lan,'thích','đang','đọc','sách'], 0).
hard(invalid10, [lan,'thích','không','đọc','sách'], 0).
hard(invalid11, [lan,'thích','thích','đọc','sách'], 0).
hard(invalid12, [lan,'đọc','sách','này','mới'], 0).
hard(invalid13, [lan,'đọc','sách','này','đó'], 0).
hard(invalid14, [lan,'đọc','sách','mới','cũ'], 0).
hard(invalid15, [lan,'mượn','hai','tờ','sách'], 0).
hard(invalid16, [lan,'mượn','quyển','tạp chí'], 0).
hard(invalid17, [lan,'mượn','cái','máy tính'], 0).
hard(invalid18, [lan,'mượn','con','sách'], 0).
hard(invalid19, [lan,'mượn','cuốn','báo'], 0).
hard(invalid20, [lan,'đang','học','ở','anh ấy'], 0).
hard(invalid21, [lan,'đang','học','ở','sinh viên'], 0).
hard(invalid22, [lan,'đang','học','ở'], 0).
hard(invalid23, ['hôm nay',lan,'nghỉ'], 0).
hard(invalid24, ['hôm nay',',',',',lan,'nghỉ'], 0).
hard(invalid25, [lan,',','nghỉ'], 0).
hard(invalid26, [lan,'nghỉ','hôm nay'], 0).
hard(invalid27, ['hôm nay',',','sáng nay',',',lan,'nghỉ'], 0).
hard(invalid28, [lan,'rất','học'], 0).
hard(invalid29, [lan,'đọc','sách','đang','hay'], 0).
hard(invalid30, [lan,'không','không','đọc','sách'], 0).
hard(invalid31, [lan,'không','đang','đọc','sách'], 0).
hard(invalid32, [lan,'đang','đã','đọc','sách'], 0).
hard(invalid33, [lan,'đọc','sách','.'], 0).
hard(invalid34, ['Lan','đọc','sách'], 0).
hard(invalid35, [lan,'đọc','sách_xyz'], 0).
hard(invalid36, [lan,'mỉm','cười'], 0).
hard(invalid37, ['anh','sách','đang','nghỉ'], 0).
hard(invalid38, ['anh','lan','đang','nghỉ'], 0).
hard(invalid39, [lan,'mượn','hai','ba','cuốn','sách'], 0).
hard(invalid40, [lan,'đọc','sách','ở','nhà','trong','lớp'], 0).
hard(invalid41, ['hôm nay',',',lan,'nghỉ','ở','nhà','tại','thư viện'], 0).
hard(invalid42, [lan,'thích','đọc','sách','ở','nhà','tại','lớp'], 0).

% These need a scope decision; they are observed rather than graded as errors.
scope_case(det_title, ['các','anh','sinh viên','đang','học']).
scope_case(cardinal_title, ['hai','anh','sinh viên','này','đang','học']).
scope_case(det_title_adj, ['những','anh','sinh viên','mới','đó','đang','học']).
scope_case(aspect_neg, [lan,'đã','chưa','đọc','sách']).
scope_case(bare_title, ['anh','đang','học']).
scope_case(det_cardinal, [lan,'mượn','những','hai','cuốn','sách']).

check_hard(Id, Tokens, Expected, Result) :-
    call_with_time_limit(3, findall(T, phrase(s(T), Tokens), Actual)),
    length(Actual, Returned), sort(Actual, Unique), length(Unique, Distinct),
    Duplicates is Returned-Distinct,
    (Returned =:= Expected, Duplicates =:= 0 -> Pass=true ; Pass=false),
    maplist(term_string_q, Actual, Strings),
    Result=_{suite:hard,id:Id,tokens:Tokens,expected:Expected,returned:Returned,
             duplicates:Duplicates,pass:Pass,actual:Strings}.

main :-
    findall(R, (baseline(S,I,T,G),compare_trees(S,I,T,G,R)), Baseline),
    findall(R, (hard(I,T,N),check_hard(I,T,N,R)), Hard),
    findall(_{id:I,tokens:T,returned:N,actual:Strings},
            (scope_case(I,T),findall(Tree,phrase(s(Tree),T),Trees),length(Trees,N),maplist(term_string_q,Trees,Strings)), Scope),
    findall(_{transform:X,count:N,distinct_parents:PN},
            (member(X,[subst,neg,time,loc,dem,adjp]),findall(P,derived(_,P,X,_,_),Ps),length(Ps,N),sort(Ps,UP),length(UP,PN)), Counts),
    setup_call_cleanup(open('audit/results.json',write,Stream,[encoding(utf8)]),
      json_write_dict(Stream, _{baseline:Baseline,hard:Hard,scope:Scope,derived_counts:Counts},[width(0)]),close(Stream)),
    forall(member(S,[seed,derived,existing_tests]),
       (include(suite_is(S),Baseline,Rs),length(Rs,N),include(passed,Rs,Passed),length(Passed,P),format('~w: ~w/~w~n',[S,P,N]))),
    length(Hard,HN),include(passed,Hard,HP),length(HP,HPC),format('hard: ~w/~w~n',[HPC,HN]),
    forall((member(R,Hard),R.pass == false),(format('FAIL ~w: expected=~w returned=~w ~w~n',[R.id,R.expected,R.returned,R.tokens]))),
    halt.
suite_is(S,R) :- R.suite == S.
passed(R) :- R.pass == true.
:- initialization(main, main).
