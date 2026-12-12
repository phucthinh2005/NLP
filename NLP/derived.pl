:- encoding(utf8).

% =========================================================================
% Dữ liệu câu phái sinh: derived(Id, ParentId, Transform, Tokens, GoldTrees).
% Gồm 18 bản ghi (3 bản ghi x 6 phép biến đổi: subst, neg, time, loc, dem, adjp),
% không trùng với hai ví dụ mẫu 's16_neg' và 's03_loc'.
% =========================================================================

% --- 1. Phép biến đổi subst (thay thế mục từ cùng lớp) ---

% Từ s01 ("Lan đang mỉm cười.") -> thay 'mỉm cười' bằng 'làm việc' (intransitive)
derived('s01_subst', 's01', subst,
        ['lan', 'đang', 'làm việc'],
        [s(np(pn('lan')),
           vp(advp(adv('đang')), v('làm việc')))]).

% Từ s04 ("Minh mượn hai cuốn sách mới.") -> thay 'sách' bằng 'tạp chí' (object_noun, thỏa unit_for)
derived('s04_subst', 's04', subst,
        ['minh', 'mượn', 'hai', 'cuốn', 'tạp chí', 'mới'],
        [s(np(pn('minh')),
           vp(v('mượn'),
              np(det(cd('hai')),
                 np(np(un('cuốn'), n('tạp chí')), adjp(adj('mới'))))))]).

% Từ s11 ("Hoa đang học ở nhà.") -> thay 'nhà' bằng 'thư viện' (place_noun; 2 cây chuẩn)
derived('s11_subst', 's11', subst,
        ['hoa', 'đang', 'học', 'ở', 'thư viện'],
        [s(np(pn('hoa')),
           vp(advp(adv('đang')), v('học'),
              pp(p('ở'), np(n('thư viện'))))),
         s(np(pn('hoa')),
           vp(advp(adv('đang')), v('học')),
           pp(p('ở'), np(n('thư viện'))))]).

% --- 2. Phép biến đổi neg (thêm phủ định trước động từ đầu VP) ---

