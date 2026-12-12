:- encoding(utf8).
:- ensure_loaded(lexicon).

% =========================================================================
% Văn phạm DCG cho tiếng Việt (phạm vi H1-H5, 56 luật)
% Ký hiệu khởi đầu: s//1
% =========================================================================

% --- Câu (S: luật 1-4) ---
s(s(NP, VP)) -->
    np(NP, _), vp(VP).
s(s(NP, VP, PP)) -->
    np(NP, _), vp(VP), pp(PP).
s(s(T, ',', NP, VP)) -->
    advp_time(T), [','], np(NP, _), vp(VP).
s(s(T, ',', NP, VP, PP)) -->
    advp_time(T), [','], np(NP, _), vp(VP), pp(PP).

% --- Cụm danh từ (NP: luật 5-15, phân tầng để khử đệ quy trái) ---
np(np(PN), pn) -->
    pn(PN).
np(NP, Class) -->
    np_base(NP, Class).
np(np(DET, NP), Class) -->
    det(DET), np_base(NP, Class).
np(np(N, NP), person_noun) -->
    n(N, title_noun), np_base(NP, person_noun).

np_base(np(N), Class) -->
    n(N, Class), { Class \= title_noun }.
np_base(np(N, ADJP), Class) -->
    n(N, Class), { Class \= title_noun }, adjp(ADJP).
np_base(np(N, DEM), Class) -->
    n(N, Class), { Class \= title_noun }, dem(DEM).
np_base(np(N, ADJP, DEM), Class) -->
    n(N, Class), { Class \= title_noun }, adjp(ADJP), dem(DEM).
np_base(NP, Class) -->
    np_unit(NP, Class).
np_base(np(UnitNP, ADJP), Class) -->
    np_unit(UnitNP, Class), adjp(ADJP).
np_base(np(UnitNP, DEM), Class) -->
    np_unit(UnitNP, Class), dem(DEM).
np_base(np(UnitNP, ADJP, DEM), Class) -->
    np_unit(UnitNP, Class), adjp(ADJP), dem(DEM).

np_unit(np(un(U), n(N)), Class) -->
    un(un(U)), n(n(N), Class), { unit_for(U, N) }.

% --- Định từ và Cụm tính từ (DET, ADJP: luật 16-18, 52) ---
det(det(W)) -->
    [W], { entry(W, determiner) }.
det(det(CD)) -->
    cd(CD).

adjp(adjp(ADJ)) -->
    adj(ADJ).
adjp(adjp(ADV, ADJ)) -->
    adv(ADV, degree_adverb), adj(ADJ).

% --- Cụm động từ (VP: luật 19-42) ---
vp(vp(V)) -->
    v(V, intransitive).
vp(vp(V, NP)) -->
    v(V, transitive), np(NP, _).
vp(vp(V, VPc)) -->
    v(V, vp_complement_verb), vp_bare(VPc).
vp(vp(V, PP)) -->
    v(V, intransitive), pp(PP).
vp(vp(V, NP, PP)) -->
    v(V, transitive), np(NP, _), pp(PP).
vp(vp(V, VPc, PP)) -->
    v(V, vp_complement_verb), vp_bare(VPc), pp(PP).

vp(vp(ADVP, V)) -->
    advp(ADVP, aspect_adverb), v(V, intransitive).
vp(vp(ADVP, V, NP)) -->
    advp(ADVP, Type), v(V, transitive),
    { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) },
    np(NP, _).
vp(vp(ADVP, V, VPc)) -->
    advp(ADVP, _), v(V, vp_complement_verb), vp_bare(VPc).
vp(vp(ADVP, V, PP)) -->
    advp(ADVP, aspect_adverb), v(V, intransitive), pp(PP).
vp(vp(ADVP, V, NP, PP)) -->
    advp(ADVP, Type), v(V, transitive),
    { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) },
    np(NP, _), pp(PP).
vp(vp(ADVP, V, VPc, PP)) -->
    advp(ADVP, _), v(V, vp_complement_verb), vp_bare(VPc), pp(PP).

vp(vp(NEG, V)) -->
    neg(NEG), v(V, intransitive).
vp(vp(NEG, V, NP)) -->
    neg(NEG), v(V, transitive), np(NP, _).
vp(vp(NEG, V, VPc)) -->
    neg(NEG), v(V, vp_complement_verb), vp_bare(VPc).
vp(vp(NEG, V, PP)) -->
    neg(NEG), v(V, intransitive), pp(PP).
vp(vp(NEG, V, NP, PP)) -->
    neg(NEG), v(V, transitive), np(NP, _), pp(PP).
vp(vp(NEG, V, VPc, PP)) -->
    neg(NEG), v(V, vp_complement_verb), vp_bare(VPc), pp(PP).

vp(vp(ADVP, NEG, V)) -->
    advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive).
vp(vp(ADVP, NEG, V, NP)) -->
    advp(ADVP, Type), neg(NEG), v(V, transitive),
    { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) },
    np(NP, _).
vp(vp(ADVP, NEG, V, VPc)) -->
    advp(ADVP, _), neg(NEG), v(V, vp_complement_verb), vp_bare(VPc).
vp(vp(ADVP, NEG, V, PP)) -->
    advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive), pp(PP).
vp(vp(ADVP, NEG, V, NP, PP)) -->
    advp(ADVP, Type), neg(NEG), v(V, transitive),
    { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) },
    np(NP, _), pp(PP).
vp(vp(ADVP, NEG, V, VPc, PP)) -->
    advp(ADVP, _), neg(NEG), v(V, vp_complement_verb), vp_bare(VPc), pp(PP).

% Bổ ngữ cụm động từ trần cho động từ thuộc lớp vp_complement_verb ('thích')
vp_bare(vp(V)) -->
    v(V, intransitive).
vp_bare(vp(V, NP)) -->
    v(V, transitive), np(NP, _).

% --- Cụm phó từ và Cụm giới từ chỉ nơi chốn (ADVP, PP: luật 43-44) ---
advp(advp(ADV), Type) -->
    adv(ADV, Type).

pp(pp(P, NP)) -->
    p(P), np(NP, place_noun).

% --- Luật từ vựng (luật 45-56, không bao gồm det/determiner đã đặt cùng det//1) ---
pn(pn(W)) -->
    [W], { entry(W, proper_name) ; entry(W, pronoun) }.

n(n(W), Class) -->
    [W],
    { member(Class, [person_noun, object_noun, place_noun, title_noun]),
      entry(W, Class) }.

un(un(W)) -->
    [W], { entry(W, unit_noun) }.

v(v(W), Subcat) -->
    [W],
    { member(Subcat, [intransitive, transitive, vp_complement_verb]),
      entry(W, Subcat) }.

adv(adv(W), Type) -->
    [W],
    { member(Type, [aspect_adverb, degree_adverb]),
      entry(W, Type) }.

neg(neg(W)) -->
    [W], { entry(W, negation) }.

adj(adj(W)) -->
    [W], { entry(W, adjective) }.

cd(cd(W)) -->
    [W], { entry(W, cardinal) }.

dem(dem(W)) -->
    [W], { entry(W, demonstrative) }.

p(p(W)) -->
    [W], { entry(W, preposition) }.

advp_time(advp_time(W)) -->
    [W], { entry(W, time_adverb) }.
