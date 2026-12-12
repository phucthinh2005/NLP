# Bộ phân tích cú pháp DCG cho tiếng Việt

**Báo cáo đồ án**

| Học phần | Lớp | Học kỳ / Năm học |
| :--- | :--- | :--- |
| Ngôn ngữ học máy tính | [Mã lớp, ví dụ: DCT123C1] | HK1 / 2026–2027 |

**Thành viên**
1. [Họ và tên] — [MSSV]
2. [Họ và tên] — [MSSV] *(xóa dòng này nếu làm cá nhân)*

**Môi trường:** SWI-Prolog 11.0.1 (x64-win64)

---

## Tóm tắt

Đồ án xây dựng bộ phân tích cú pháp câu đơn tiếng Việt dựa trên Văn phạm mệnh đề xác định (Definite Clause Grammar – DCG) trong SWI-Prolog cho năm nhóm hiện tượng ngữ pháp H1–H5 (nội động từ, ngoại động từ và động từ nhận bổ ngữ cụm động từ, cụm danh từ mở rộng, trạng ngữ thời gian đầu câu cùng cụm giới từ chỉ nơi chốn, và phủ định trước động từ) trên bộ từ vựng cố định gồm 60 mục từ. Dựa trên quy ước cây cú pháp của đề bài, nhóm thiết kế văn phạm phi ngữ cảnh (CFG) tổng quát gồm 56 luật (44 luật cấu trúc và 12 luật từ vựng), sau đó phân tầng cụm danh từ để khử đệ quy trái và chuyển sang văn phạm DCG kết hợp các tham số phụ mang thông tin cú pháp (khung động từ `Subcat`, phân lớp danh từ `Class`, ràng buộc loại từ `unit_for/2`, và phân loại phó từ `Type`). Nhóm đồng thời xây dựng mới 18 câu phái sinh thuộc 6 phép biến đổi trong `derived.pl` và 13 ca kiểm thử chuyên biệt (gồm 3 câu mơ hồ và 5 cặp chuỗi bị bác bỏ – câu đối chứng) trong `tests.pl`. Kết quả thực nghiệm đạt tuyệt đối trên cả ba tập dữ liệu: **20/20** câu hạt giống, **18/18** câu phái sinh và **13/13** ca kiểm thử của nhóm đều khớp hoàn toàn với tập cây chuẩn (`thiếu = 0`, `thừa = 0`, không có mơ hồ giả).

---

## 1 Giới thiệu

Mục tiêu của đồ án là thiết kế một văn phạm hình thức chính xác, tổng quát cho một tập con câu tiếng Việt, hiện thực hóa dưới dạng các luật DCG trong ngôn ngữ lập trình logic Prolog để vừa kiểm tra tính đúng ngữ pháp của chuỗi token đầu vào, vừa dựng toàn bộ cây cú pháp chuẩn tương ứng.

**Phạm vi tiếng Việt được xử lý (H1–H5):**
- **H1 (Nội động từ):** Câu có vị ngữ là nội động từ (*mỉm cười*, *nghỉ*, *học*, *làm việc*), có thể đi kèm phó từ thời/thể.
- **H2 (Động từ có bổ ngữ):** Ngoại động từ nhận tân ngữ là cụm danh từ (*đọc sách*, *làm bài*, *mượn hai cuốn sách mới*) và động từ *thích* (`vp_complement_verb`) nhận bổ ngữ là một cụm động từ trần không có phó từ (*rất thích đọc sách*).
- **H3 (Cụm danh từ mở rộng):** Cụm danh từ phát triển đầy đủ các thành phần định từ (*các*, *những*, *mỗi*), số từ (*một*, *hai*, *ba*), danh từ chỉ đơn vị (*cuốn*, *quyển*, *tờ* tuân theo cặp hợp lệ trong `unit_for/2`), cụm tính từ (*mới*, *cũ*, *rất hay*), chỉ định từ (*này*, *đó*), và danh từ xưng hô (*anh* đứng trước cụm danh từ chỉ người).
- **H4 (Trạng ngữ thời gian và cụm giới từ nơi chốn):** Trạng ngữ chỉ thời gian đặt ở đầu câu ngăn cách bởi dấu phẩy (*Hôm nay, ...*; *Sáng nay, ...*); cụm giới từ chỉ nơi chốn ở cuối câu (*ở nhà*, *ở thư viện*, *trong lớp*) có thể gắn vào cụm động từ (`VP`) hoặc gắn vào câu (`S`).
- **H5 (Phủ định):** Từ phủ định (*không*, *chưa*) đứng trực tiếp trước động từ chính trong cụm động từ.

**Các hiện tượng nằm ngoài phạm vi xử lý:**
- Câu ghép đẳng lập, câu phức có mệnh đề phụ hoặc mệnh đề quan hệ (*mà*, *khi*, *vì... nên...*).
- Câu nghi vấn, câu cầu khiến, câu cảm thán, câu bị động (*bị*, *được*) và câu có vị ngữ là cụm tính từ/danh từ không dùng động từ (ví dụ: *Cuốn sách này rất hay*).
- Trạng ngữ thời gian đứng giữa hoặc cuối câu; câu có nhiều cụm giới từ nối tiếp nhau; cụm giới từ bổ nghĩa trực tiếp bên trong cụm danh từ (`NP`).
- Hiện tượng tỉnh lược chủ ngữ, đảo ngữ, hoặc các câu chứa từ nằm ngoài từ vựng cố định `lexicon.pl`.

---

## 2 Văn phạm

### 2.1 Dữ liệu và biểu diễn

Hệ thống sử dụng hai tệp dữ liệu gốc cố định không chỉnh sửa là `lexicon.pl` và `corpus_seed.pl`, tuân thủ đầy đủ quy ước biểu diễn trong `conventions.pdf`.

#### Từ vựng cố định (`lexicon.pl`)

Tệp `lexicon.pl` là module Prolog xuất hai vị từ `entry/2` và `unit_for/2`:
- **Vị từ `entry(Tu, Lop)`:** Gồm **62 mệnh đề** biểu diễn **60 mục từ** cố định được phân vào **19 lớp từ**. Hầu hết các mục từ chỉ thuộc một lớp duy nhất; riêng hai động từ đa lớp được khai báo ở hai mệnh đề là `'học'` (vừa thuộc `intransitive` trong *học ở nhà*, vừa thuộc `transitive` trong *học bài*) và `'thích'` (vừa thuộc `transitive` trong *rất thích sách*, vừa thuộc `vp_complement_verb` trong *rất thích đọc sách*). Toàn bộ các lớp từ, nhãn nút trên cây cú pháp và danh mục từ vựng cụ thể bao gồm:

| Lớp từ (`entry/2`) | Nhãn cây | Mô tả vai trò ngữ pháp | Các mục từ trong `lexicon.pl` |
| :--- | :--- | :--- | :--- |
| `proper_name` | `pn` | Danh từ riêng chỉ tên người | `'lan'`, `'minh'`, `'hoa'`, `'nam'`, `'an'` |
| `pronoun` | `pn` | Đại từ nhân xưng (mang nhãn `pn` theo quy ước) | `'anh ấy'` |
| `person_noun` | `n` | Danh từ chung chỉ người | `'sinh viên'`, `'giảng viên'`, `'thủ thư'` |
| `object_noun` | `n` | Danh từ chung chỉ sự vật | `'sách'`, `'báo'`, `'tạp chí'`, `'máy tính'`, `'bài'` |
| `place_noun` | `n` | Danh từ chỉ nơi chốn, địa điểm | `'thư viện'`, `'nhà'`, `'lớp'` |
| `title_noun` | `n` | Danh từ xưng hô đứng trước cụm danh từ chỉ người | `'anh'` |
| `unit_noun` | `un` | Danh từ chỉ đơn vị (loại từ) | `'cuốn'`, `'quyển'`, `'tờ'`, `'cái'`, `'con'` |
| `intransitive` | `v` | Nội động từ (không nhận tân ngữ) | `'mỉm cười'`, `'học'`, `'làm việc'`, `'nghỉ'` |
| `transitive` | `v` | Ngoại động từ (nhận tân ngữ là cụm danh từ) | `'đọc'`, `'mượn'`, `'trả'`, `'tìm'`, `'xem'`, `'nộp'`, `'thích'`, `'làm'`, `'học'` |
| `vp_complement_verb` | `v` | Động từ nhận bổ ngữ là cụm động từ trần | `'thích'` |
| `aspect_adverb` | `adv` | Phó từ chỉ thời – thể đứng trước động từ trong `advp` | `'đang'`, `'đã'` |
| `degree_adverb` | `adv` | Phó từ chỉ mức độ trong `adjp` hoặc trước `'thích'` | `'rất'` |
| `negation` | `neg` | Từ phủ định đứng ngay trước động từ chính | `'không'`, `'chưa'` |
| `adjective` | `adj` | Tính từ miêu tả đặc điểm trong `adjp` | `'mới'`, `'cũ'`, `'hay'`, `'khó'` |
| `determiner` | `det` | Định từ chỉ số lượng tổng thể/phân phối | `'các'`, `'những'`, `'mỗi'` |
| `cardinal` | `cd` | Số từ định lượng, bọc trong `det(cd(...))` | `'một'`, `'hai'`, `'ba'` |
| `demonstrative` | `dem` | Chỉ định từ đứng cuối cụm danh từ cơ sở | `'này'`, `'đó'` |
| `preposition` | `p` | Giới từ mở đầu cụm giới từ chỉ nơi chốn | `'ở'`, `'trong'`, `'tại'` |
| `time_adverb` | `advp_time` | Trạng ngữ chỉ thời gian đứng ở đầu câu | `'hôm qua'`, `'hôm nay'`, `'sáng nay'`, `'tuần trước'`, `'tối qua'` |

- **Vị từ `unit_for(U, N)`:** Gồm **4 mệnh đề** quy định chặt chẽ các cặp danh từ chỉ đơn vị – danh từ trung tâm hợp lệ được phép kết hợp với nhau trong cụm danh từ: `unit_for('cuốn', 'sách')` (*cuốn sách*), `unit_for('cuốn', 'tạp chí')` (*cuốn tạp chí*), `unit_for('quyển', 'sách')` (*quyển sách*), và `unit_for('tờ', 'báo')` (*tờ báo*). Các loại từ `'cái'`, `'con'` tuy có trong `entry/2` nhưng không có cặp hợp lệ nào trong `unit_for/2`.

#### Ngữ liệu 20 câu hạt giống (`corpus_seed.pl`) và phân bố theo H1–H5

Tệp `corpus_seed.pl` là module Prolog xuất hai vị từ `seed(Id, HienTuong, Tokens, CayChinh)` và `seed_alternative(Id, Cay)`. Tập dữ liệu gồm toàn bộ **20 câu hạt giống** (kèm 4 cây chuẩn thay thế trong `seed_alternative/2` dành cho 4 câu có cụm giới từ chỉ nơi chốn ở cuối câu, mỗi câu này có 2 cây chuẩn do mơ hồ gắn `PP` vào `VP` hoặc vào `S`):

| Mã câu | Câu hạt giống | Hiện tượng | Số token | Số cây chuẩn |
| :--- | :--- | :--- | ---: | ---: |
| `s01` | *Lan đang mỉm cười.* | H1 | 3 | 1 |
| `s02` | *Các sinh viên đang làm bài.* | H2, H3 | 5 | 1 |
| `s03` | *Lan đang đọc sách.* | H2 | 4 | 1 |
| `s04` | *Minh mượn hai cuốn sách mới.* | H2, H3 | 6 | 1 |
| `s05` | *Hoa đã trả sách.* | H2 | 4 | 1 |
| `s06` | *Anh sinh viên đó rất thích đọc sách.* | H2, H3 | 7 | 1 |
| `s07` | *Nam đang đọc một cuốn sách rất hay.* | H2, H3 | 8 | 1 |
| `s08` | *Anh ấy đang tìm một cuốn tạp chí cũ.* | H2, H3 | 7 | 1 |
| `s09` | *Sáng nay, Nam học bài ở thư viện.* | H2, H4 | 7 | 2 |
| `s10` | *Hôm qua, Minh mượn sách ở thư viện.* | H2, H4 | 7 | 2 |
| `s11` | *Hoa đang học ở nhà.* | H1, H4 | 5 | 2 |
| `s12` | *Các sinh viên đang đọc sách trong thư viện.* | H2, H3, H4 | 7 | 2 |
| `s13` | *Lan không đọc sách.* | H2, H5 | 4 | 1 |
| `s14` | *Minh chưa trả sách.* | H2, H5 | 4 | 1 |
| `s15` | *Sinh viên này không nộp bài.* | H2, H3, H5 | 5 | 1 |
| `s16` | *Hôm nay, Nam nghỉ.* | H1, H4 | 4 | 1 |
| `s17` | *Sinh viên này mượn một cuốn sách.* | H2, H3 | 6 | 1 |
| `s18` | *An tìm ba quyển sách cũ.* | H2, H3 | 6 | 1 |
| `s19` | *Tuần trước, Minh trả tạp chí.* | H2, H4 | 5 | 1 |
| `s20` | *Nam không mượn tờ báo.* | H2, H3, H5 | 5 | 1 |

Một câu hạt giống có thể mang đồng thời nhiều nhãn hiện tượng ngữ pháp. Phân bố chi tiết của 20 câu hạt giống trên năm nhóm hiện tượng **H1–H5** như sau:

- **H1 — Nội động từ (gồm 3 câu):** Biểu diễn câu có động từ chính là nội động từ không nhận tân ngữ, có thể đi kèm phó từ thời – thể, trạng ngữ thời gian đầu câu hoặc cụm giới từ nơi chốn cuối câu:
  - *Lan đang mỉm cười.* (`s01`)
  - *Hoa đang học ở nhà.* (`s11`)
  - *Hôm nay, Nam nghỉ.* (`s16`)

- **H2 — Động từ có bổ ngữ (gồm 17 câu):** Biểu diễn câu có ngoại động từ nhận tân ngữ là một cụm danh từ (đơn giản hoặc mở rộng), hoặc động từ `'thích'` nhận bổ ngữ là một cụm động từ trần không có phó từ:
  - *Các sinh viên đang làm bài.* (`s02`)
  - *Lan đang đọc sách.* (`s03`)
  - *Minh mượn hai cuốn sách mới.* (`s04`)
  - *Hoa đã trả sách.* (`s05`)
  - *Anh sinh viên đó rất thích đọc sách.* (`s06`)
  - *Nam đang đọc một cuốn sách rất hay.* (`s07`)
  - *Anh ấy đang tìm một cuốn tạp chí cũ.* (`s08`)
  - *Sáng nay, Nam học bài ở thư viện.* (`s09`)
  - *Hôm qua, Minh mượn sách ở thư viện.* (`s10`)
  - *Các sinh viên đang đọc sách trong thư viện.* (`s12`)
  - *Lan không đọc sách.* (`s13`)
  - *Minh chưa trả sách.* (`s14`)
  - *Sinh viên này không nộp bài.* (`s15`)
  - *Sinh viên này mượn một cuốn sách.* (`s17`)
  - *An tìm ba quyển sách cũ.* (`s18`)
  - *Tuần trước, Minh trả tạp chí.* (`s19`)
  - *Nam không mượn tờ báo.* (`s20`)

- **H3 — Cụm danh từ mở rộng (gồm 10 câu):** Biểu diễn các cấu trúc phát triển của cụm danh từ ở vị trí chủ ngữ hoặc tân ngữ với định từ, số từ, cặp danh từ chỉ đơn vị – danh từ, cụm tính từ, chỉ định từ và danh từ xưng hô:
  - *Các sinh viên đang làm bài.* (`s02`)
  - *Minh mượn hai cuốn sách mới.* (`s04`)
  - *Anh sinh viên đó rất thích đọc sách.* (`s06`)
  - *Nam đang đọc một cuốn sách rất hay.* (`s07`)
  - *Anh ấy đang tìm một cuốn tạp chí cũ.* (`s08`)
  - *Các sinh viên đang đọc sách trong thư viện.* (`s12`)
  - *Sinh viên này không nộp bài.* (`s15`)
  - *Sinh viên này mượn một cuốn sách.* (`s17`)
  - *An tìm ba quyển sách cũ.* (`s18`)
  - *Nam không mượn tờ báo.* (`s20`)

