:- encoding(utf8).

% ============================================================================
% Bộ kiểm thử của nhóm (test_case/3)
% Gồm: 3 câu mơ hồ (tc01–tc03) và 5 cặp chuỗi bị bác bỏ – câu đối chứng (tc04–tc13)
% ============================================================================

% --- Nhóm 1: 3 câu mơ hồ (kỳ vọng 2 cây: PP gắn vào VP hoặc gắn vào S) ---

% tc01: Giảng viên đang làm việc tại thư viện.
test_case(tc01,
    ['giảng viên', 'đang', 'làm việc', 'tại', 'thư viện'],
    [s(np(n('giảng viên')), vp(advp(adv('đang')), v('làm việc'), pp(p('tại'), np(n('thư viện'))))),
     s(np(n('giảng viên')), vp(advp(adv('đang')), v('làm việc')), pp(p('tại'), np(n('thư viện'))))]).

% tc02: Tối qua, những sinh viên này xem tờ báo mới ở nhà.
test_case(tc02,
    ['tối qua', ',', 'những', 'sinh viên', 'này', 'xem', 'tờ', 'báo', 'mới', 'ở', 'nhà'],
    [s(advp_time('tối qua'), ',', np(det('những'), np(n('sinh viên'), dem('này'))), vp(v('xem'), np(np(un('tờ'), n('báo')), adjp(adj('mới'))), pp(p('ở'), np(n('nhà'))))),
     s(advp_time('tối qua'), ',', np(det('những'), np(n('sinh viên'), dem('này'))), vp(v('xem'), np(np(un('tờ'), n('báo')), adjp(adj('mới')))), pp(p('ở'), np(n('nhà'))))]).

% tc03: Lan rất thích đọc sách trong thư viện.
test_case(tc03,
    ['lan', 'rất', 'thích', 'đọc', 'sách', 'trong', 'thư viện'],
    [s(np(pn('lan')), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('sách'))), pp(p('trong'), np(n('thư viện'))))),
     s(np(pn('lan')), vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('sách')))), pp(p('trong'), np(n('thư viện'))))]).

% --- Nhóm 2: 5 cặp tối thiểu (chuỗi sai [] và câu đối chứng ngay sau nó) ---

% Cặp 1 (tc04/tc05): Khung động từ (nội động từ 'mỉm cười' không nhận tân ngữ NP)
test_case(tc04,
    ['an', 'đang', 'mỉm cười', 'báo'],
    []).
test_case(tc05,
    ['an', 'đang', 'xem', 'báo'],
    [s(np(pn('an')), vp(advp(adv('đang')), v('xem'), np(n('báo'))))]).

% Cặp 2 (tc06/tc07): Ràng buộc danh từ chỉ đơn vị – danh từ (unit_for/2)
test_case(tc06,
    ['nam', 'mượn', 'tờ', 'sách'],
    []).
test_case(tc07,
    ['nam', 'mượn', 'cuốn', 'sách'],
    [s(np(pn('nam')), vp(v('mượn'), np(un('cuốn'), n('sách'))))]).

% Cặp 3 (tc08/tc09): Tương thích phó từ mức độ 'rất' (chỉ đi với 'thích')
test_case(tc08,
    ['lan', 'rất', 'đọc', 'sách'],
    []).
test_case(tc09,
    ['lan', 'rất', 'thích', 'sách'],
    [s(np(pn('lan')), vp(advp(adv('rất')), v('thích'), np(n('sách'))))]).

% Cặp 4 (tc10/tc11): Danh từ xưng hô 'anh' chỉ đi trước danh từ chỉ người (person)
test_case(tc10,
    ['anh', 'sách', 'đang', 'học'],
    []).
test_case(tc11,
    ['anh', 'sinh viên', 'đang', 'học'],
    [s(np(n('anh'), np(n('sinh viên'))), vp(advp(adv('đang')), v('học')))]).

% Cặp 5 (tc12/tc13): Cụm giới từ chỉ nơi chốn yêu cầu danh từ chỉ nơi chốn (place)
test_case(tc12,
    ['hoa', 'đang', 'học', 'ở', 'sách'],
    []).
test_case(tc13,
    ['hoa', 'đang', 'học', 'ở', 'lớp'],
    [s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('lớp'))))),
     s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('lớp'))))]).
