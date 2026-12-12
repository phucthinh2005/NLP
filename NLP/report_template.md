# Bộ phân tích cú pháp DCG cho tiếng Việt

**Báo cáo đồ án**

| Học phần | Lớp | Học kỳ / Năm học |
| :--- | :--- | :--- |
| [Tên học phần] | [Mã lớp] | [Học kỳ / Năm học] |

**Thành viên**
1. [Họ và tên] — [MSSV]
2. [Họ và tên] — [MSSV] *(nếu làm cặp)*

**Môi trường:** SWI-Prolog [phiên bản]

---

## Tóm tắt

*[Viết sau khi hoàn thành đồ án: mục tiêu, phạm vi H1–H5, văn phạm đã xây dựng, dữ liệu đã tạo và kết quả chính (số câu đạt trên từng tập).]*

---

## 1 Giới thiệu

*[Nêu mục tiêu và phạm vi tiếng Việt được xử lý (H1–H5). Nêu rõ những hiện tượng nằm ngoài phạm vi.]*

---

## 2 Văn phạm

### 2.1 Dữ liệu và biểu diễn

*[Mô tả từ vựng cố định và 20 câu hạt giống (phân bố theo H1–H5). Trình bày một câu ví dụ, danh sách token và cây cú pháp của câu đó theo `conventions.pdf`.]*

```text
Câu:    [câu ví dụ]
Token:  [danh sách token]
Cây:    [cây cú pháp]
```

### 2.2 Văn phạm CFG

*[Liệt kê toàn bộ luật CFG (ký hiệu khởi đầu `S`). Với mỗi luật, cho một ví dụ cụm từ. Luật từ vựng chỉ cần nêu lấy từ lớp từ nào trong `lexicon.pl`.]*

| STT | Luật CFG | Ví dụ cụm từ |
| :--- | :--- | :--- |
| 1 | `S → NP VP` | *Lan đang mỉm cười* |

*[Chỉ ra luật nào gây mơ hồ (cho ví dụ một câu có nhiều cây) và luật nào đệ quy trái (nếu có).]*

### 2.3 Chuyển CFG thành DCG

*[Lập bảng đối chiếu: mỗi luật CFG ở Mục 2.2 và luật DCG tương ứng trong `grammar.pl`. Nếu có luật đệ quy trái, trình bày cách viết lại.]*

| STT | Luật CFG | Luật DCG |
| :--- | :--- | :--- |
| 1 | `S → NP VP` | `s(s(NP, VP)) --> np(NP), vp(VP).` |

### 2.4 Tham số phụ mang thông tin cú pháp

*[Giải thích ít nhất một luật có tham số phụ mang thông tin cú pháp khác với cây: thông tin gì được thêm, được hợp nhất ở đâu. Trình bày một chuỗi sai ngữ pháp mà CFG ở Mục 2.2 chấp nhận nhưng DCG bác bỏ, kèm câu đúng đối chứng.]*

---

## 3 Dữ liệu

### 3.1 Câu phái sinh

*[Nêu cách nhóm chọn câu gốc và cách viết cây chuẩn cho câu phái sinh. Trình bày đầy đủ một ví dụ: câu gốc, phép biến đổi, câu phái sinh và các cây chuẩn. Lưu ý các câu có nhiều cây chuẩn.]*

| STT | Mã | Số câu phái sinh | Mã các câu gốc đã dùng |
| :--- | :--- | :--- | :--- |
| 1 | `subst` | | |
| 2 | `neg` | | |
| 3 | `time` | | |
| 4 | `loc` | | |
| 5 | `dem` | | |
| 6 | `adjp` | | |
| | **Tổng** | | |

### 3.2 Bộ kiểm thử của nhóm

*[Trình bày các ca trong `tests.pl`: tối thiểu 3 câu mơ hồ (giải thích nguồn gốc của sự mơ hồ) và 3 cặp chuỗi bị bác bỏ – câu đối chứng (chỉ ra thông tin nào trong văn phạm đã chặn chuỗi sai).]*