- **H4 — Trạng ngữ chỉ thời gian đầu câu và cụm giới từ chỉ nơi chốn (gồm 6 câu):** Biểu diễn câu có trạng ngữ thời gian ngăn cách bởi dấu phẩy ở đầu câu, câu có cụm giới từ chỉ nơi chốn ở cuối câu, hoặc kết hợp đồng thời cả hai thành phần:
  - *Sáng nay, Nam học bài ở thư viện.* (`s09`)
  - *Hôm qua, Minh mượn sách ở thư viện.* (`s10`)
  - *Hoa đang học ở nhà.* (`s11`)
  - *Các sinh viên đang đọc sách trong thư viện.* (`s12`)
  - *Hôm nay, Nam nghỉ.* (`s16`)
  - *Tuần trước, Minh trả tạp chí.* (`s19`)

- **H5 — Phủ định trước động từ (gồm 4 câu):** Biểu diễn câu phủ định dùng `'không'` hoặc `'chưa'` đặt trực tiếp ngay trước động từ chính trong cụm động từ:
  - *Lan không đọc sách.* (`s13`)
  - *Minh chưa trả sách.* (`s14`)
  - *Sinh viên này không nộp bài.* (`s15`)
  - *Nam không mượn tờ báo.* (`s20`)

#### Quy ước biểu diễn token và cây cú pháp

- **Biểu diễn danh sách token:** Mỗi câu được mã hóa UTF-8 (chuẩn Unicode NFC), viết thường toàn bộ và chuyển thành một danh sách các atom Prolog. Mục từ nhiều tiếng có sẵn trong từ vựng được giữ nguyên thành một atom duy nhất có dấu cách đặt trong cặp nháy đơn (như `'sinh viên'`, `'mỉm cười'`, `'sáng nay'`); các tổ hợp không phải một mục từ đơn lẻ được tách thành nhiều token (như `'học'`, `'bài'`). Dấu phẩy ngay sau trạng ngữ thời gian đầu câu được tách thành token riêng `','`, còn dấu chấm kết thúc câu được lược bỏ.
- **Biểu diễn cây cú pháp:** Cây cú pháp là một term Prolog có functor chữ thường ứng với nhãn phạm trù (`s`, `np`, `vp`, `pp`, `advp`, `advp_time`, `adjp`, `det`, `cd`, `un`, `n`, `pn`, `v`, `adv`, `neg`, `adj`, `dem`, `p`) và các nút lá là các atom token theo đúng thứ tự chuỗi lá từ trái sang phải; cây chỉ ghi nhận các thành phần thực sự xuất hiện (không dùng nút giữ chỗ rỗng).

Ví dụ biểu diễn câu hạt giống *Nam đang đọc một cuốn sách rất hay.* theo đúng quy ước trong `conventions.pdf`:

```text
Câu:    Nam đang đọc một cuốn sách rất hay.
Token:  ['nam', 'đang', 'đọc', 'một', 'cuốn', 'sách', 'rất', 'hay']
Cây:    s(np(pn('nam')), vp(advp(adv('đang')), v('đọc'), np(det(cd('một')), np(np(un('cuốn'), n('sách')), adjp(adv('rất'), adj('hay'))))))
```

---

### 2.2 Văn phạm CFG

Toàn bộ văn phạm phi ngữ cảnh (CFG) với ký hiệu khởi đầu `S` bao phủ trọn vẹn H1–H5 gồm **56 luật**: 44 luật cấu trúc cụm từ (STT 1–44) và 12 luật từ vựng ánh xạ vào các lớp của `entry/2` trong `lexicon.pl` (STT 45–56, trong đó tên lớp ở vế phải đại diện cho các mục từ thuộc lớp tương ứng).

| STT | Luật CFG | Ví dụ cụm từ |
| :--- | :--- | :--- |
| 1 | `S → NP VP` | *Lan đang mỉm cười* |
| 2 | `S → NP VP PP` | *Hoa đang học ở nhà* |
| 3 | `S → ADVP_TIME ',' NP VP` | *Hôm nay, Nam nghỉ* |
| 4 | `S → ADVP_TIME ',' NP VP PP` | *Sáng nay, Nam học bài ở thư viện* |
| 5 | `NP → PN` | *Lan*, *anh ấy* |
| 6 | `NP → N` | *sách* |
| 7 | `NP → N ADJP` | *sách mới* |
| 8 | `NP → N DEM` | *sinh viên này* |
| 9 | `NP → N ADJP DEM` | *sách cũ này* |
| 10 | `NP → UN N` | *tờ báo* |
| 11 | `NP → NP ADJP` | *cuốn sách mới* |
| 12 | `NP → NP DEM` | *tờ báo này* |
| 13 | `NP → NP ADJP DEM` | *cuốn sách mới này* |
| 14 | `NP → DET NP` | *các sinh viên*, *một cuốn sách* |
| 15 | `NP → N NP` | *anh sinh viên đó* |
| 16 | `DET → CD` | *hai* |
| 17 | `ADJP → ADJ` | *mới* |
| 18 | `ADJP → ADV ADJ` | *rất hay* |
| 19 | `VP → V` | *nghỉ* |
| 20 | `VP → V NP` | *trả tạp chí* |
| 21 | `VP → V VP` | *thích đọc sách* |
| 22 | `VP → V PP` | *nghỉ ở nhà* |
| 23 | `VP → V NP PP` | *học bài ở thư viện* |
| 24 | `VP → V VP PP` | *thích đọc sách ở thư viện* |
| 25 | `VP → ADVP V` | *đang mỉm cười* |
| 26 | `VP → ADVP V NP` | *đang đọc sách* |
| 27 | `VP → ADVP V VP` | *rất thích đọc sách* |
| 28 | `VP → ADVP V PP` | *đang học ở nhà* |
| 29 | `VP → ADVP V NP PP` | *đang đọc sách trong thư viện* |
| 30 | `VP → ADVP V VP PP` | *rất thích đọc sách ở thư viện* |
| 31 | `VP → NEG V` | *không nghỉ* |
| 32 | `VP → NEG V NP` | *không đọc sách* |
| 33 | `VP → NEG V VP` | *không thích đọc sách* |
| 34 | `VP → NEG V PP` | *không học ở nhà* |
| 35 | `VP → NEG V NP PP` | *không đọc sách ở thư viện* |
| 36 | `VP → NEG V VP PP` | *không thích đọc sách ở thư viện* |
| 37 | `VP → ADVP NEG V` | *đang không làm việc* |
| 38 | `VP → ADVP NEG V NP` | *đã chưa đọc sách* |
| 39 | `VP → ADVP NEG V VP` | *rất không thích đọc sách* |
| 40 | `VP → ADVP NEG V PP` | *đang không học ở nhà* |
| 41 | `VP → ADVP NEG V NP PP` | *đã không đọc sách ở nhà* |
| 42 | `VP → ADVP NEG V VP PP` | *rất không thích đọc sách ở thư viện* |
| 43 | `ADVP → ADV` | *đang* |
| 44 | `PP → P NP` | *ở thư viện* |
| 45 | `PN → proper_name \| pronoun` | *Lan*, *anh ấy* |
| 46 | `N → person_noun \| object_noun \| place_noun \| title_noun` | *sinh viên*, *sách*, *thư viện*, *anh* |
| 47 | `UN → unit_noun` | *cuốn*, *quyển*, *tờ* |
| 48 | `V → intransitive \| transitive \| vp_complement_verb` | *mỉm cười*, *đọc*, *thích* |
| 49 | `ADV → aspect_adverb \| degree_adverb` | *đang*, *đã*, *rất* |
| 50 | `NEG → negation` | *không*, *chưa* |
| 51 | `ADJ → adjective` | *mới*, *hay*, *cũ* |
| 52 | `DET → determiner` | *các*, *những*, *mỗi* |
| 53 | `CD → cardinal` | *hai*, *một*, *ba* |
| 54 | `DEM → demonstrative` | *đó*, *này* |
| 55 | `P → preposition` | *ở*, *trong*, *tại* |
| 56 | `ADVP_TIME → time_adverb` | *sáng nay*, *hôm qua*, *hôm nay* |

