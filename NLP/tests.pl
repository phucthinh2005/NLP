:- encoding(utf8).

% =========================================================================
% Bộ kiểm thử của nhóm: test_case(Id, Tokens, ExpectedTrees).
% Gồm:
%   - 3 câu mơ hồ (tc01 - tc03, mỗi câu có 2 cây kỳ vọng)
%   - 5 cặp tối thiểu chuỗi bị bác bỏ - câu đối chứng đúng ngữ pháp (tc04 - tc13)
% Không trùng với các ca ví dụ t01 - t03 trong yêu cầu đồ án.
% =========================================================================

% --- PHẦN 1: CÁC CÂU MƠ HỒ (tối thiểu 3 câu) ---

% tc01: Mơ hồ gắn PP ('trong lớp' gắn vào VP hoặc vào S) trên câu phủ định
test_case(tc01,
          ['an', 'không', 'đọc', 'tạp chí', 'trong', 'lớp'],
          [s(np(pn('an')),
             vp(neg('không'), v('đọc'), np(n('tạp chí')),
                pp(p('trong'), np(n('lớp'))))),
           s(np(pn('an')),
             vp(neg('không'), v('đọc'), np(n('tạp chí'))),
             pp(p('trong'), np(n('lớp'))))]).

% tc02: Mơ hồ gắn PP trên câu có trạng ngữ thời gian đầu câu và cụm danh từ mở rộng
test_case(tc02,
          ['tối qua', ',', 'lan', 'đọc', 'một', 'cuốn', 'sách', 'rất', 'hay', 'ở', 'nhà'],
          [s(advp_time('tối qua'), ',',
             np(pn('lan')),
             vp(v('đọc'),
                np(det(cd('một')),
                   np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay')))),
                pp(p('ở'), np(n('nhà'))))),
           s(advp_time('tối qua'), ',',
             np(pn('lan')),
             vp(v('đọc'),
                np(det(cd('một')),
                   np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))),
             pp(p('ở'), np(n('nhà'))))]).

% tc03: Mơ hồ gắn PP trên câu có động từ 'thích' + VP trần (chỉ có 2 cây: PP gắn vào VP ngoài hoặc S, không gắn vào VP trần bên trong)
test_case(tc03,
          ['anh', 'giảng viên', 'này', 'rất', 'thích', 'đọc', 'báo', 'ở', 'thư viện'],
          [s(np(n('anh'), np(n('giảng viên'), dem('này'))),
             vp(advp(adv('rất')), v('thích'),
                vp(v('đọc'), np(n('báo'))),
                pp(p('ở'), np(n('thư viện'))))),
           s(np(n('anh'), np(n('giảng viên'), dem('này'))),
             vp(advp(adv('rất')), v('thích'),
                vp(v('đọc'), np(n('báo')))),
             pp(p('ở'), np(n('thư viện'))))]).

% --- PHẦN 2: CÁC CẶP CHUỖI BỊ BÁC BỎ - CÂU ĐỐI CHỨNG (tối thiểu 3 cặp) ---

% Cặp 1 (tc04/tc05): Kiểm tra khung nội/ngoại động từ (Subcat)
% 'làm việc' là nội động từ nên không nhận tân ngữ 'bài'; thay bằng 'làm' (ngoại động từ) thì hợp lệ.
test_case(tc04, ['lan', 'đang', 'làm việc', 'bài'], []).
test_case(tc05, ['lan', 'đang', 'làm', 'bài'],
          [s(np(pn('lan')),
             vp(advp(adv('đang')), v('làm'), np(n('bài'))))]).

% Cặp 2 (tc06/tc07): Kiểm tra ràng buộc loại từ - danh từ (unit_for/2)
% ('tờ', 'sách') không có trong unit_for/2; thay 'sách' bằng 'báo' thì hợp lệ.
test_case(tc06, ['nam', 'tìm', 'một', 'tờ', 'sách'], []).
test_case(tc07, ['nam', 'tìm', 'một', 'tờ', 'báo'],
          [s(np(pn('nam')),
             vp(v('tìm'), np(det(cd('một')), np(un('tờ'), n('báo')))))]).

% Cặp 3 (tc08/tc09): Kiểm tra lớp danh từ chỉ nơi chốn (place_noun) trong cụm giới từ PP
% 'sách' thuộc object_noun nên bị chặn sau giới từ 'ở'; thay bằng 'lớp' (place_noun) thì hợp lệ.
test_case(tc08, ['hoa', 'đang', 'học', 'ở', 'sách'], []).
test_case(tc09, ['hoa', 'đang', 'học', 'ở', 'lớp'],
          [s(np(pn('hoa')),
             vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('lớp'))))),
           s(np(pn('hoa')),
             vp(advp(adv('đang')), v('học')),
             pp(p('ở'), np(n('lớp'))))]).

% Cặp 4 (tc10/tc11): Kiểm tra ràng buộc phó từ mức độ 'rất' trước động từ
% 'rất' không đứng trước động từ hành động 'đọc'; thay 'đọc' bằng 'thích' thì hợp lệ.
test_case(tc10, ['minh', 'rất', 'đọc', 'sách'], []).
test_case(tc11, ['minh', 'rất', 'thích', 'sách'],
          [s(np(pn('minh')),
             vp(advp(adv('rất')), v('thích'), np(n('sách'))))]).

% Cặp 5 (tc12/tc13): Kiểm tra ràng buộc danh từ xưng hô 'anh' chỉ đứng trước cụm danh từ chỉ người (person_noun)
% 'máy tính' là object_noun nên không đi sau danh từ xưng hô 'anh'; thay bằng 'thủ thư' (person_noun) thì hợp lệ.
test_case(tc12, ['anh', 'máy tính', 'đó', 'đang', 'nghỉ'], []).
test_case(tc13, ['anh', 'thủ thư', 'đó', 'đang', 'nghỉ'],
          [s(np(n('anh'), np(n('thủ thư'), dem('đó'))),
             vp(advp(adv('đang')), v('nghỉ')))]).
