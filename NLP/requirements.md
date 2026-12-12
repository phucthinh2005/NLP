# Bộ phân tích cú pháp DCG cho tiếng Việt

**Yêu cầu đồ án**

| Học phần | Lớp | Học kỳ / Năm học |
| :--- | :--- | :--- |
| Ngôn ngữ học máy tính | DCT123C1–DCT123C6 | HK1 / 2026–2027 |

- **Thời gian thực hiện:** 3 tuần
- **Hạn nộp:** 20/12/2026
- **Quy mô nhóm:** 1–2 sinh viên
- **Môi trường:** SWI-Prolog

---

## 1 Mục tiêu và dữ liệu

### 1.1 Mục tiêu

Đồ án tập trung vào *thiết kế văn phạm* và *xây dựng dữ liệu* cho một tập con câu tiếng Việt:

1. viết văn phạm phi ngữ cảnh (CFG) cho các hiện tượng H1–H5;
2. chuyển CFG thành văn phạm DCG, dùng tham số phụ (extra argument) để dựng cây cú pháp và để truyền hoặc hợp nhất (unify) thông tin cú pháp;
3. tự xây dựng dữ liệu kiểm thử (câu phái sinh, câu mơ hồ, chuỗi sai) cùng cây chuẩn;
4. chạy văn phạm trên dữ liệu, đối chiếu với cây chuẩn và giải thích các khác biệt.

Phần viết mã Prolog chỉ gồm các luật DCG. Không phải viết chương trình phụ trợ: việc chạy câu dùng một truy vấn có sẵn (Mục 4.2), việc đối chiếu làm bằng tay.

### 1.2 Tài liệu được cung cấp

- `corpus/corpus_seed.pl`: 20 câu hạt giống (seed) cùng các cây chuẩn (gold tree), tức các cây cú pháp được coi là đúng;
- `corpus/lexicon.pl`: từ vựng (lexicon) cố định, 60 mục từ;
- `corpus/conventions.pdf`: quy ước token, định dạng hai tệp dữ liệu, danh sách 20 câu hạt giống và dạng cây;
- `report_template/`: mẫu báo cáo.

Không được sửa các tệp được cung cấp. Khi nộp bài, kèm bản sao chính xác (giống hệt từng byte) của `corpus_seed.pl` và `lexicon.pl` (Mục 5).
Ngoài ra, giảng viên giữ riêng một tập kiểm tra (10 câu thăm dò và 9 chuỗi phải bị bác bỏ) để chấm văn phạm (Mục 4.5).

### 1.3 Ký hiệu dùng trong tài liệu

Các ký hiệu dưới đây được dùng xuyên suốt tài liệu; đọc kỹ mục này trước khi đọc các mục sau.

**Token và danh sách token.** Một câu được đưa vào văn phạm dưới dạng *danh sách token*: một danh sách Prolog, mỗi phần tử là một atom ứng với một mục từ, viết thường, không có dấu câu cuối câu. Mục từ nhiều tiếng là một token có dấu cách, và phải đặt trong dấu nháy đơn. Ví dụ, câu *Lan đang mỉm cười.* được biểu diễn là `['lan', 'đang', 'mỉm cười']`. Dấu nháy dùng được cho mọi atom: `'lan'` và `lan` là cùng một atom. Quy ước đầy đủ ở Mục 1 của `conventions.pdf`.

**Luật CFG.** Luật CFG được viết dạng `A → B C`, đọc là “A gồm B rồi đến C”. Nhiều vế phải của cùng một vế trái có thể gộp bằng dấu `|`, ví dụ `NP → PN | N`. Tên ký hiệu không kết thúc dùng chữ in hoa ứng với các nhãn trong `conventions.pdf` (`S`, `NP`, `VP`, `PP`, `ADVP`, `UN`, `N`, ...).

**Cây cú pháp viết dạng term Prolog.** Mỗi cây cú pháp được viết thành một *term* Prolog: tên của term (functor) là nhãn phạm trù của nút; các tham số của term là các nút con, theo thứ tự từ trái sang phải; các atom ở tầng cuối cùng là lá, tức các token. Ví dụ, cây của câu hạt giống `s01` *Lan đang mỉm cười* viết và vẽ như sau:

```prolog
s(np(pn('lan')),
  vp(advp(adv('đang')), v('mỉm cười')))
```