**Phân tích các luật gây mơ hồ và luật đệ quy trái:**
- **Luật gây mơ hồ:**
  - *Mơ hồ cấu trúc gắn cụm giới từ (`PP`-attachment — mơ hồ tự nhiên đúng ngữ pháp):* Sự tồn tại song song của nhóm luật gắn `PP` vào cuối `VP` (luật **22–24, 28–30, 34–36, 40–42**) và nhóm luật gắn `PP` vào cuối `S` (luật **2, 4**) làm cho mọi câu kết thúc bằng cụm giới từ nơi chốn đều có 2 cách phân tích. Ví dụ câu `s11` (*Hoa đang học ở nhà*) có hai cây chuẩn:
    1. `s(np(pn('hoa')), vp(advp(adv('đang')), v('học'), pp(p('ở'), np(n('nhà')))))` (`PP` gắn vào `VP` theo luật **1 + 28**, bổ nghĩa cho hành động *học*).
    2. `s(np(pn('hoa')), vp(advp(adv('đang')), v('học')), pp(p('ở'), np(n('nhà'))))` (`PP` gắn vào `S` theo luật **2 + 25**, bổ nghĩa nơi chốn cho toàn câu).
  - *Mơ hồ sinh quá mức của CFG thuần:* Khi mọi nút cụm danh từ dùng chung một ký hiệu `NP`, cụm *sách mới* vừa suy dẫn được từ luật **7** (`NP → N ADJP`) vừa suy dẫn được qua luật **6 + 11** (`NP → N` rồi `NP → NP ADJP`); tương tự ở luật `VP → ... V VP`, nếu `VP` con không bị giới hạn thì `PP` cuối câu có thể gắn thêm vào `VP` con tạo cây thứ ba. Các mơ hồ không mong muốn này được loại bỏ hoàn toàn khi phân tầng ký hiệu không kết thúc ở Mục 2.3.
- **Luật đệ quy trái:**
  - Ba luật **11** (`NP → NP ADJP`), **12** (`NP → NP DEM`) và **13** (`NP → NP ADJP DEM`) có dạng `NP → NP ...` là **đệ quy trái trực tiếp** (do quy ước cây cú pháp lồng `np(np(un(U), n(N)), ...)` khi cụm loại từ có tính từ hoặc chỉ định từ theo sau).

---

### 2.3 Chuyển CFG thành DCG

**Cách viết lại các luật đệ quy trái:**
Bộ suy diễn DCG của SWI-Prolog chứng minh theo chiến lược tìm kiếm sâu từ trái sang phải, nên nếu giữ nguyên luật dạng `np(...) --> np(...), ...` chương trình sẽ rơi vào vòng lặp vô hạn. Để khử triệt để đệ quy trái mà vẫn dựng chính xác functor `np(...)` theo quy ước, ký hiệu `NP` được phân tầng thành 3 mức không chu trình:
1. `np_unit//2`: chỉ ghép cặp danh từ chỉ đơn vị và danh từ (`UN N`) thỏa mãn `unit_for/2`, tạo cây `np(un(U), n(N))`.
2. `np_base//2`: nhận danh từ thường kèm bổ nghĩa tùy chọn (`N [ADJP] [DEM]`), hoặc nhận `np_unit//2` kèm `ADJP`/`DEM` để tạo cây lồng `np(np(un(U), n(N)), ...)`.
3. `np//2`: tầng cao nhất nhận đại từ/danh từ riêng (`PN`), hoặc `np_base//2`, hoặc định từ/số từ (`DET + np_base`), hoặc danh từ xưng hô (`N(title_noun) + np_base(person_noun)`).

Đồng thời, bổ ngữ cụm động từ đứng sau động từ *thích* (`vp_complement_verb`) được tách thành vị từ `vp_bare//1` chỉ nhận động từ trần (`v(V)` hoặc `v(V), NP`), đúng theo quy ước Mục 4 của `conventions.pdf`.

**Bảng đối chiếu từng luật CFG và luật DCG trong `grammar.pl`:**

