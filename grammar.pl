:- encoding(utf8).
:- ensure_loaded(lexicon).

% ============================================================================
% Bộ phân tích cú pháp DCG cho tiếng Việt (H1–H5)
% Ký hiệu khởi đầu: s//1
% Tham số phụ mang thông tin cú pháp:
%   - Khung động từ (intransitive / transitive / vp_complement_verb)
%   - Tương thích phó từ mức độ (degree_only vs any_adv)
%   - Nhóm danh từ ngữ nghĩa/cú pháp (pn / person / object / place)
%   - Ràng buộc danh từ chỉ đơn vị - danh từ (unit_for/2)
%   - Cờ cụm giới từ trong VP (no_pp / with_pp) để tránh lặp PP
% ============================================================================

% --- Câu (S) ---

s(s(NP, VP)) -->
    np(NP, _),
    vp(VP, _).

s(s(NP, VP, PP)) -->
    np(NP, _),
    vp(VP, no_pp),
    pp(PP).

s(s(AdvT, ',', NP, VP)) -->
    advp_time(AdvT),
    [','],
    np(NP, _),
    vp(VP, _).

s(s(AdvT, ',', NP, VP, PP)) -->
    advp_time(AdvT),
    [','],
    np(NP, _),
    vp(VP, no_pp),
    pp(PP).

% --- Cụm động từ (VP) ---

vp(VP, PPFlag) -->
    vp_pre(Pre, AdvKind),
    vp_core(Core, AdvKind),
    vp_post(Post, PPFlag),
    { append(Pre, Core, Tmp),
      append(Tmp, Post, Children),
      VP =.. [vp | Children]
    }.

% Phần trước động từ: rỗng, phó từ, phủ định, hoặc phó từ + phủ định hợp lệ
vp_pre([], any_adv) --> [].
vp_pre([AdvP], AdvKind) -->
    advp(AdvP, AdvKind).
vp_pre([Neg], any_adv) -->
    neg(Neg).
vp_pre([advp(adv(A)), neg(N)], AdvKind) -->
    advp(advp(adv(A)), AdvKind),
    neg(neg(N)),
    { adv_neg_compat(A, N) }.

adv_neg_compat('đã', 'không').
adv_neg_compat('rất', 'không').

% Phần lõi động từ + bổ ngữ theo khung động từ
vp_core([V], AdvKind) -->
    v(V, intransitive, AdvKind).
vp_core([V, NP], AdvKind) -->
    v(V, transitive, AdvKind),
    np(NP, _).
vp_core([V, VPComp], AdvKind) -->
    v(V, vp_complement_verb, AdvKind),
    vp_comp(VPComp).

% Bổ ngữ cụm động từ của 'thích' (không có phó từ, phủ định hay PP)
vp_comp(vp(V)) -->
    v(V, intransitive, any_adv).
vp_comp(vp(V, NP)) -->
    v(V, transitive, any_adv),
    np(NP, _).

% Cụm giới từ chỉ nơi chốn gắn cuối VP
vp_post([], no_pp) --> [].
vp_post([PP], with_pp) -->
    pp(PP).

% --- Cụm phó từ trước động từ (ADVP) ---

advp(advp(adv(W)), any_adv) -->
    [W],
    { entry(W, aspect_adverb) }.

advp(advp(adv(W)), degree_only) -->
    [W],
    { entry(W, degree_adverb) }.

% --- Cụm giới từ chỉ nơi chốn (PP) ---

pp(pp(P, NP)) -->
    p(P),
    np(NP, place).

% --- Cụm danh từ (NP) ---

np(np(PN), pn) -->
    pn(PN).

np(np(Det, Inner), Class) -->
    det_elem(Det),
    np_inner(Inner, Class).

np(Inner, Class) -->
    np_inner(Inner, Class).

np_inner(np(Title, PersonNP), person) -->
    title_n(Title),
    np_common(PersonNP, person).

np_inner(NP, Class) -->
    np_common(NP, Class).

np_inner(NP, Class) -->
    np_unit(NP, Class).

np_common(NP, Class) -->
    common_n(N, Class),
    np_post(Post),
    { NP =.. [np, N | Post] }.

np_unit(NP, Class) -->
    un(un(U)),
    common_n(n(N), Class),
    { unit_for(U, N) },
    np_post(Post),
    { ( Post = []
      -> NP = np(un(U), n(N))
      ;  NP =.. [np, np(un(U), n(N)) | Post]
      )
    }.

% Phần bổ nghĩa sau danh từ: không có, chỉ AdjP, chỉ Dem, hoặc AdjP rồi Dem
np_post([]) --> [].
np_post([AdjP]) -->
    adjp(AdjP).
np_post([Dem]) -->
    dem(Dem).
np_post([AdjP, Dem]) -->
    adjp(AdjP),
    dem(Dem).

% --- Cụm tính từ (AdjP) ---

adjp(adjp(Adj)) -->
    adj(Adj).

adjp(adjp(adv(Adv), Adj)) -->
    [Adv],
    { entry(Adv, degree_adverb) },
    adj(Adj).

% --- Các luật từ vựng ---

advp_time(advp_time(W)) -->
    [W],
    { entry(W, time_adverb) }.

neg(neg(W)) -->
    [W],
    { entry(W, negation) }.

v(v(W), intransitive, any_adv) -->
    [W],
    { entry(W, intransitive) }.

v(v(W), transitive, AdvKind) -->
    [W],
    { entry(W, transitive),
      verb_adv_compat(W, AdvKind)
    }.

v(v(W), vp_complement_verb, AdvKind) -->
    [W],
    { entry(W, vp_complement_verb),
      verb_adv_compat(W, AdvKind)
    }.

verb_adv_compat(_, any_adv).
verb_adv_compat('thích', degree_only).

pn(pn(W)) -->
    [W],
    { entry(W, proper_name) ; entry(W, pronoun) }.

title_n(n(W)) -->
    [W],
    { entry(W, title_noun) }.

common_n(n(W), person) -->
    [W],
    { entry(W, person_noun) }.
common_n(n(W), object) -->
    [W],
    { entry(W, object_noun) }.
common_n(n(W), place) -->
    [W],
    { entry(W, place_noun) }.

un(un(W)) -->
    [W],
    { entry(W, unit_noun) }.

det_elem(det(W)) -->
    [W],
    { entry(W, determiner) }.
det_elem(det(cd(W))) -->
    [W],
    { entry(W, cardinal) }.

adj(adj(W)) -->
    [W],
    { entry(W, adjective) }.

dem(dem(W)) -->
    [W],
    { entry(W, demonstrative) }.

p(p(W)) -->
    [W],
    { entry(W, preposition) }.