> Đọc: nút `s` (câu) có hai con là `np` (cụm danh từ) và `vp` (cụm động từ); `np` chứa danh từ riêng `pn` với lá `'lan'`; `vp` chứa cụm phó từ `advp` và động từ `v`.

```text
          s
       /     \
     np       vp
     |      /    \
     pn   advp    v
     |     |      |
    lan   adv  mỉm cười
           |
          đang
```

Bảng đầy đủ các nhãn (`s`, `np`, `vp`, `pp`, `un`, `n`, `neg`, ...) và dạng cây cho từng cấu trúc ở Mục 4 của `conventions.pdf`.

**Chuỗi lá.** Chuỗi lá (yield) của một cây là danh sách các lá đọc từ trái sang phải. Chuỗi lá của cây trên là `['lan', 'đang', 'mỉm cười']`, chính là danh sách token của câu.

**Hai cây giống hệt nhau.** Hai cây được coi là giống nhau khi chúng *giống hệt nhau*: cùng nhãn ở mọi nút, cùng số con, cùng thứ tự con, cùng lá. Ví dụ `np(pn('lan'))` và `np(n('lan'))` là hai cây khác nhau vì nhãn `pn` khác `n`.

**Tên kèm số tham số.** Cách viết `tên/n` chỉ một sự kiện (fact) Prolog có tên `tên` và `n` tham số, ví dụ `entry/2`, `derived/5`, `test_case/3`. Cách viết `tên//n` chỉ một ký hiệu không kết thúc DCG có `n` tham số phụ; ví dụ `s//1` là ký hiệu `s` có một tham số phụ, viết trong luật là `s(T)`. Lưu ý: trong các thông báo lỗi và cảnh báo, SWI-Prolog gọi `s//1` là `s/3`, vì mỗi ký hiệu DCG được dịch thành một vị từ có thêm hai tham số ẩn.

### 1.4 Tiến độ gợi ý

| Tuần | Kết quả nên đạt |
| :---: | :--- |
| 1 | Đọc ngữ liệu và quy ước. Viết CFG, chuyển sang DCG; chạy được các câu hạt giống đơn giản (H1, H2) và đối chiếu dạng cây. |
| 2 | Hoàn tất H1–H5 và tham số phụ. Viết `derived.pl` và `tests.pl`. |
| 3 | Chạy và đối chiếu mọi câu, sửa văn phạm, viết báo cáo; giải nén thử bài nộp và nạp lại các tệp. |

---

## 2 Văn phạm CFG và DCG

| Mã | Phạm vi bắt buộc |
| :--- | :--- |
| H1 | Nội động từ, như *mỉm cười* ở `s01` và *học* ở `s11`. |
| H2 | Động từ có tân ngữ (*làm bài*, *học bài*) và động từ *thích* có bổ ngữ là cụm động từ (`s06`). |
| H3 | Cụm danh từ có định từ, số từ, danh từ chỉ đơn vị, cụm tính từ, chỉ định từ hoặc danh từ xưng hô, như *anh sinh viên đó* (`s06`) và *một cuốn sách rất hay* (`s07`). |
| H4 | Trạng ngữ chỉ thời gian ở đầu câu, theo sau là dấu phẩy; cụm giới từ chỉ nơi chốn gắn vào cụm động từ hoặc vào câu. |
| H5 | Phủ định bằng *không* hoặc *chưa* đặt trước động từ trong cụm động từ. |

### 2.1 Bước 1: Viết văn phạm CFG

- Viết các luật CFG (ký hiệu ở Mục 1.3) bao phủ H1–H5. Ký hiệu khởi đầu là `S`. Cây do văn phạm tạo ra phải đúng dạng trong `conventions.pdf`, nên vế phải của mỗi luật phải khớp với các con của nút tương ứng trong cây.
- Luật từ vựng (dạng `N → 'sách' | 'báo' | ...`) không cần liệt kê hết; chỉ cần nêu mỗi phạm trù từ vựng lấy từ lớp nào trong `entry/2`.
- Với mỗi luật, cho một ví dụ cụm từ mà luật đó tạo ra.
- Chỉ ra luật nào gây mơ hồ (một câu có nhiều cây), và luật nào đệ quy trái (dạng `A → A ...`) nếu có.

**Ví dụ:** bốn luật CFG đủ cho câu `s01` *Lan đang mỉm cười*:

```text
S    → NP VP
NP   → PN
VP   → ADVP V
ADVP → ADV
```