| STT | Luật CFG | Luật DCG trong `grammar.pl` |
| :--- | :--- | :--- |
| 1 | `S → NP VP` | `s(s(NP, VP)) --> np(NP, _), vp(VP).` |
| 2 | `S → NP VP PP` | `s(s(NP, VP, PP)) --> np(NP, _), vp(VP), pp(PP).` |
| 3 | `S → ADVP_TIME ',' NP VP` | `s(s(T, ',', NP, VP)) --> advp_time(T), [','], np(NP, _), vp(VP).` |
| 4 | `S → ADVP_TIME ',' NP VP PP` | `s(s(T, ',', NP, VP, PP)) --> advp_time(T), [','], np(NP, _), vp(VP), pp(PP).` |
| 5 | `NP → PN` | `np(np(PN), pn) --> pn(PN).` |
| 6 | `NP → N` *(qua `np_base`)* | `np(NP, Class) --> np_base(NP, Class).`<br>`np_base(np(N), Class) --> n(N, Class), { Class \= title_noun }.` |
| 7 | `NP → N ADJP` | `np_base(np(N, ADJP), Class) --> n(N, Class), { Class \= title_noun }, adjp(ADJP).` |
| 8 | `NP → N DEM` | `np_base(np(N, DEM), Class) --> n(N, Class), { Class \= title_noun }, dem(DEM).` |
| 9 | `NP → N ADJP DEM` | `np_base(np(N, ADJP, DEM), Class) --> n(N, Class), { Class \= title_noun }, adjp(ADJP), dem(DEM).` |
| 10 | `NP → UN N` *(qua `np_unit`)* | `np_unit(np(un(U), n(N)), Class) --> un(un(U)), n(n(N), Class), { unit_for(U, N) }.`<br>`np_base(NP, Class) --> np_unit(NP, Class).` |
| 11 | `NP → NP ADJP` *(viết lại)* | `np_base(np(UnitNP, ADJP), Class) --> np_unit(UnitNP, Class), adjp(ADJP).` |
| 12 | `NP → NP DEM` *(viết lại)* | `np_base(np(UnitNP, DEM), Class) --> np_unit(UnitNP, Class), dem(DEM).` |
| 13 | `NP → NP ADJP DEM` *(viết lại)* | `np_base(np(UnitNP, ADJP, DEM), Class) --> np_unit(UnitNP, Class), adjp(ADJP), dem(DEM).` |
| 14 | `NP → DET NP` | `np(np(DET, NP), Class) --> det(DET), np_base(NP, Class).` |
| 15 | `NP → N NP` *(xưng hô)* | `np(np(N, NP), person_noun) --> n(N, title_noun), np_base(NP, person_noun).` |
| 16 | `DET → CD` | `det(det(CD)) --> cd(CD).` |
| 17 | `ADJP → ADJ` | `adjp(adjp(ADJ)) --> adj(ADJ).` |
| 18 | `ADJP → ADV ADJ` | `adjp(adjp(ADV, ADJ)) --> adv(ADV, degree_adverb), adj(ADJ).` |
| 19 | `VP → V` | `vp(vp(V)) --> v(V, intransitive).`<br>`vp_bare(vp(V)) --> v(V, intransitive).` |
| 20 | `VP → V NP` | `vp(vp(V, NP)) --> v(V, transitive), np(NP, _).`<br>`vp_bare(vp(V, NP)) --> v(V, transitive), np(NP, _).` |
| 21 | `VP → V VP` | `vp(vp(V, VPc)) --> v(V, vp_complement_verb), vp_bare(VPc).` |
| 22 | `VP → V PP` | `vp(vp(V, PP)) --> v(V, intransitive), pp(PP).` |
| 23 | `VP → V NP PP` | `vp(vp(V, NP, PP)) --> v(V, transitive), np(NP, _), pp(PP).` |
| 24 | `VP → V VP PP` | `vp(vp(V, VPc, PP)) --> v(V, vp_complement_verb), vp_bare(VPc), pp(PP).` |
| 25 | `VP → ADVP V` | `vp(vp(ADVP, V)) --> advp(ADVP, aspect_adverb), v(V, intransitive).` |
| 26 | `VP → ADVP V NP` | `vp(vp(ADVP, V, NP)) --> advp(ADVP, Type), v(V, transitive), { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) }, np(NP, _).` |
| 27 | `VP → ADVP V VP` | `vp(vp(ADVP, V, VPc)) --> advp(ADVP, _), v(V, vp_complement_verb), vp_bare(VPc).` |
| 28 | `VP → ADVP V PP` | `vp(vp(ADVP, V, PP)) --> advp(ADVP, aspect_adverb), v(V, intransitive), pp(PP).` |
| 29 | `VP → ADVP V NP PP` | `vp(vp(ADVP, V, NP, PP)) --> advp(ADVP, Type), v(V, transitive), { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) }, np(NP, _), pp(PP).` |
| 30 | `VP → ADVP V VP PP` | `vp(vp(ADVP, V, VPc, PP)) --> advp(ADVP, _), v(V, vp_complement_verb), vp_bare(VPc), pp(PP).` |
| 31 | `VP → NEG V` | `vp(vp(NEG, V)) --> neg(NEG), v(V, intransitive).` |
| 32 | `VP → NEG V NP` | `vp(vp(NEG, V, NP)) --> neg(NEG), v(V, transitive), np(NP, _).` |
| 33 | `VP → NEG V VP` | `vp(vp(NEG, V, VPc)) --> neg(NEG), v(V, vp_complement_verb), vp_bare(VPc).` |
| 34 | `VP → NEG V PP` | `vp(vp(NEG, V, PP)) --> neg(NEG), v(V, intransitive), pp(PP).` |
| 35 | `VP → NEG V NP PP` | `vp(vp(NEG, V, NP, PP)) --> neg(NEG), v(V, transitive), np(NP, _), pp(PP).` |
| 36 | `VP → NEG V VP PP` | `vp(vp(NEG, V, VPc, PP)) --> neg(NEG), v(V, vp_complement_verb), vp_bare(VPc), pp(PP).` |
| 37 | `VP → ADVP NEG V` | `vp(vp(ADVP, NEG, V)) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive).` |
| 38 | `VP → ADVP NEG V NP` | `vp(vp(ADVP, NEG, V, NP)) --> advp(ADVP, Type), neg(NEG), v(V, transitive), { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) }, np(NP, _).` |
| 39 | `VP → ADVP NEG V VP` | `vp(vp(ADVP, NEG, V, VPc)) --> advp(ADVP, _), neg(NEG), v(V, vp_complement_verb), vp_bare(VPc).` |
| 40 | `VP → ADVP NEG V PP` | `vp(vp(ADVP, NEG, V, PP)) --> advp(ADVP, aspect_adverb), neg(NEG), v(V, intransitive), pp(PP).` |
| 41 | `VP → ADVP NEG V NP PP` | `vp(vp(ADVP, NEG, V, NP, PP)) --> advp(ADVP, Type), neg(NEG), v(V, transitive), { Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) }, np(NP, _), pp(PP).` |
| 42 | `VP → ADVP NEG V VP PP` | `vp(vp(ADVP, NEG, V, VPc, PP)) --> advp(ADVP, _), neg(NEG), v(V, vp_complement_verb), vp_bare(VPc), pp(PP).` |
| 43 | `ADVP → ADV` | `advp(advp(ADV), Type) --> adv(ADV, Type).` |
| 44 | `PP → P NP` | `pp(pp(P, NP)) --> p(P), np(NP, place_noun).` |
| 45 | `PN → proper_name \| pronoun` | `pn(pn(W)) --> [W], { entry(W, proper_name) ; entry(W, pronoun) }.` |
| 46 | `N → person_noun \| object_noun \| place_noun \| title_noun` | `n(n(W), Class) --> [W], { member(Class, [person_noun, object_noun, place_noun, title_noun]), entry(W, Class) }.` |
| 47 | `UN → unit_noun` | `un(un(W)) --> [W], { entry(W, unit_noun) }.` |
| 48 | `V → intransitive \| transitive \| vp_complement_verb` | `v(v(W), Subcat) --> [W], { member(Subcat, [intransitive, transitive, vp_complement_verb]), entry(W, Subcat) }.` |
| 49 | `ADV → aspect_adverb \| degree_adverb` | `adv(adv(W), Type) --> [W], { member(Type, [aspect_adverb, degree_adverb]), entry(W, Type) }.` |
| 50 | `NEG → negation` | `neg(neg(W)) --> [W], { entry(W, negation) }.` |
| 51 | `ADJ → adjective` | `adj(adj(W)) --> [W], { entry(W, adjective) }.` |
| 52 | `DET → determiner` | `det(det(W)) --> [W], { entry(W, determiner) }.` |
| 53 | `CD → cardinal` | `cd(cd(W)) --> [W], { entry(W, cardinal) }.` |
| 54 | `DEM → demonstrative` | `dem(dem(W)) --> [W], { entry(W, demonstrative) }.` |
| 55 | `P → preposition` | `p(p(W)) --> [W], { entry(W, preposition) }.` |
| 56 | `ADVP_TIME → time_adverb` | `advp_time(advp_time(W)) --> [W], { entry(W, time_adverb) }.` |

---

### 2.4 Tham số phụ mang thông tin cú pháp

Ngoài tham số đầu tiên chứa cây cú pháp, `grammar.pl` sử dụng ba tham số phụ mang thông tin cú pháp kết hợp với điều kiện từ vựng để loại bỏ các chuỗi sai ngữ pháp mà CFG ở Mục 2.2 vẫn chấp nhận:

1. **Tham số khung động từ `Subcat` trong `v(Tree, Subcat)`:**
   - **Thông tin được thêm và nơi hợp nhất:** Luật từ vựng **48** gắn `Subcat` với lớp khung động từ của token `W` trong `lexicon.pl` (`intransitive`, `transitive`, hoặc `vp_complement_verb`). Các luật cụm động từ `vp//1` (luật **19–42**) truyền hằng nguyên tử cụ thể vào vị trí `Subcat` của `v//2` để thực hiện phép hợp nhất (unification): luật không có tân ngữ ép `Subcat = intransitive`, luật có tân ngữ `NP` ép `Subcat = transitive`, luật có bổ ngữ `vp_bare` ép `Subcat = vp_complement_verb`.
   - **Chuỗi sai bị bác bỏ và câu đúng đối chứng:**
     - Chuỗi sai: `['lan', 'đang', 'làm việc', 'bài']` (*\*Lan đang làm việc bài*). Văn phạm CFG ở Mục 2.2 chấp nhận chuỗi này thông qua `VP → ADVP V NP` vì không phân biệt nội/ngoại động từ. Trên DCG, `'làm việc'` chỉ có `entry('làm việc', intransitive)` nên hợp nhất `intransitive = transitive` ở luật 26 thất bại, chuỗi bị bác bỏ (`Ts = []`).
     - Câu đúng đối chứng: `['lan', 'đang', 'làm', 'bài']` (*Lan đang làm bài*). Thay `'làm việc'` bằng ngoại động từ `'làm'` (`entry('làm', transitive)`), phép hợp nhất thành công và trả về đúng cây `s(np(pn('lan')), vp(advp(adv('đang')), v('làm'), np(n('bài'))))`.

