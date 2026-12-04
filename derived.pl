:- encoding(utf8).

% ============================================================================
% Tập dữ liệu câu phái sinh (derived/5)
% 6 phép biến đổi (subst, neg, time, loc, dem, adjp) x 3 câu gốc khác nhau = 18 câu
% ============================================================================

% --- 1. subst (3 câu gốc: s01, s07, s10) ---

% s01_subst: Hoa đang mỉm cười. (thay 'lan' -> 'hoa')
derived('s01_subst', 's01', subst,
    ['hoa', 'đang', 'mỉm cười'],
    [s(np(pn('hoa')), vp(advp(adv('đang')), v('mỉm cười')))]).

% s07_subst: Nam đang đọc một cuốn tạp chí rất hay. (thay 'sách' -> 'tạp chí')
derived('s07_subst', 's07', subst,
    ['nam', 'đang', 'đọc', 'một', 'cuốn', 'tạp chí', 'rất', 'hay'],
    [s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('tạp chí')), adjp(adv('rất'), adj('hay'))))))]).

% s10_subst: Hôm qua, Minh mượn sách trong thư viện. (thay 'ở' -> 'trong'; 2 cây chuẩn)
derived('s10_subst', 's10', subst,
    ['hôm qua', ',', 'minh', 'mượn', 'sách', 'trong', 'thư viện'],
    [s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách')), pp(p('trong'), np(n('thư viện'))))),
     s(advp_time('hôm qua'), ',', np(pn('minh')), vp(v('mượn'), np(n('sách'))), pp(p('trong'), np(n('thư viện'))))]).

% --- 2. neg (3 câu gốc: s04, s17, s19) ---

% s04_neg: Minh không mượn hai cuốn sách mới.
derived('s04_neg', 's04', neg,
    ['minh', 'không', 'mượn', 'hai', 'cuốn', 'sách', 'mới'],
    [s(np(pn('minh')), vp(neg('không'), v('mượn'), np(det(cd('hai')), np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))]).

% s17_neg: Sinh viên này chưa mượn một cuốn sách.
derived('s17_neg', 's17', neg,
    ['sinh viên', 'này', 'chưa', 'mượn', 'một', 'cuốn', 'sách'],
    [s(np(n('sinh viên'), dem('này')), vp(neg('chưa'), v('mượn'), np(det(cd('một')), np(un('cuốn'), n('sách')))))]).

% s19_neg: Tuần trước, Minh chưa trả tạp chí.
derived('s19_neg', 's19', neg,
    ['tuần trước', ',', 'minh', 'chưa', 'trả', 'tạp chí'],
    [s(advp_time('tuần trước'), ',', np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('tạp chí'))))]).

% --- 3. time (3 câu gốc: s05, s11, s13) ---

% s05_time: Hôm qua, Hoa đã trả sách.
derived('s05_time', 's05', time,
    ['hôm qua', ',', 'hoa', 'đã', 'trả', 'sách'],
    [s(advp_time('hôm qua'), ',', np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'))))]).

% s11_time: Tối qua, Hoa đang học ở nhà. (2 cây chuẩn)
derived('s11_time', 's11', time,
    ['tối qua', ',', 'hoa', 'đang', 'học', 'ở', 'nhà'],
    [s(advp_time('tối qua'), ',', np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà'))))),
     s(advp_time('tối qua'), ',', np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))]).

% s13_time: Hôm nay, Lan không đọc sách.
derived('s13_time', 's13', time,
    ['hôm nay', ',', 'lan', 'không', 'đọc', 'sách'],
    [s(advp_time('hôm nay'), ',', np(pn('lan')), vp(neg('không'), v('đọc'), np(n('sách'))))]).

% --- 4. loc (3 câu gốc: s02, s14, s18; mỗi câu 2 cây chuẩn) ---

% s02_loc: Các sinh viên đang làm bài trong lớp.
derived('s02_loc', 's02', loc,
    ['các', 'sinh viên', 'đang', 'làm', 'bài', 'trong', 'lớp'],
    [s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài')), pp(p('trong'), np(n('lớp'))))),
     s(np(det('các'), np(n('sinh viên'))), vp(advp(adv('đang')), v('làm'), np(n('bài'))), pp(p('trong'), np(n('lớp'))))]).

% s14_loc: Minh chưa trả sách tại thư viện.
derived('s14_loc', 's14', loc,
    ['minh', 'chưa', 'trả', 'sách', 'tại', 'thư viện'],
    [s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách')), pp(p('tại'), np(n('thư viện'))))),
     s(np(pn('minh')), vp(neg('chưa'), v('trả'), np(n('sách'))), pp(p('tại'), np(n('thư viện'))))]).

% s18_loc: An tìm ba quyển sách cũ ở thư viện.
derived('s18_loc', 's18', loc,
    ['an', 'tìm', 'ba', 'quyển', 'sách', 'cũ', 'ở', 'thư viện'],
    [s(np(pn('an')), vp(v('tìm'), np(det(cd('ba')), np(np(un('quyển'), n('sách')), adjp(adj('cũ')))), pp(p('ở'), np(n('thư viện'))))),
     s(np(pn('an')), vp(v('tìm'), np(det(cd('ba')), np(np(un('quyển'), n('sách')), adjp(adj('cũ'))))), pp(p('ở'), np(n('thư viện'))))]).

% --- 5. dem (3 câu gốc: s05, s17, s20) ---

% s05_dem: Hoa đã trả sách đó.
derived('s05_dem', 's05', dem,
    ['hoa', 'đã', 'trả', 'sách', 'đó'],
    [s(np(pn('hoa')), vp(advp(adv('đã')), v('trả'), np(n('sách'), dem('đó'))))]).

% s17_dem: Sinh viên này mượn một cuốn sách đó.
derived('s17_dem', 's17', dem,
    ['sinh viên', 'này', 'mượn', 'một', 'cuốn', 'sách', 'đó'],
    [s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), dem('đó')))))]).

% s20_dem: Nam không mượn tờ báo này.
derived('s20_dem', 's20', dem,
    ['nam', 'không', 'mượn', 'tờ', 'báo', 'này'],
    [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), dem('này'))))]).

% --- 6. adjp (3 câu gốc: s15, s17, s20) ---

% s15_adjp: Sinh viên này không nộp bài rất khó.
derived('s15_adjp', 's15', adjp,
    ['sinh viên', 'này', 'không', 'nộp', 'bài', 'rất', 'khó'],
    [s(np(n('sinh viên'), dem('này')), vp(neg('không'), v('nộp'), np(n('bài'), adjp(adv('rất'), adj('khó')))))]).

% s17_adjp: Sinh viên này mượn một cuốn sách hay.
derived('s17_adjp', 's17', adjp,
    ['sinh viên', 'này', 'mượn', 'một', 'cuốn', 'sách', 'hay'],
    [s(np(n('sinh viên'), dem('này')), vp(v('mượn'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), adjp(adj('hay'))))))]).

% s20_adjp: Nam không mượn tờ báo cũ.
derived('s20_adjp', 's20', adjp,
    ['nam', 'không', 'mượn', 'tờ', 'báo', 'cũ'],
    [s(np(pn('nam')), vp(neg('không'), v('mượn'), np(np(un('tờ'), n('báo')), adjp(adj('cũ')))))]).