### 2.2 Bước 2: Chuyển CFG thành DCG

- Mỗi luật CFG trở thành một luật DCG trong tệp `grammar.pl`. Mỗi ký hiệu không kết thúc có một tham số phụ đầu tiên chứa cây của nó. Trong báo cáo, lập bảng đối chiếu: mỗi luật CFG và luật DCG tương ứng.
- Ví dụ, bốn luật CFG ở trên trở thành:

```prolog
s(s(NP, VP))     --> np(NP), vp(VP).
np(np(PN))       --> pn(PN).
vp(vp(ADVP, V))  --> advp(ADVP), v(V).
advp(advp(ADV))  --> adv(ADV).
```

> Đọc luật thứ nhất: một câu có cây `s(NP, VP)` gồm một cụm danh từ có cây `NP` rồi đến một cụm động từ có cây `VP`.

- Luật từ vựng tra lớp của từ trong `lexicon.pl` bằng `entry/2` (lớp và nhãn tương ứng ở Mục 2 của `conventions.pdf`). Ví dụ, luật cho danh từ riêng:

```prolog
pn(pn(W)) --> [W], { entry(W, proper_name) }.
```

> Đọc: đọc một token `W`; nếu `W` có lớp `proper_name` trong từ vựng thì cây là `pn(W)`. Phần trong cặp ngoặc nhọn `{ }` là điều kiện Prolog, không đọc thêm token.

- Luật đệ quy trái trong CFG làm DCG lặp vô hạn, nên phải được viết lại trước khi chuyển sang DCG; nêu cách viết lại trong báo cáo.

### 2.3 Bước 3: Thêm tham số phụ mang thông tin cú pháp

- Ngoài tham số cây, phải có ít nhất một tham số phụ mang thông tin cú pháp và dùng phép hợp nhất để chặn được một chuỗi sai ngữ pháp mà CFG ở Bước 1 vẫn chấp nhận.
- **Ví dụ 1, khung động từ:** đánh dấu động từ là nội động (`intransitive`) hay ngoại động (`transitive`); luật cụm động từ có tân ngữ chỉ nhận ngoại động từ. Nhờ đó chuỗi `['hoa', 'nghỉ', 'sách']` bị bác bỏ, còn `['hoa', 'trả', 'sách']` được chấp nhận.
- **Ví dụ 2, danh từ chỉ đơn vị:** chỉ ghép danh từ chỉ đơn vị với danh từ khi cặp đó có trong `unit_for/2`. Nhờ đó `['nam', 'mượn', 'tờ', 'sách']` bị bác bỏ, còn `['nam', 'mượn', 'tờ', 'báo']` được chấp nhận.
- Trong báo cáo, giải thích ít nhất một luật như vậy: thông tin gì được thêm, được hợp nhất ở đâu, và chuỗi nào bị chặn.

### 2.4 Yêu cầu đối với tệp `grammar.pl`

- Ký hiệu khởi đầu là `s//1`: truy vấn `phrase(s(T), Tokens)` cho cây `T` của câu `Tokens`.
- Tệp nạp được trong SWI-Prolog, không có lỗi và không có cảnh báo. Đặt các luật của cùng một ký hiệu liền nhau để tránh cảnh báo *discontiguous*.
- Dùng từ vựng cố định: `grammar.pl` không định nghĩa thêm từ, và nạp `lexicon.pl` bằng dòng sau ở đầu tệp:

```prolog
:- ensure_loaded(lexicon).
```

- Mọi truy vấn ở Mục 4 phải dừng (không lặp vô hạn). Với từ không có trong từ vựng, văn phạm chỉ cần không tạo ra cây nào; không phải xử lý gì thêm.
- Văn phạm phải dùng luật tổng quát và từ vựng; không được đọc `corpus_seed.pl` hay gán sẵn cây theo mã câu hoặc theo cả danh sách token.

### 2.5 Tập cây chuẩn của câu hạt giống

Một câu có thể có nhiều cây đúng (câu mơ hồ). Trong `corpus_seed.pl`, mỗi câu hạt giống có một *cây chính*; các cây đúng khác (nếu có) được ghi bằng `seed_alternative/2` với cùng mã câu. *Tập cây chuẩn* (gold set) của một câu hạt giống gồm cây chính và mọi cây trong `seed_alternative/2` có cùng mã câu. Ví dụ, `s09`–`s12` có cụm nơi chốn ở cuối câu nên mỗi câu có hai cây chuẩn: cụm này gắn vào cụm động từ hoặc gắn vào câu.