2. **Tham số lớp danh từ `Class` trên `n//2`, `np_unit//2`, `np_base//2`, `np//2` và ràng buộc `unit_for/2`:**
   - **Thông tin được thêm và nơi hợp nhất:** Luật **46** lấy lớp danh từ (`person_noun`, `object_noun`, `place_noun`, `title_noun`) truyền từ lá `n//2` lên `np//2`. Tại luật cụm giới từ **44** (`pp(pp(P, NP)) --> p(P), np(NP, place_noun).`), `Class` bắt buộc hợp nhất với `place_noun`; tại luật danh từ xưng hô **15** (`np(np(N, NP), person_noun) --> n(N, title_noun), np_base(NP, person_noun).`), từ đứng trước hợp nhất với `title_noun` (*anh*) và cụm đi sau hợp nhất với `person_noun`. Ngoài ra tại luật **10**, cặp token `(U, N)` phải thỏa mãn `{ unit_for(U, N) }`.
   - **Chuỗi sai bị bác bỏ và câu đúng đối chứng:**
     - Chuỗi sai `['hoa', 'đang', 'học', 'ở', 'sách']` được CFG chấp nhận qua `PP → P NP`, nhưng bị DCG bác bỏ vì `'sách'` có `Class = object_noun` không hợp nhất được với `place_noun`; câu đối chứng `['hoa', 'đang', 'học', 'ở', 'lớp']` được chấp nhận (2 cây chuẩn).
     - Chuỗi sai `['nam', 'tìm', 'một', 'tờ', 'sách']` bị DCG bác bỏ do không có `unit_for('tờ', 'sách')`; câu đối chứng `['nam', 'tìm', 'một', 'tờ', 'báo']` được chấp nhận.

3. **Tham số loại phó từ `Type` trên `adv//2` và `advp//2`:**
   - Phân biệt `aspect_adverb` (*đang*, *đã*) với `degree_adverb` (*rất*). Luật **18** chỉ cho phép `degree_adverb` bổ nghĩa tính từ trong `adjp`, còn các luật **25, 26, 28, 29, 37, 38, 40, 41** chặn `degree_adverb` đứng trước động từ thường (bác bỏ `['minh', 'rất', 'đọc', 'sách']`, chỉ chấp nhận khi động từ là `'thích'` như câu đối chứng `['minh', 'rất', 'thích', 'sách']`).

---

## 3 Dữ liệu

### 3.1 Câu phái sinh

**Cách chọn câu gốc và viết cây chuẩn:**
Với mỗi phép biến đổi trong 6 phép (`subst`, `neg`, `time`, `loc`, `dem`, `adjp`), nhóm chọn 3 câu hạt giống khác nhau trong `corpus_seed.pl` thỏa mãn đầy đủ điều kiện áp dụng ở Mục 3.2 của yêu cầu đồ án (không dùng lại hai ví dụ mẫu `'s16_neg'` và `'s03_loc'`, chỉ dùng mục từ có trong `lexicon.pl`). Cây chuẩn của từng câu phái sinh được viết thủ công bằng cách áp dụng trực tiếp quy tắc biến đổi lên toàn bộ tập cây chuẩn của câu gốc, sau đó kiểm tra lại chuỗi lá (yield) khớp chính xác với danh sách token. Đặc biệt, nếu câu gốc vốn có 2 cây chuẩn (`s09`–`s12`) hoặc phép biến đổi là `loc` (thêm cụm giới từ nơi chốn cuối câu), bản ghi `derived/5` luôn ghi đầy đủ cả **2 cây chuẩn** vào danh sách `GoldTrees`.

**Ví dụ minh họa đầy đủ (bản ghi `'s09_neg'` — câu gốc có nhiều cây chuẩn):**
- **Câu gốc (`s09`):** *Sáng nay, Nam học bài ở thư viện.*
  - Token gốc: `['sáng nay', ',', 'nam', 'học', 'bài', 'ở', 'thư viện']`
  - Tập cây chuẩn gốc (2 cây):
    1. `s(advp_time('sáng nay'), ',', np(pn('nam')), vp(v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện')))))`
    2. `s(advp_time('sáng nay'), ',', np(pn('nam')), vp(v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))`
- **Phép biến đổi (`neg`):** Cụm động từ chính bắt đầu trực tiếp bằng `v('học')` (không có phó từ hay phủ định), thỏa điều kiện áp dụng phép `neg`. Chèn nút `neg('không')` ngay trước `v('học')` trên cả hai cây chuẩn.
- **Câu phái sinh (`s09_neg`):** *Sáng nay, Nam không học bài ở thư viện.*
  - Token phái sinh: `['sáng nay', ',', 'nam', 'không', 'học', 'bài', 'ở', 'thư viện']`
  - Tập cây chuẩn phái sinh (`GoldTrees` gồm 2 cây):
    1. `s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài')), pp(p('ở'), np(n('thư viện')))))`
    2. `s(advp_time('sáng nay'), ',', np(pn('nam')), vp(neg('không'), v('học'), np(n('bài'))), pp(p('ở'), np(n('thư viện'))))`

**Tổng hợp dữ liệu trong `derived.pl`:**

| STT | Mã | Số câu phái sinh | Mã các câu gốc đã dùng |
| :--- | :--- | ---: | :--- |
| 1 | `subst` | 3 | `s01`, `s04`, `s11` |
| 2 | `neg` | 3 | `s04`, `s09`, `s19` |
| 3 | `time` | 3 | `s02`, `s12`, `s15` |
| 4 | `loc` | 3 | `s01`, `s13`, `s16` |
| 5 | `dem` | 3 | `s05`, `s10`, `s20` |
| 6 | `adjp` | 3 | `s14`, `s17`, `s19` |
| | **Tổng** | **18** | |

---

### 3.2 Bộ kiểm thử của nhóm

Tệp `tests.pl` gồm **13 ca kiểm thử** (`tc01`–`tc13`), chia thành hai nhóm nhắm vào các trường hợp biên và ràng buộc cú pháp của văn phạm:

**1. Ba câu mơ hồ (`tc01`–`tc03` — mỗi câu kỳ vọng đúng 2 cây):**
- `tc01` (*An không đọc tạp chí trong lớp*): Mơ hồ cấu trúc do cụm giới từ nơi chốn `pp(p('trong'), np(n('lớp')))` có thể gắn vào cuối `vp` (luật 35) hoặc gắn vào cuối `s` (luật 2 + 32).
- `tc02` (*Tối qua, Lan đọc một cuốn sách rất hay ở nhà*): Kết hợp đồng thời trạng ngữ thời gian đầu câu, cụm danh từ mở rộng nhiều tầng và cụm nơi chốn cuối câu; mơ hồ giữa gắn `pp` vào `vp` (luật 23) và gắn `pp` làm nút con thứ năm của `s` (luật 4).
- `tc03` (*Anh giảng viên này rất thích đọc báo ở thư viện*): Câu có động từ `thích` nhận bổ ngữ cụm động từ `đọc báo` kèm `ở thư viện` cuối câu. Ca này kiểm chứng `pp` chỉ gắn vào `vp` ngoài của `thích` hoặc vào `s` (đúng 2 cây), **không** gắn nhầm vào `vp_bare` bên trong để sinh cây thứ ba sai quy ước.

**2. Năm cặp tối thiểu chuỗi bị bác bỏ – câu đối chứng (`tc04`–`tc13`):**
- **Cặp 1 (`tc04` / `tc05` — Khung động từ `Subcat`):**
  - `tc04` (bác bỏ `[]`): `['lan', 'đang', 'làm việc', 'bài']` — bị chặn vì `'làm việc'` có `Subcat = intransitive`, không hợp nhất được với `transitive` khi đi trước tân ngữ `'bài'`.
  - `tc05` (đối chứng, 1 cây): `['lan', 'đang', 'làm', 'bài']` — hợp lệ vì `'làm'` có `Subcat = transitive`.
- **Cặp 2 (`tc06` / `tc07` — Ràng buộc loại từ `unit_for/2`):**
  - `tc06` (bác bỏ `[]`): `['nam', 'tìm', 'một', 'tờ', 'sách']` — bị chặn tại `np_unit//2` vì `unit_for('tờ', 'sách')` không có trong `lexicon.pl`.
  - `tc07` (đối chứng, 1 cây): `['nam', 'tìm', 'một', 'tờ', 'báo']` — hợp lệ nhờ thỏa mãn `unit_for('tờ', 'báo')`.
