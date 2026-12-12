# Bộ phân tích cú pháp DCG cho tiếng Việt

**Quy ước token, dữ liệu và cây cú pháp**

---

## 1 Quy ước token

- Chữ thường, chuẩn Unicode NFC. Mọi tệp `.pl` được mã hóa UTF-8.
- Mục từ nhiều tiếng là *một* token, viết thành một atom có dấu cách giữa các tiếng, ví dụ `'mỉm cười'`, `'sinh viên'`, `'hôm qua'`. Viết đúng như trong `lexicon.pl`.
- Trong Prolog, atom có dấu cách bắt buộc đặt trong dấu nháy đơn. Dấu nháy dùng được cho mọi atom: `'lan'` và `lan` là cùng một atom. Ngữ liệu đặt mọi token trong dấu nháy.
- Cụm từ không có trong từ vựng như một mục từ thì gồm nhiều token: *học bài* là hai token `'học'`, `'bài'`.
- Dấu phẩy sau trạng ngữ chỉ thời gian ở đầu câu là token riêng `','`. Không dùng dấu phẩy ở vị trí nào khác. Bỏ dấu câu cuối câu.

**Ví dụ:**

- *Lan đang mỉm cười.* → `['lan', 'đang', 'mỉm cười']`
- *Sáng nay, Nam học bài ở thư viện.* → `['sáng nay', ',', 'nam', 'học', 'bài', 'ở', 'thư viện']`

---

## 2 Tệp dữ liệu

### `corpus_seed.pl`: 20 câu hạt giống

Tệp là module `corpus_seed`, xuất (export) hai vị từ:

| Vị từ | Ý nghĩa |
| :--- | :--- |
| `seed(Id, HienTuong, Tokens, CayChinh)` | Một câu hạt giống. `Id`: mã câu (`'s01'` ... `'s20'`); `HienTuong`: danh sách mã hiện tượng của câu (Mục 3), ví dụ `['h2', 'h3']`; `Tokens`: danh sách token; `CayChinh`: cây chính. |
| `seed_alternative(Id, Cay)` | Một cây đúng khác của câu `Id` (câu mơ hồ); mỗi `Id` có thể có không hoặc nhiều mệnh đề. |

Tập cây chuẩn của câu `Id` gồm `CayChinh` và mọi `Cay` trong `seed_alternative/2` có cùng `Id`.

**Ví dụ:**

```prolog
seed('s01', ['h1'], ['lan', 'đang', 'mỉm cười'],
     s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))).
```

### `lexicon.pl`: từ vựng

Tệp là module `lexicon`, xuất hai vị từ:

- `entry(Tu, Lop)`: từ `Tu` thuộc lớp sử dụng `Lop`. Một từ có thể có nhiều lớp, ví dụ *học* vừa là `intransitive` (*Hoa đang học ở nhà*) vừa là `transitive` (*Nam học bài*); *thích* vừa là `transitive` vừa là `vp_complement_verb` (*thích đọc sách*).
- `unit_for(U, N)`: danh từ chỉ đơn vị `U` đi được với danh từ `N`. Chỉ các cặp được liệt kê là hợp lệ: *cuốn sách*, *cuốn tạp chí*, *quyển sách*, *tờ báo*.

**Ví dụ:**

```prolog
entry('đọc', transitive).
entry('cuốn', unit_noun).
unit_for('cuốn', 'sách').
```

**Lớp sử dụng và nhãn tương ứng trong cây:**

