:- encoding(utf8).
:- ensure_loaded(review_tests).

seed_gold(Id,T) :- seed(Id,_,_,T).
seed_gold(Id,T) :- seed_alternative(Id,T).

% Apply exactly one change to a subtree, retaining every other subtree.
at_one(P, T, N) :- call(P,T,N).
at_one(P, T, N) :-
    compound(T), T=..[F|Args], append(Before,[Child|After],Args),
    at_one(P,Child,NewChild),append(Before,[NewChild|After],NewArgs),N=..[F|NewArgs].

% Preserve all lexical classes of the old token. This deliberately excludes
% substitutions that could change a polysemous verb's syntactic frame.
subst_leaf(Old,New) :-
    atom(Old), entry(Old,C),entry(New,C),Old\==New,
    forall(entry(Old,OC),entry(New,OC)).
valid_units(T) :- forall(sub_term(np(un(U),n(N)),T),unit_for(U,N)).
main_vp(T,Before,VP,After) :- T=..[s|Args],append(Before,[VP|After],Args),compound(VP),functor(VP,vp,_).
mutate(subst,T,N) :- at_one(subst_leaf,T,N),valid_units(N).
mutate(neg,T,N) :-
    main_vp(T,B,VP,A),VP=..[vp,v(V)|Rest],member(W,['không','chưa']),
    NewVP=..[vp,neg(W),v(V)|Rest],append(B,[NewVP|A],Args),N=..[s|Args].
mutate(time,T,N) :-
    T=..[s,NP,VP|Tail],compound(NP),functor(NP,np,_),
    entry(W,time_adverb),N=..[s,advp_time(W),',',NP,VP|Tail].
mutate(loc,T,N) :-
    \+ (sub_term(X,T),compound(X),functor(X,pp,_)),
    entry(P,preposition),entry(Place,place_noun),PP=pp(p(P),np(n(Place))),
    main_vp(T,B,VP,[]),
    (VP=..[vp|VArgs],append(VArgs,[PP],NVArgs),NewVP=..[vp|NVArgs],append(B,[NewVP],Args),N=..[s|Args]
    ;append(B,[VP,PP],Args),N=..[s|Args]).
mutate(dem,T,N) :- member(W,['này','đó']),at_one(object_change(add_dem(W)),T,N).
mutate(adjp,T,N) :- entry(W,adjective),at_one(object_change(add_adj(W)),T,N).

object_change(P,T,N) :-
    compound(T),T=..[vp|Args],append(B,[NP|A],Args),compound(NP),functor(NP,np,_),
    call(P,NP,NewNP),append(B,[NewNP|A],NewArgs),N=..[vp|NewArgs].
add_dem(W,np(DET,NP),np(DET,NewNP)) :- DET=..[det|_],!,add_dem(W,NP,NewNP).
add_dem(W,np(un(U),n(N)),np(np(un(U),n(N)),dem(W))) :- !.
add_dem(W,T,N) :-
    T=..[np,Head|Mods],(Head=n(_);Head=np(un(_),n(_))),
    \+ member(dem(_),Mods),append([Head|Mods],[dem(W)],Args),N=..[np|Args].
add_adj(W,np(DET,NP),np(DET,NewNP)) :- DET=..[det|_],!,add_adj(W,NP,NewNP).
add_adj(W,np(un(U),n(N)),np(np(un(U),n(N)),adjp(adj(W)))) :- !.
add_adj(W,T,N) :-
    T=..[np,Head|Mods],(Head=n(_);Head=np(un(_),n(_))),
    \+ (member(M,Mods),compound(M),functor(M,adjp,_)),
    (Mods=[] -> Tail=[adjp(adj(W))] ; Mods=[dem(D)] -> Tail=[adjp(adj(W)),dem(D)]),
    N=..[np,Head|Tail].

candidate(P,X,Tokens) :- seed_gold(P,T),mutate(X,T,N),leaves(N,Tokens).
independent_gold(P,X,Tokens,Gold) :-
    findall(N,(seed_gold(P,T),mutate(X,T,N),leaves(N,Tokens)),Raw),sort(Raw,Gold).

main_transformations :-
    findall(_{id:I,pass:Pass},
      (derived(I,P,X,T,G),independent_gold(P,X,T,Independent),sort(G,GS),
        (Independent==GS -> Pass=true ; Pass=false)), DerivationChecks),
    findall(k(P,X,T),(member(X,[subst,neg,time,loc,dem,adjp]),candidate(P,X,T)),RawCases),sort(RawCases,Cases),
    findall(R,(member(k(P,X,T),Cases),independent_gold(P,X,T,G),atomic_list_concat([P,X],':',I),
               compare_trees(systematic,I,T,G,R)),Results),
    include(passed,Results,Passed),length(Results,N),length(Passed,PN),
    format('systematic one-step transformations: ~w/~w~n',[PN,N]),
    forall(member(X,[subst,neg,time,loc,dem,adjp]),
        (include(transform_is(X),Cases,XC),length(XC,XN),format('~w: ~w~n',[X,XN]))),
    include(passed,DerivationChecks,DC),length(DC,DN),format('existing derived independently verified: ~w/18~n',[DN]),
    setup_call_cleanup(open('audit/systematic_results.json',write,Stream,[encoding(utf8)]),
      json_write_dict(Stream,_{derived_checks:DerivationChecks,systematic:Results},[width(0)]),close(Stream)),
    forall((member(R,Results),R.pass==false),format('FAIL ~w ~w~n',[R.id,R.tokens])),halt.
transform_is(X,k(_,X,_)).