- **Cặp 3 (`tc08` / `tc09` — Lớp danh từ chỉ nơi chốn `place_noun` trong `PP`):**
  - `tc08` (bác bỏ `[]`): `['hoa', 'đang', 'học', 'ở', 'sách']` — bị chặn tại `pp//1` vì `'sách'` mang `Class = object_noun`, không hợp nhất với `place_noun`.
  - `tc09` (đối chứng, 2 cây): `['hoa', 'đang', 'học', 'ở', 'lớp']` — hợp lệ vì `'lớp'` mang `Class = place_noun`.
- **Cặp 4 (`tc10` / `tc11` — Ràng buộc phó từ mức độ `'rất'` trước động từ):**
  - `tc10` (bác bỏ `[]`): `['minh', 'rất', 'đọc', 'sách']` — bị chặn ở luật 26 vì `Type = degree_adverb` chỉ được đi trước động từ `'thích'`, không đi với `'đọc'`.
  - `tc11` (đối chứng, 1 cây): `['minh', 'rất', 'thích', 'sách']` — hợp lệ vì động từ là `'thích'`.
- **Cặp 5 (`tc12` / `tc13` — Ràng buộc danh từ xưng hô `'anh'` với danh từ chỉ người):**
  - `tc12` (bác bỏ `[]`): `['anh', 'máy tính', 'đó', 'đang', 'nghỉ']` — bị chặn ở luật 15 vì `'máy tính'` mang `Class = object_noun`, không hợp nhất với `person_noun` sau danh từ xưng hô `'anh'`.
  - `tc13` (đối chứng, 1 cây): `['anh', 'thủ thư', 'đó', 'đang', 'nghỉ']` — hợp lệ vì `'thủ thư'` thuộc `person_noun`.

---

## 4 Kết quả

Kết quả chạy đối chiếu toàn bộ 51 câu và ca kiểm thử trên SWI-Prolog (bảng chi tiết từng câu ở Phụ lục A):

| Tập | Số câu | Số câu đạt |
| :--- | ---: | ---: |
| Hạt giống | 20 | 20 |
| Phái sinh | 18 | 18 |
| Kiểm thử của nhóm | 13 | 13 |

| Hiện tượng (tập hạt giống) | Số câu | Số câu đạt |
| :--- | ---: | ---: |
| H1 | 3 | 3 |
| H2 | 17 | 17 |
| H3 | 10 | 10 |
| H4 | 6 | 6 |
| H5 | 4 | 4 |

| Phép biến đổi (tập phái sinh) | Số câu | Số câu đạt |
| :--- | ---: | ---: |
| `subst` | 3 | 3 |
| `neg` | 3 | 3 |
| `time` | 3 | 3 |
| `loc` | 3 | 3 |
| `dem` | 3 | 3 |
| `adjp` | 3 | 3 |

---

## 5 Phân tích lỗi

Toàn bộ **51/51** câu và ca kiểm thử trên cả ba tập (`corpus_seed.pl`, `derived.pl`, `tests.pl`) **đều đạt tuyệt đối** (`thiếu = 0` và `thừa = 0`), không có câu nào bị lỗi và không xuất hiện hiện tượng mơ hồ giả (*spurious ambiguity* — một cây giống hệt nhau bị sinh lặp nhiều lần).

Trong quá trình thiết kế và kiểm thử, ba nguy cơ gây lỗi thừa cây hoặc lặp vô hạn đã được nhận diện sớm và xử lý triệt để ngay trong `grammar.pl`:
1. **Đệ quy trái ở cụm danh từ có loại từ:** Giải quyết bằng cách phân tầng `np` → `np_base` → `np_unit`, giúp mọi truy vấn (kể cả chuỗi sai ngữ pháp và từ lạ) đều dừng hữu hạn.
2. **Nguy cơ mơ hồ giả ở luật `VP → ADVP V NP` khi gặp động từ `'thích'`:** Nếu viết điều kiện `{ Type = aspect_adverb ; V = v('thích') }`, câu có phó từ thời/thể đi trước `'thích'` (như *Lan đang thích sách*) sẽ khớp cả hai nhánh của dấu `;` và sinh lặp 2 lần cùng một cây. Việc viết hai nhánh loại trừ lẫn nhau `{ Type = aspect_adverb ; (Type = degree_adverb, V = v('thích')) }` đã triệt tiêu hoàn toàn mơ hồ giả này.
3. **Nguy cơ sinh cây thừa thứ 3 ở câu có `'thích'` kèm cụm nơi chốn (`tc03`):** Nhờ giới hạn bổ ngữ của `'thích'` bằng `vp_bare//1` (không nhận `PP`), văn phạm chỉ sinh đúng 2 cây chuẩn thay vì 3 cây.

| Mã câu | Thiếu/Thừa | Nguyên nhân | Giải thích |
| :--- | :--- | :--- | :--- |
| *(Không có)* | 0 / 0 | — | Mọi câu trong cả ba tập dữ liệu đều đạt 100% (`thiếu = 0`, `thừa = 0`). |

---

## 6 Kết luận

Đồ án đã hoàn thành mục tiêu thiết kế văn phạm CFG và hiện thực bộ phân tích cú pháp DCG `grammar.pl` cho tiếng Việt bao phủ đầy đủ các hiện tượng H1–H5. Văn phạm đảm bảo không đệ quy trái, nạp sạch không cảnh báo trên SWI-Prolog, dựng cây đúng quy ước và đạt tỷ lệ chính xác tuyệt đối trên tập hạt giống (20/20), tập phái sinh (18/18) và bộ kiểm thử của nhóm (13/13), đồng thời bác bỏ chính xác các cấu trúc sai khung động từ, sai loại từ, sai trật tự từ và sai lớp danh từ.

**Hạn chế của văn phạm và dữ liệu:**
- **Về từ vựng và dữ liệu:** Quy mô từ vựng cố định nhỏ (60 mục từ) và dữ liệu mới bao phủ câu đơn trần thuật ngắn, chưa phản ánh hết sự đa dạng của các lớp từ thực tế trong tiếng Việt.
- **Về phạm vi cú pháp:** Văn phạm chưa xử lý câu ghép/câu phức, câu nghi vấn, câu bị động, vị ngữ tính từ độc lập, hay trạng ngữ thời gian đứng cuối câu; cụm giới từ mới chỉ xét vai trò chỉ nơi chốn gắn vào `VP` hoặc `S` chứ chưa gắn làm định ngữ trong `NP` (như *sách ở thư viện*).
- **Về ngữ nghĩa:** Dù tham số phụ đã chặn được lỗi khung động từ, loại từ và danh từ nơi chốn, văn phạm chưa kiểm tra sâu sự tương hợp ngữ nghĩa giữa chủ ngữ và hành động (ví dụ động từ cần chủ ngữ là thực thể sống nên chưa chặn câu vô nghĩa về mặt thế giới thực như *\*Sách đang đọc Lan*), cũng như chưa có cơ chế chấm điểm xác suất để chọn cây ưu tiên khi gặp mơ hồ gắn `PP`.

---

## Đóng góp của thành viên

| Thành viên | Phần việc đã thực hiện | Minh chứng (tệp, luật, mã câu, mục báo cáo) |
| :--- | :--- | :--- |
| [Họ và tên, MSSV] | Thiết kế văn phạm CFG–DCG, tham số phụ, xây dựng dữ liệu phái sinh, bộ kiểm thử, chạy đối chiếu và viết báo cáo | `grammar.pl` (luật 1–56), `derived.pl` (18 câu), `tests.pl` (`tc01`–`tc13`), toàn bộ Mục 1–6 & Phụ lục A–C |

*(Nếu làm nhóm 2 sinh viên, tách thành 2 dòng ghi rõ phần việc và mã luật/mã câu tương ứng của từng thành viên.)*

---

## Tài liệu tham khảo