| Lớp (`entry/2`) | Nhãn | Ghi chú, ví dụ |
| :--- | :--- | :--- |
| `proper_name` | `pn` | danh từ riêng: *Lan*, *Minh* |
| `pronoun` | `pn` | đại từ *anh ấy* (theo quy ước dữ liệu, mang nhãn `pn`) |
| `person_noun` | `n` | danh từ chỉ người: *sinh viên*, *giảng viên* |
| `object_noun` | `n` | danh từ chỉ vật: *sách*, *báo*, *bài* |
| `place_noun` | `n` | danh từ chỉ nơi chốn: *thư viện*, *nhà*, *lớp* |
| `title_noun` | `n` | danh từ xưng hô đứng trước cụm danh từ chỉ người: *anh* |
| `unit_noun` | `un` | danh từ chỉ đơn vị: *cuốn*, *quyển*, *tờ*, *cái*, *con* |
| `intransitive` | `v` | nội động từ: *mỉm cười*, *nghỉ* |
| `transitive` | `v` | ngoại động từ: *đọc*, *mượn* |
| `vp_complement_verb` | `v` | động từ nhận bổ ngữ là cụm động từ: *thích* |
| `aspect_adverb` | `adv` | phó từ thời/thể, trong `advp`: *đang*, *đã* |
| `degree_adverb` | `adv` | phó từ mức độ *rất*: trong `adjp`, hoặc trong `advp` trước *thích* |
| `negation` | `neg` | phủ định: *không*, *chưa* |
| `adjective` | `adj` | tính từ: *mới*, *cũ*, *hay* |
| `determiner` | `det` | định từ: *các*, *những*, *mỗi* |
| `cardinal` | `cd` | số từ, trong `det(cd(C))`: *một*, *hai*, *ba* |
| `demonstrative` | `dem` | chỉ định từ: *này*, *đó* |
| `preposition` | `p` | giới từ: *ở*, *trong*, *tại* |
| `time_adverb` | `advp_time` | trạng ngữ chỉ thời gian: *hôm qua*, *sáng nay* |

---

## 3 Hiện tượng ngữ pháp và 20 câu hạt giống

| Mã | Hiện tượng |
| :--- | :--- |
| H1 | Nội động từ |
| H2 | Động từ có bổ ngữ: tân ngữ là cụm danh từ, hoặc bổ ngữ là cụm động từ (*thích đọc sách*) |
| H3 | Cụm danh từ mở rộng: định từ, số từ, danh từ chỉ đơn vị, cụm tính từ, chỉ định từ, danh từ xưng hô |
| H4 | Trạng ngữ thời gian đầu câu + dấu phẩy; cụm giới từ chỉ nơi chốn |
| H5 | Phủ định (*không*, *chưa*) trước động từ |

Mỗi câu có thể mang nhiều mã hiện tượng.

| Mã | Câu | Hiện tượng | Số token |
| :--- | :--- | :--- | ---: |
| s01 | Lan đang mỉm cười. | H1 | 3 |
| s02 | Các sinh viên đang làm bài. | H2, H3 | 5 |
| s03 | Lan đang đọc sách. | H2 | 4 |
| s04 | Minh mượn hai cuốn sách mới. | H2, H3 | 6 |
| s05 | Hoa đã trả sách. | H2 | 4 |
| s06 | Anh sinh viên đó rất thích đọc sách. | H2, H3 | 7 |
| s07 | Nam đang đọc một cuốn sách rất hay. | H2, H3 | 8 |
| s08 | Anh ấy đang tìm một cuốn tạp chí cũ. | H2, H3 | 7 |
| s09 | Sáng nay, Nam học bài ở thư viện. | H2, H4 | 7 |
| s10 | Hôm qua, Minh mượn sách ở thư viện. | H2, H4 | 7 |
| s11 | Hoa đang học ở nhà. | H1, H4 | 5 |
| s12 | Các sinh viên đang đọc sách trong thư viện. | H2, H3, H4 | 7 |
| s13 | Lan không đọc sách. | H2, H5 | 4 |
| s14 | Minh chưa trả sách. | H2, H5 | 4 |
| s15 | Sinh viên này không nộp bài. | H2, H3, H5 | 5 |
| s16 | Hôm nay, Nam nghỉ. | H1, H4 | 4 |
| s17 | Sinh viên này mượn một cuốn sách. | H2, H3 | 6 |
| s18 | An tìm ba quyển sách cũ. | H2, H3 | 6 |
| s19 | Tuần trước, Minh trả tạp chí. | H2, H4 | 5 |
| s20 | Nam không mượn tờ báo. | H2, H3, H5 | 5 |

---

## 4 Quy ước cây cú pháp

Cây là một term Prolog: các functor là nhãn phạm trù (chữ thường), các lá là atom token. Cây chỉ chứa các thành phần thực sự xuất hiện (không dùng phần giữ chỗ `none`).

### Nhãn phạm trù

| Nhãn | Phạm trù | Nhãn | Phạm trù |
| :--- | :--- | :--- | :--- |
| `s` | câu | `pn` | danh từ riêng, đại từ |
| `np` | cụm danh từ (NP) | `n` | danh từ chỉ người, vật, nơi chốn; danh từ xưng hô |
| `vp` | cụm động từ (VP) | `un` | danh từ chỉ đơn vị |
| `pp` | cụm giới từ (PP) | `v` | động từ |
| `advp` | cụm phó từ (ADVP) | `adv` | phó từ |
| `advp_time` | trạng ngữ chỉ thời gian | `neg` | phủ định |
| `adjp` | cụm tính từ (AdjP) | `adj` | tính từ |
| `det` | định từ | `cd` | số từ |
| `dem` | chỉ định từ | `p` | giới từ |