---

## 4 Kết quả

*[Đối chiếu theo Mục 4.3 của yêu cầu đồ án: với mỗi câu ghi Kỳ vọng, Trả về, Khớp; một câu đạt khi `thiếu = 0` và `thừa = 0`. Bảng đối chiếu từng câu đặt ở Phụ lục A. Trong bảng theo hiện tượng, một câu được đếm vào mọi hiện tượng ghi trong `seed/4` của câu đó, nên tổng các dòng có thể lớn hơn 20.]*

| Tập | Số câu | Số câu đạt |
| :--- | ---: | ---: |
| Hạt giống | 20 | |
| Phái sinh | | |
| Kiểm thử của nhóm | | |

| Hiện tượng (tập hạt giống) | Số câu | Số câu đạt |
| :--- | ---: | ---: |
| H1 | | |
| H2 | | |
| H3 | | |
| H4 | | |
| H5 | | |

| Phép biến đổi (tập phái sinh) | Số câu | Số câu đạt |
| :--- | ---: | ---: |
| `subst` | | |
| `neg` | | |
| `time` | | |
| `loc` | | |
| `dem` | | |
| `adjp` | | |

---

## 5 Phân tích lỗi

*[Với mỗi câu chưa đạt ở Mục 4: xác định nguyên nhân (văn phạm, cây chuẩn phái sinh viết sai, hay quy ước), nêu bằng chứng (cây thiếu, cây thừa), và trình bày cách khắc phục hoặc lý do không khắc phục. Nếu có mơ hồ giả (một cây xuất hiện nhiều lần), giải thích luật nào gây ra. Nếu mọi câu đều đạt, nêu rõ điều đó.]*

| Mã câu | Thiếu/Thừa | Nguyên nhân | Giải thích |
| :--- | :--- | :--- | :--- |
| | | | |

---

## 6 Kết luận

*[Tóm tắt kết quả; nêu hạn chế của văn phạm và của dữ liệu.]*

---

## Đóng góp của thành viên

*[Ghi rõ phần việc của từng thành viên và minh chứng trong bài nộp. Làm cá nhân thì ghi một dòng.]*

| Thành viên | Phần việc đã thực hiện | Minh chứng (tệp, luật, mã câu, mục báo cáo) |
| :--- | :--- | :--- |
| [Họ và tên, MSSV] | | |
| [Họ và tên, MSSV] | | |

---

## Tài liệu tham khảo

*[Trích dẫn mọi nguồn bên ngoài đã sử dụng.]*

---

## A Bảng đối chiếu từng câu

*[Mỗi câu một dòng, cho cả ba tập.]*

| Tập | Mã câu | Câu | Kỳ vọng | Trả về | Khớp | Đạt? |
| :--- | :--- | :--- | ---: | ---: | ---: | :--- |
| | | | | | | |

---

## B Cách chạy

*[Ghi các lệnh để nạp văn phạm và chạy một câu, như ở Mục 4.2 của yêu cầu đồ án.]*

```prolog
?- [grammar].
?- findall(T, phrase(s(T), ['lan', 'đang', 'mỉm cười']), Ts),
   length(Ts, N).
```

---

## C Danh mục sản phẩm nộp

| Tệp | Nội dung | Đã có |
| :--- | :--- | :---: |
| `report.pdf` | Báo cáo này | ☐ |
| `grammar.pl` | Văn phạm DCG, ký hiệu khởi đầu `s//1`; nạp không lỗi, không cảnh báo | ☐ |
| `lexicon.pl` | Bản sao chính xác tệp được cung cấp | ☐ |
| `corpus_seed.pl` | Bản sao chính xác tệp được cung cấp | ☐ |
| `derived.pl` | Ít nhất 18 bản ghi `derived/5` (3 cho mỗi phép biến đổi) | ☐ |
| `tests.pl` | Ít nhất 3 câu mơ hồ và 3 cặp chuỗi bị bác bỏ – câu đối chứng | ☐ |