1. Fernando C. N. Pereira & Stuart M. Shieber (1987), *Prolog and Natural-Language Analysis*, CSLI Lecture Notes No. 10, Stanford University.
2. Daniel Jurafsky & James H. Martin (2025), *Speech and Language Processing* (3rd ed. draft), Chapter 17: Context-Free Grammars and Constituency Parsing.
3. SWI-Prolog Documentation, *Definite Clause Grammars (DCG)*, https://www.swi-prolog.org/pldoc/man?section=DCG.

---

## A Bảng đối chiếu từng câu

| Tập | Mã câu | Câu / Chuỗi token | Kỳ vọng | Trả về | Khớp | Đạt? |
| :--- | :--- | :--- | ---: | ---: | ---: | :---: |
| Hạt giống | `s01` | Lan đang mỉm cười. | 1 | 1 | 1 | có |
| Hạt giống | `s02` | Các sinh viên đang làm bài. | 1 | 1 | 1 | có |
| Hạt giống | `s03` | Lan đang đọc sách. | 1 | 1 | 1 | có |
| Hạt giống | `s04` | Minh mượn hai cuốn sách mới. | 1 | 1 | 1 | có |
| Hạt giống | `s05` | Hoa đã trả sách. | 1 | 1 | 1 | có |
| Hạt giống | `s06` | Anh sinh viên đó rất thích đọc sách. | 1 | 1 | 1 | có |
| Hạt giống | `s07` | Nam đang đọc một cuốn sách rất hay. | 1 | 1 | 1 | có |
| Hạt giống | `s08` | Anh ấy đang tìm một cuốn tạp chí cũ. | 1 | 1 | 1 | có |
| Hạt giống | `s09` | Sáng nay, Nam học bài ở thư viện. | 2 | 2 | 2 | có |
| Hạt giống | `s10` | Hôm qua, Minh mượn sách ở thư viện. | 2 | 2 | 2 | có |
| Hạt giống | `s11` | Hoa đang học ở nhà. | 2 | 2 | 2 | có |
| Hạt giống | `s12` | Các sinh viên đang đọc sách trong thư viện. | 2 | 2 | 2 | có |
| Hạt giống | `s13` | Lan không đọc sách. | 1 | 1 | 1 | có |
| Hạt giống | `s14` | Minh chưa trả sách. | 1 | 1 | 1 | có |
| Hạt giống | `s15` | Sinh viên này không nộp bài. | 1 | 1 | 1 | có |
| Hạt giống | `s16` | Hôm nay, Nam nghỉ. | 1 | 1 | 1 | có |
| Hạt giống | `s17` | Sinh viên này mượn một cuốn sách. | 1 | 1 | 1 | có |
| Hạt giống | `s18` | An tìm ba quyển sách cũ. | 1 | 1 | 1 | có |
| Hạt giống | `s19` | Tuần trước, Minh trả tạp chí. | 1 | 1 | 1 | có |
| Hạt giống | `s20` | Nam không mượn tờ báo. | 1 | 1 | 1 | có |
| Phái sinh | `s01_subst` | Lan đang làm việc. | 1 | 1 | 1 | có |
| Phái sinh | `s04_subst` | Minh mượn hai cuốn tạp chí mới. | 1 | 1 | 1 | có |
| Phái sinh | `s11_subst` | Hoa đang học ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s04_neg` | Minh không mượn hai cuốn sách mới. | 1 | 1 | 1 | có |
| Phái sinh | `s09_neg` | Sáng nay, Nam không học bài ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s19_neg` | Tuần trước, Minh chưa trả tạp chí. | 1 | 1 | 1 | có |
| Phái sinh | `s02_time` | Sáng nay, các sinh viên đang làm bài. | 1 | 1 | 1 | có |
| Phái sinh | `s12_time` | Hôm nay, các sinh viên đang đọc sách trong thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s15_time` | Tối qua, sinh viên này không nộp bài. | 1 | 1 | 1 | có |
| Phái sinh | `s01_loc` | Lan đang mỉm cười ở lớp. | 2 | 2 | 2 | có |
| Phái sinh | `s13_loc` | Lan không đọc sách ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s16_loc` | Hôm nay, Nam nghỉ ở nhà. | 2 | 2 | 2 | có |
| Phái sinh | `s05_dem` | Hoa đã trả sách đó. | 1 | 1 | 1 | có |
| Phái sinh | `s10_dem` | Hôm qua, Minh mượn sách này ở thư viện. | 2 | 2 | 2 | có |
| Phái sinh | `s20_dem` | Nam không mượn tờ báo này. | 1 | 1 | 1 | có |
| Phái sinh | `s14_adjp` | Minh chưa trả sách cũ. | 1 | 1 | 1 | có |
| Phái sinh | `s17_adjp` | Sinh viên này mượn một cuốn sách mới. | 1 | 1 | 1 | có |
| Phái sinh | `s19_adjp` | Tuần trước, Minh trả tạp chí mới. | 1 | 1 | 1 | có |
| Kiểm thử | `tc01` | An không đọc tạp chí trong lớp. | 2 | 2 | 2 | có |
| Kiểm thử | `tc02` | Tối qua, Lan đọc một cuốn sách rất hay ở nhà. | 2 | 2 | 2 | có |
| Kiểm thử | `tc03` | Anh giảng viên này rất thích đọc báo ở thư viện. | 2 | 2 | 2 | có |
| Kiểm thử | `tc04` | `['lan', 'đang', 'làm việc', 'bài']` *(bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc05` | Lan đang làm bài. | 1 | 1 | 1 | có |
| Kiểm thử | `tc06` | `['nam', 'tìm', 'một', 'tờ', 'sách']` *(bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc07` | Nam tìm một tờ báo. | 1 | 1 | 1 | có |
| Kiểm thử | `tc08` | `['hoa', 'đang', 'học', 'ở', 'sách']` *(bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc09` | Hoa đang học ở lớp. | 2 | 2 | 2 | có |
| Kiểm thử | `tc10` | `['minh', 'rất', 'đọc', 'sách']` *(bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc11` | Minh rất thích sách. | 1 | 1 | 1 | có |
| Kiểm thử | `tc12` | `['anh', 'máy tính', 'đó', 'đang', 'nghỉ']` *(bác bỏ)* | 0 | 0 | 0 | có |
| Kiểm thử | `tc13` | Anh thủ thư đó đang nghỉ. | 1 | 1 | 1 | có |

---

## B Cách chạy

Mở SWI-Prolog tại thư mục chứa các tệp nộp bài và thực hiện các truy vấn sau:

```prolog
% 1. Nạp văn phạm (tự động nạp lexicon.pl qua ensure_loaded/1)
?- [grammar].

% 2. Liệt kê mọi cây cú pháp và số lượng cây N của một câu
?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts),
   length(Ts, N).

% 3. Kiểm tra một câu mơ hồ (trả về N = 2 cây)
?- findall(T, phrase(s(T), ['hoa', 'đang', 'học', 'ở', 'nhà']), Ts),
   length(Ts, N).

% 4. Kiểm tra văn phạm có tạo ra đúng một cây chuẩn cụ thể hay không
?- phrase(s(s(np(pn('lan')), vp(advp(adv('đang')), v('mỉm cười')))),
          ['lan', 'đang', 'mỉm cười']).
```

---

## C Danh mục sản phẩm nộp

| Tệp | Nội dung | Đã có |
| :--- | :--- | :---: |
| `report.pdf` | Báo cáo này (xuất PDF từ `report.md` sau khi điền thông tin thành viên) | ☐ |
| `grammar.pl` | Văn phạm DCG, ký hiệu khởi đầu `s//1`; nạp không lỗi, không cảnh báo | ☑ |
| `lexicon.pl` | Bản sao chính xác tệp được cung cấp | ☑ |
| `corpus_seed.pl` | Bản sao chính xác tệp được cung cấp | ☑ |
| `derived.pl` | 18 bản ghi `derived/5` (3 cho mỗi phép biến đổi) | ☑ |
| `tests.pl` | 3 câu mơ hồ và 5 cặp chuỗi bị bác bỏ – câu đối chứng (`tc01`–`tc13`) | ☑ |