---

## 3 Xây dựng dữ liệu phái sinh

### 3.1 Mục đích và thuật ngữ

Hai mươi câu hạt giống chưa đủ để kiểm tra văn phạm. Nhóm tự tạo thêm câu kiểm thử bằng cách lấy một câu hạt giống, áp dụng một phép biến đổi lên câu và cây của nó, rồi viết ra câu mới cùng cây chuẩn của câu mới. Đây là bài tập về dữ liệu: nhóm phải viết đúng câu tiếng Việt và viết đúng cây theo `conventions.pdf`.

- **Câu gốc** (parent): câu hạt giống được đem biến đổi. Chỉ 20 câu hạt giống được dùng làm câu gốc; không biến đổi tiếp một câu phái sinh.
- **Câu phái sinh** (derived sentence): câu thu được từ một câu gốc sau *đúng một* phép biến đổi.
- **Bản ghi phái sinh**: một sự kiện Prolog `derived/5` ghi lại một câu phái sinh cùng các cây chuẩn của nó (Mục 3.4). Mọi bản ghi phái sinh được viết trong tệp `derived.pl`.

### 3.2 Sáu phép biến đổi

| STT | Mã | Thao tác trên cây | Không áp dụng khi |
| :---: | :--- | :--- | :--- |
| 1 | `subst` | Thay đúng một mục từ (một lá của cây) bằng một mục từ khác cùng lớp trong `entry/2`. Giữ các ràng buộc cú pháp, kể cả cặp danh từ chỉ đơn vị – danh từ trong `unit_for/2`. Cấu trúc cây giữ nguyên. | Không có mục từ thay thế phù hợp. |
| 2 | `neg` | Với cụm động từ có con đầu tiên là động từ `v(V)`, thêm `neg('không')` hoặc `neg('chưa')` ngay trước `v(V)`. | Cụm động từ bắt đầu bằng phó từ (*đang*, *đã*, *rất*) hoặc đã có phủ định. |
| 3 | `time` | Thêm trạng ngữ chỉ thời gian và token `','` vào đầu câu: `s(NP, VP)` thành `s(advp_time(T), ',', NP, VP)`, với `T` là token chỉ thời gian; câu vẫn là một nút `s` phẳng. | Câu đã có trạng ngữ chỉ thời gian ở đầu câu. |
| 4 | `loc` | Thêm một cụm giới từ chỉ nơi chốn vào cuối câu. Cụm này gắn vào `VP` hoặc vào `S`, nên câu phái sinh có hai cây chuẩn. | Câu đã có cụm giới từ chỉ nơi chốn. |
| 5 | `dem` | Thêm chỉ định từ `dem(X)` (*này* hoặc *đó*) vào cụm danh từ tân ngữ, theo dạng ở Mục 4 của `conventions.pdf`: `np(n(N))` thành `np(n(N), dem(X))`; `np(un(U), n(N))` thành `np(np(un(U), n(N)), dem(X))`. | Không có tân ngữ là cụm danh từ; tân ngữ là danh từ riêng hoặc đã có chỉ định từ. |
| 6 | `adjp` | Thêm cụm tính từ vào cụm danh từ tân ngữ, sau danh từ và trước chỉ định từ nếu có: `np(n(N))` thành `np(n(N), adjp(adj(A)))`; `np(un(U), n(N))` thành `np(np(un(U), n(N)), adjp(adj(A)))`. | Không có tân ngữ là cụm danh từ; tân ngữ là danh từ riêng hoặc đã có cụm tính từ. |

Trong bảng, chữ in hoa (`NP`, `VP`, `V`, `T`, `N`, `U`, `X`, `A`) là chỗ trống đại diện cho một cây con hoặc một token cụ thể.

**Ví dụ áp dụng từng phép lên câu gốc `s03`** *Lan đang đọc sách*, có cây `s(np(pn('lan')), vp(advp(adv('đang')), v('đọc'), np(n('sách'))))`:

| Mã | Câu phái sinh | Thay đổi trên cây |
| :--- | :--- | :--- |
| `subst` | *Lan đang đọc báo* | `n('sách')` thành `n('báo')` (cùng lớp `object_noun`) |
| `neg` | không áp dụng | cụm động từ bắt đầu bằng phó từ *đang*; xem Ví dụ 1 ở Mục 3.5 |
| `time` | *Hôm nay, Lan đang đọc sách* | `s(NP, VP)` thành `s(advp_time('hôm nay'), ',', NP, VP)` |
| `loc` | *Lan đang đọc sách ở thư viện* | thêm `pp(p('ở'), np(n('thư viện')))`; có 2 cây chuẩn (Ví dụ 2) |
| `dem` | *Lan đang đọc sách này* | `np(n('sách'))` thành `np(n('sách'), dem('này'))` |
| `adjp` | *Lan đang đọc sách mới* | `np(n('sách'))` thành `np(n('sách'), adjp(adj('mới')))` |

Với câu gốc `s01` *Lan đang mỉm cười* (không có tân ngữ), hai phép `dem` và `adjp` không áp dụng được. Mọi từ trong các ví dụ đều có trong `lexicon.pl`; khi làm đồ án, chỉ dùng từ có trong tệp này.

### 3.3 Yêu cầu về dữ liệu phái sinh

- **Số lượng:** mỗi phép biến đổi có ít nhất 3 câu phái sinh, lấy từ 3 câu gốc khác nhau; tổng cộng ít nhất 18 câu.
- **Câu đúng:** câu phái sinh phải là câu tiếng Việt đúng ngữ pháp, chỉ dùng từ có trong `lexicon.pl`, và vẫn thuộc phạm vi H1–H5.
- **Cây chuẩn đầy đủ:** viết mọi cây đúng của câu phái sinh theo `conventions.pdf`. Nếu câu gốc có hai cây chuẩn (`s09`–`s12`), hoặc phép biến đổi thêm cụm nơi chốn (phép `loc`), câu phái sinh có hai cây chuẩn.
- **Khớp với câu:** chuỗi lá của mỗi cây chuẩn phải đúng bằng danh sách token của câu phái sinh.
- Cây chuẩn phải được viết theo quy ước, *không* chép từ kết quả chạy văn phạm của nhóm; nếu chép, việc kiểm thử mất ý nghĩa.
- Hai bản ghi ví dụ ở Mục 3.5 (`'s16_neg'`, `'s03_loc'`) không được tính vào số lượng tối thiểu.

### 3.4 Bản ghi phái sinh

Mỗi câu phái sinh được ghi thành một sự kiện Prolog có 5 tham số, kết thúc bằng dấu chấm:

```prolog
derived(Id, ParentId, Transform, Tokens, GoldTrees).
```

| Tham số | Ý nghĩa | Giá trị trong Ví dụ 1 |
| :--- | :--- | :--- |
| `Id` | Mã riêng của câu phái sinh (một atom, không trùng với mã nào khác). Có thể ghép mã câu gốc với mã phép biến đổi. | `'s16_neg'` |
| `ParentId` | Mã của câu gốc trong `corpus_seed.pl`. | `'s16'` |
| `Transform` | Mã phép biến đổi đã dùng: `subst`, `neg`, `time`, `loc`, `dem` hoặc `adjp`. | `neg` |
| `Tokens` | Danh sách token của câu phái sinh. | `['hôm nay', ',', 'nam', 'không', 'nghỉ']` |
| `GoldTrees` | *Danh sách* mọi cây chuẩn của câu phái sinh, không trùng nhau, thứ tự tùy ý. Luôn là danh sách, kể cả khi chỉ có một cây. | danh sách gồm một cây (xem Bước 4 của Ví dụ 1) |

### 3.5 Ví dụ đầy đủ

Hai ví dụ dưới đây dùng câu hạt giống `s16` và `s03` trong `corpus_seed.pl`; cây viết theo `conventions.pdf`. Nút được thêm vào cây được đánh dấu trong phần mô tả.

#### Ví dụ 1: phép `neg` trên câu *Hôm nay, Nam nghỉ*

**Bước 1 — Câu gốc và cây chuẩn.** Câu gốc `s16` có danh sách token `['hôm nay', ',', 'nam', 'nghỉ']` và một cây chuẩn:

```prolog
s(advp_time('hôm nay'), ',',
  np(pn('nam')),
  vp(v('nghỉ')))
```

```text
             s
      /    /   \    \
advp_time  ,   np   vp
    |          |    |
 hôm nay       pn   v
               |    |
              nam  nghỉ
```