### Dạng cây

Trong bảng dưới, chữ in hoa là biến đại diện, không phải nhãn: một chữ cái (`W`, `T`, `V`, `A`, `N`, `U`, `D`, `C`, `X`, `P`) đại diện cho một token; `NP`, `VP`, `PP`, `ADJP`, `DEM` đại diện cho một cây con; phần trong ngoặc vuông `[...]` có thể vắng mặt.

| Cấu trúc | Dạng cây |
| :--- | :--- |
| Câu | `s(NP, VP)` |
| Trạng ngữ thời gian đầu câu | `s(advp_time(T), ',', NP, VP)`: trạng ngữ, dấu phẩy, NP và VP là bốn con cùng cấp của `s`. |
| Cụm giới từ chỉ nơi chốn | `pp(p(P), NP)`. Cụm này là con cuối của `vp` hoặc con cuối của `s`; vì vậy câu có cụm nơi chốn ở cuối luôn có *hai* cây chuẩn (ví dụ `s09`–`s12`). |
| Cụm động từ | `vp([ADVP], [neg(W)], v(V), [bổ ngữ], [PP])`: các con nằm phẳng trong `vp`. |
| Phó từ trước động từ | `advp(adv(A))` cho *đang*, *đã*; cũng dùng cho *rất* đứng trước *thích* (`s06`). |
| Phủ định | `neg(W)`, đứng ngay trước `v(V)` trong `vp`: `vp(neg('không'), v('đọc'), ...)`. |
| Bổ ngữ của động từ | Ngoại động từ: một `NP`. Động từ *thích* (lớp `vp_complement_verb`): một `VP` không có phó từ, `vp(v(V))` hoặc `vp(v(V), NP)`. |
| Danh từ riêng, đại từ | `np(pn(W))` |
| Danh từ không có danh từ chỉ đơn vị | `np(n(N), [ADJP], [DEM])`: `np(n('sách'))`, `np(n('sách'), adjp(adj('cũ')))`, `np(n('sinh viên'), dem('này'))`. |
| Danh từ chỉ đơn vị + danh từ | Không có bổ ngữ: `np(un(U), n(N))`. Có cụm tính từ hoặc chỉ định từ: lồng vào NP ngoài, `np(np(un(U), n(N)), [ADJP], [DEM])`. Cặp `U`–`N` phải có trong `unit_for/2`. |
| Cụm tính từ | `adjp(adj(A))` hoặc `adjp(adv('rất'), adj(A))`; luôn đứng trước chỉ định từ nếu có cả hai. |
| Định từ | `np(det(D), NP)`: `np(det('các'), np(n('sinh viên')))`. |
| Số từ | `np(det(cd(C)), NP)`: `np(det(cd('một')), np(un('cuốn'), n('sách')))`. |
| Danh từ xưng hô | `np(n(T), NP)`: `np(n('anh'), np(n('sinh viên'), dem('đó')))`. |

### Ví dụ

**s01** *Lan đang mỉm cười.*

```prolog
s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))
```

**s07** *Nam đang đọc một cuốn sách rất hay.*

```prolog
s(np(pn('nam')),
  vp(advp(adv('đang')),
     v('đọc'),
     np(det(cd('một')),
        np(np(un('cuốn'), n('sách')),
           adjp(adv('rất'), adj('hay'))))))
```

Sơ đồ cây cú pháp của **s07**:

```text
             s
          /     \
        np       vp
        |      /  |   \
        pn  advp  v    np
        |    |    |   /   \
       nam  adv  đọc det   np
             |        |   /    \
            đang     cd  np    adjp
                      |  / \   /  \
                     một un n adv adj
                         |  |  |   |
                       cuốn sách rất hay
```

**s06** *Anh sinh viên đó rất thích đọc sách.*

```prolog
s(np(n('anh'), np(n('sinh viên'), dem('đó'))),
  vp(advp(adv('rất')), v('thích'), vp(v('đọc'), np(n('sách')))))
```

**s11** *Hoa đang học ở nhà.* Hai cây chuẩn:

```prolog
s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà')))))
s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))
```