% Từ s04 ("Minh mượn hai cuốn sách mới.") -> thêm neg('không')
derived('s04_neg', 's04', neg,
        ['minh', 'không', 'mượn', 'hai', 'cuốn', 'sách', 'mới'],
        [s(np(pn('minh')),
           vp(neg('không'), v('mượn'),
              np(det(cd('hai')),
                 np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))]).

% Từ s09 ("Sáng nay, Nam học bài ở thư viện.") -> thêm neg('không') (2 cây chuẩn)
derived('s09_neg', 's09', neg,
        ['sáng nay', ',', 'nam', 'không', 'học', 'bài', 'ở', 'thư viện'],
        [s(advp_time('sáng nay'), ',',
           np(pn('nam')),
           vp(neg('không'), v('học'), np(n('bài')),
              pp(p('ở'), np(n('thư viện'))))),
         s(advp_time('sáng nay'), ',',
           np(pn('nam')),
           vp(neg('không'), v('học'), np(n('bài'))),
           pp(p('ở'), np(n('thư viện'))))]).

% Từ s19 ("Tuần trước, Minh trả tạp chí.") -> thêm neg('chưa')
derived('s19_neg', 's19', neg,
        ['tuần trước', ',', 'minh', 'chưa', 'trả', 'tạp chí'],
        [s(advp_time('tuần trước'), ',',
           np(pn('minh')),
           vp(neg('chưa'), v('trả'), np(n('tạp chí'))))]).

% --- 3. Phép biến đổi time (thêm trạng ngữ thời gian và dấu phẩy đầu câu) ---

% Từ s02 ("Các sinh viên đang làm bài.") -> thêm 'sáng nay', ','
derived('s02_time', 's02', time,
        ['sáng nay', ',', 'các', 'sinh viên', 'đang', 'làm', 'bài'],
        [s(advp_time('sáng nay'), ',',
           np(det('các'), np(n('sinh viên'))),
           vp(advp(adv('đang')), v('làm'), np(n('bài'))))]).

% Từ s12 ("Các sinh viên đang đọc sách trong thư viện.") -> thêm 'hôm nay', ',' (2 cây chuẩn)
derived('s12_time', 's12', time,
        ['hôm nay', ',', 'các', 'sinh viên', 'đang', 'đọc', 'sách', 'trong', 'thư viện'],
        [s(advp_time('hôm nay'), ',',
           np(det('các'), np(n('sinh viên'))),
           vp(advp(adv('đang')), v('đọc'), np(n('sách')),
              pp(p('trong'), np(n('thư viện'))))),
         s(advp_time('hôm nay'), ',',
           np(det('các'), np(n('sinh viên'))),
           vp(advp(adv('đang')), v('đọc'), np(n('sách'))),
           pp(p('trong'), np(n('thư viện'))))]).

% Từ s15 ("Sinh viên này không nộp bài.") -> thêm 'tối qua', ','
derived('s15_time', 's15', time,
        ['tối qua', ',', 'sinh viên', 'này', 'không', 'nộp', 'bài'],
        [s(advp_time('tối qua'), ',',
           np(n('sinh viên'), dem('này')),
           vp(neg('không'), v('nộp'), np(n('bài'))))]).

% --- 4. Phép biến đổi loc (thêm cụm giới từ chỉ nơi chốn cuối câu -> 2 cây chuẩn) ---

% Từ s01 ("Lan đang mỉm cười.") -> thêm 'ở lớp'
derived('s01_loc', 's01', loc,
        ['lan', 'đang', 'mỉm cười', 'ở', 'lớp'],
        [s(np(pn('lan')),
           vp(advp(adv('đang')), v('mỉm cười'),
              pp(p('ở'), np(n('lớp'))))),
         s(np(pn('lan')),
           vp(advp(adv('đang')), v('mỉm cười')),
           pp(p('ở'), np(n('lớp'))))]).

% Từ s13 ("Lan không đọc sách.") -> thêm 'ở thư viện'
derived('s13_loc', 's13', loc,
        ['lan', 'không', 'đọc', 'sách', 'ở', 'thư viện'],
        [s(np(pn('lan')),
           vp(neg('không'), v('đọc'), np(n('sách')),
              pp(p('ở'), np(n('thư viện'))))),
         s(np(pn('lan')),
           vp(neg('không'), v('đọc'), np(n('sách'))),
           pp(p('ở'), np(n('thư viện'))))]).

% Từ s16 ("Hôm nay, Nam nghỉ.") -> thêm 'ở nhà'
derived('s16_loc', 's16', loc,
        ['hôm nay', ',', 'nam', 'nghỉ', 'ở', 'nhà'],
        [s(advp_time('hôm nay'), ',',
           np(pn('nam')),
           vp(v('nghỉ'), pp(p('ở'), np(n('nhà'))))),
         s(advp_time('hôm nay'), ',',
           np(pn('nam')),
           vp(v('nghỉ')),
           pp(p('ở'), np(n('nhà'))))]).

% --- 5. Phép biến đổi dem (thêm chỉ định từ vào cụm danh từ tân ngữ) ---

% Từ s05 ("Hoa đã trả sách.") -> thêm dem('đó') vào np(n('sách'))
derived('s05_dem', 's05', dem,
        ['hoa', 'đã', 'trả', 'sách', 'đó'],
        [s(np(pn('hoa')),
           vp(advp(adv('đã')), v('trả'),
              np(n('sách'), dem('đó'))))]).

% Từ s10 ("Hôm qua, Minh mượn sách ở thư viện.") -> thêm dem('này') vào np(n('sách')) (2 cây chuẩn)
derived('s10_dem', 's10', dem,
        ['hôm qua', ',', 'minh', 'mượn', 'sách', 'này', 'ở', 'thư viện'],
        [s(advp_time('hôm qua'), ',',
           np(pn('minh')),
           vp(v('mượn'), np(n('sách'), dem('này')),
              pp(p('ở'), np(n('thư viện'))))),
         s(advp_time('hôm qua'), ',',
           np(pn('minh')),
           vp(v('mượn'), np(n('sách'), dem('này'))),
           pp(p('ở'), np(n('thư viện'))))]).

% Từ s20 ("Nam không mượn tờ báo.") -> thêm dem('này') vào np(un('tờ'), n('báo'))
derived('s20_dem', 's20', dem,
        ['nam', 'không', 'mượn', 'tờ', 'báo', 'này'],
        [s(np(pn('nam')),
           vp(neg('không'), v('mượn'),
              np(np(un('tờ'), n('báo')), dem('này'))))]).

% --- 6. Phép biến đổi adjp (thêm cụm tính từ vào cụm danh từ tân ngữ) ---

% Từ s14 ("Minh chưa trả sách.") -> thêm adjp(adj('cũ')) vào np(n('sách'))
derived('s14_adjp', 's14', adjp,
        ['minh', 'chưa', 'trả', 'sách', 'cũ'],
        [s(np(pn('minh')),
           vp(neg('chưa'), v('trả'),
              np(n('sách'), adjp(adj('cũ')))))]).

% Từ s17 ("Sinh viên này mượn một cuốn sách.") -> thêm adjp(adj('mới')) vào np(un('cuốn'), n('sách'))
derived('s17_adjp', 's17', adjp,
        ['sinh viên', 'này', 'mượn', 'một', 'cuốn', 'sách', 'mới'],
        [s(np(n('sinh viên'), dem('này')),
           vp(v('mượn'),
              np(det(cd('một')),
                 np(np(un('cuốn'), n('sách')), adjp(adj('mới'))))))]).

% Từ s19 ("Tuần trước, Minh trả tạp chí.") -> thêm adjp(adj('mới')) vào np(n('tạp chí'))
derived('s19_adjp', 's19', adjp,
        ['tuần trước', ',', 'minh', 'trả', 'tạp chí', 'mới'],
        [s(advp_time('tuần trước'), ',',
           np(pn('minh')),
           vp(v('trả'),
              np(n('tạp chí'), adjp(adj('mới')))))]).