**Bước 2 — Áp dụng phép `neg`.** Con đầu tiên của nút `vp` là động từ `v('nghỉ')`, nên phép `neg` áp dụng được. Chèn nút `neg('không')` ngay trước `v('nghỉ')`:

```prolog
s(advp_time('hôm nay'), ',',
  np(pn('nam')),
  vp(neg('không'), v('nghỉ')))
```

```text
             s
      /    /   \      \
advp_time  ,   np      vp
    |          |      /  \
 hôm nay       pn   neg   v
               |     |    |
              nam  không nghỉ
```

**Bước 3 — Danh sách token.** Đọc các lá của cây mới từ trái sang phải được `['hôm nay', ',', 'nam', 'không', 'nghỉ']`, tức câu phái sinh *Hôm nay, Nam không nghỉ*. Đây là giá trị của `Tokens`.

**Bước 4 — Tập cây chuẩn.** Câu gốc chỉ có một cây chuẩn, và phép `neg` cho đúng một cây mới, nên `GoldTrees` là danh sách gồm *một* phần tử: cây ở Bước 2, đặt trong cặp ngoặc vuông `[ ]`.

**Bước 5 — Bản ghi phái sinh.** Ghép năm giá trị theo bảng ở Mục 3.4:

```prolog
derived('s16_neg',                          % Id
        's16',                              % ParentId
        neg,                                % Transform
        ['hôm nay', ',', 'nam', 'không', 'nghỉ'], % Tokens
        [s(advp_time('hôm nay'), ',',       % GoldTrees: 1 cây
           np(pn('nam')),
           vp(neg('không'), v('nghỉ')))]).
```

Phần sau dấu `%` trên mỗi dòng là chú thích Prolog, chỉ để đọc cho dễ; có thể bỏ.

#### Ví dụ 2: phép `loc` trên câu *Lan đang đọc sách*

**Bước 1 — Câu gốc.** Câu `s03`, danh sách token `['lan', 'đang', 'đọc', 'sách']`, một cây chuẩn:

```prolog
s(np(pn('lan')), vp(advp(adv('đang')), v('đọc'), np(n('sách')))).
```

**Bước 2 — Áp dụng phép `loc`.** Thêm cụm giới từ *ở thư viện*, có cây `pp(p('ở'), np(n('thư viện')))`, vào cuối câu. Theo `conventions.pdf`, cụm giới từ có thể là con cuối của `vp` (bổ nghĩa cho *đọc sách*) hoặc con cuối của `s` (bổ nghĩa cho cả câu). Vì vậy câu phái sinh có hai cây đúng:

```text
    Cây A: PP gắn vào VP                     Cây B: PP gắn vào S
              s                                        s
           /     \                                /    |     \
         np       vp                            np     vp     pp
         |     /  |  \   \                      |    / | \   /  \
         pn advp  v  np   pp                    pn advp v np p   np
         |    |   |  |   /  \                   |   |  |  |  |   |
        lan  adv đọc n  p   np                 lan adv đọc n ở   n
              |      |  |    |                      |     |      |
            đang   sách ở    n                    đang  sách  thư viện
                             |
                         thư viện
```

**Bước 3 — Danh sách token.** Hai cây có cùng chuỗi lá `['lan', 'đang', 'đọc', 'sách', 'ở', 'thư viện']`: cùng một câu *Lan đang đọc sách ở thư viện* nhưng hai cách phân tích.

**Bước 4 — Tập cây chuẩn.** `GoldTrees` gồm cả hai cây A và B.

**Bước 5 — Bản ghi phái sinh.**

```prolog
derived('s03_loc', 's03', loc,
        ['lan', 'đang', 'đọc', 'sách', 'ở', 'thư viện'],
        [s(np(pn('lan')),                                    % cây A
           vp(advp(adv('đang')), v('đọc'), np(n('sách')),
              pp(p('ở'), np(n('thư viện'))))),
         s(np(pn('lan')),                                    % cây B
           vp(advp(adv('đang')), v('đọc'), np(n('sách'))),
           pp(p('ở'), np(n('thư viện'))))]).
```

Văn phạm của nhóm phải tạo ra được cả hai cây cho câu này thì mới đạt (Mục 4).

---

## 4 Kiểm thử và báo cáo

### 4.1 Bộ kiểm thử của nhóm

Ngoài câu phái sinh, nhóm viết tệp `tests.pl` gồm các ca kiểm thử nhắm vào chỗ khó của văn phạm. Mỗi ca là một sự kiện:

```prolog
test_case(Id, Tokens, ExpectedTrees).
```

`Id` là mã ca (một atom), `Tokens` là danh sách token, `ExpectedTrees` là danh sách các cây kỳ vọng; `[]` nghĩa là chuỗi phải bị bác bỏ. Yêu cầu tối thiểu:

- ít nhất 3 câu có từ hai cây kỳ vọng trở lên (câu mơ hồ);
- ít nhất 3 chuỗi phải bị bác bỏ; ngay sau mỗi chuỗi là một câu đối chứng đúng ngữ pháp, khác biệt tối thiểu với chuỗi đó (thường chỉ khác một từ);
- các ca `t01`–`t03` trong ví dụ dưới đây không được tính vào số lượng tối thiểu.

**Ví dụ một phần tệp `tests.pl`:**

```prolog
% Câu mơ hồ: kỳ vọng hai cây (PP gắn vào VP hoặc vào S)
test_case(t01, ['minh', 'đọc', 'báo', 'ở', 'lớp'],
          [s(np(pn('minh')),
             vp(v('đọc'), np(n('báo')), pp(p('ở'), np(n('lớp'))))),
           s(np(pn('minh')),
             vp(v('đọc'), np(n('báo'))),
             pp(p('ở'), np(n('lớp'))))]).

% Cặp tối thiểu: chuỗi sai (kỳ vọng []) và câu đối chứng ngay sau nó
test_case(t02, ['hoa', 'nghỉ', 'sách'], []).
test_case(t03, ['hoa', 'trả', 'sách'],
          [s(np(pn('hoa')), vp(v('trả'), np(n('sách'))))]).
```

Cặp `t02`/`t03` cho thấy thông tin nội/ngoại động từ (Mục 2.3) đã chặn chuỗi sai mà vẫn nhận câu đúng.

### 4.2 Cách chạy một câu

Mở SWI-Prolog trong thư mục chứa `grammar.pl` và `lexicon.pl`, rồi nạp văn phạm:

```prolog
?- [grammar].
```

**Liệt kê mọi cây của một câu:**

```prolog
?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts), length(Ts, N).
Ts = [s(np(pn(lan)), vp(advp(adv(đang)), v('mỉm cười')))],
N = 1.
```

`phrase(s(T), Tokens)` chạy văn phạm trên danh sách token và cho một cây `T`; `findall` gom mọi cây vào danh sách `Ts`; `N` là số cây. Prolog chỉ in dấu nháy khi atom cần đến nó, như `'mỉm cười'`. Với chuỗi bị bác bỏ, kết quả là `Ts = []` và `N = 0`.

**Kiểm tra văn phạm có tạo ra đúng một cây chuẩn hay không:** đặt chính cây chuẩn vào vị trí của `T`:

```prolog
?- phrase(s(s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))),
          ['lan', 'đang', 'mỉm cười']).
true
```

Kết quả `true` nghĩa là văn phạm tạo ra đúng cây đó cho câu đó; `false` nghĩa là không. Nếu Prolog in `true` rồi chờ (vì văn phạm còn nhánh chưa thử), nhấn Enter để kết thúc.

### 4.3 Đối chiếu kết quả

Chạy mọi câu của ba tập: 20 câu hạt giống (cây chuẩn ở Mục 2.5), các câu trong `derived.pl` (cây chuẩn là `GoldTrees`) và các ca trong `tests.pl` (cây kỳ vọng là `ExpectedTrees`). Với mỗi câu, ghi ba con số:

- **Kỳ vọng:** số cây chuẩn (hoặc cây kỳ vọng) của câu;
- **Trả về:** số cây `N` do văn phạm tạo ra (truy vấn `findall` ở trên);
- **Khớp:** số cây chuẩn mà văn phạm tạo ra được (truy vấn kiểm tra cho kết quả `true`).

Từ đó:
- **thiếu** = Kỳ vọng − Khớp (cây chuẩn mà văn phạm không tạo ra);
- **thừa** = Trả về − Khớp (cây văn phạm tạo ra nhưng không phải cây chuẩn, kể cả cây bị lặp lại).

Một câu **đạt** khi `thiếu = 0` và `thừa = 0`. Ví dụ:

| Câu | Kỳ vọng | Trả về | Khớp | Thiếu | Thừa | Đạt? |
| :--- | ---: | ---: | ---: | ---: | ---: | :---: |
| *Lan đang đọc sách ở thư viện* | 2 | 2 | 2 | 0 | 0 | có |
| *Lan đang đọc sách ở thư viện* | 2 | 3 | 1 | 1 | 2 | không |
| `['hoa', 'nghỉ', 'sách']` (phải bác bỏ) | 0 | 0 | 0 | 0 | 0 | có |
| `['hoa', 'nghỉ', 'sách']` | 0 | 1 | 0 | 0 | 1 | không |

Nếu `Ts` chứa hai cây giống hệt nhau, văn phạm có *mơ hồ giả* (spurious ambiguity): cùng một cây được tạo ra bằng hai cách. Trường hợp này làm tăng số cây thừa và phải được giải thích trong báo cáo.

### 4.4 Báo cáo kết quả

- Lập bảng đối chiếu cho từng câu (Kỳ vọng, Trả về, Khớp, Đạt).
- Tổng hợp số câu đạt theo từng tập; theo từng hiện tượng (H1–H5) trên tập hạt giống, đếm một câu vào mọi hiện tượng ghi trong `seed/4` của câu đó; theo từng phép biến đổi trên tập phái sinh.
- Với mỗi câu chưa đạt, giải thích nguyên nhân: do văn phạm, do cây chuẩn phái sinh viết sai, hay do quy ước.

### 4.5 Tập kiểm tra của giảng viên

Khi chấm, giảng viên chạy `grammar.pl` của nhóm, bằng chính các truy vấn ở Mục 4.2, trên một tập kiểm tra không công bố trước:

- 10 câu thăm dò cùng phạm vi H1–H5 và cùng từ vựng, có cây chuẩn theo `conventions.pdf`; một câu đạt khi văn phạm tạo ra đúng các cây chuẩn, không thiếu, không thừa;
- 9 chuỗi phải bị bác bỏ (văn phạm trả về `[]`), gồm các chuỗi sai trật tự hoặc thiếu thành phần, và chuỗi có từ không có trong từ vựng.

Tập này đánh giá văn phạm có tổng quát hay chỉ khớp với 20 câu hạt giống. Nhóm không phải làm gì thêm: một văn phạm viết bằng luật tổng quát, đúng quy ước, là đủ.

---

## 5 Sản phẩm nộp

Nộp một tệp ZIP đặt tên `MSSV_DCG.zip` (hoặc `MSSV1_MSSV2_DCG.zip` nếu làm cặp), gồm các tệp sau, đặt cùng một thư mục:

| Tệp | Nội dung |
| :--- | :--- |
| `report.pdf` | Báo cáo theo mẫu trong `report_template/`, gồm văn phạm CFG, bảng đối chiếu CFG–DCG, dữ liệu, kết quả và đóng góp của từng thành viên. |
| `grammar.pl` | Văn phạm DCG (Mục 2.4). |
| `lexicon.pl` | Bản sao chính xác của tệp được cung cấp. |
| `corpus_seed.pl` | Bản sao chính xác của tệp được cung cấp. |
| `derived.pl` | Các bản ghi `derived/5` do nhóm viết (Mục 3). |
| `tests.pl` | Các ca `test_case/3` do nhóm viết (Mục 4.1). |

---

## 6 Đánh giá

Thang điểm 10.

| Tiêu chí | Điểm |
| :--- | ---: |
| Văn phạm CFG: bao phủ H1–H5, đúng dạng cây, chỉ ra mơ hồ và đệ quy trái | 2,0 |
| Văn phạm DCG: tương ứng với CFG, tạo đúng cây chuẩn trên tập hạt giống và tập kiểm tra của giảng viên | 2,5 |
| Tham số phụ mang thông tin cú pháp | 1,0 |
| Dữ liệu phái sinh: câu đúng, cây chuẩn đúng quy ước và đầy đủ | 1,5 |
| Bộ kiểm thử của nhóm: câu mơ hồ, cặp chuỗi bị bác bỏ – câu đối chứng | 1,0 |
| Đối chiếu kết quả và phân tích lỗi | 1,0 |
| Tính đầy đủ và hình thức của bài nộp | 1,0 |
| **Tổng** | **10,0** |

---

**Liêm chính học thuật:** Không sử dụng AI để hiện thực đồ án. Trích dẫn đầy đủ mọi nguồn tham khảo bên ngoài.
