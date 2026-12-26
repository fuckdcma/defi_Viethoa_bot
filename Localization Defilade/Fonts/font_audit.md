# Font tiếng Việt của Defilade

Đo tĩnh 178 chữ NFC gồm 89 hoa và 89 thường. Mỗi dạng có 29 chữ cái và 60 biến thể thanh. Ký hiệu ₫ được kiểm tra riêng.

| Nguồn | Tệp | Hoa / 89 | Thường / 89 | Đủ / 178 | Thiếu | ₫ |
|---|---|---:|---:|---:|---:|:---:|
| Godot | [Caveat.ttf](Original/Caveat.ttf) | 49 | 49 | 98 | 80 | Thiếu |
| Godot | [Inter.woff2](Original/Inter.woff2) | 89 | 89 | 178 | 0 | Có |
| Godot | [NotoSansSC-Defilade.woff2](Original/NotoSansSC-Defilade.woff2) | 22 | 22 | 44 | 134 | Thiếu |
| Godot | [PermanentMarker.ttf](Original/PermanentMarker.ttf) | 38 | 38 | 76 | 102 | Thiếu |
| ThemeDB | [OpenSans-SemiBold.woff2](Original/OpenSans-SemiBold.woff2) | 89 | 89 | 178 | 0 | Có |
| OFL | [IBMPlexSansCondensed-SemiBold.ttf](Fallback/IBMPlexSansCondensed-SemiBold.ttf) | 89 | 89 | 178 | 0 | Có |
| OFL | [SourceSans3-Italic.ttf](Fallback/SourceSans3-Italic.ttf) | 89 | 89 | 178 | 0 | Có |
| OFL | [SourceSans3-Variable.ttf](Fallback/SourceSans3-Variable.ttf) | 89 | 89 | 178 | 0 | Có |

## Đề xuất cho từng font

Giữ nguyên mã Unicode NFC. Dùng glyph gốc nếu có. Khi thiếu, tra cùng mã trong font dự phòng. GID chỉ có ý nghĩa trong đúng tệp font.

- `Caveat.ttf` dùng `Fallback/SourceSans3-Italic.ttf` với `wght=400` (mặc định 200) cho 80 chữ thiếu.
- `Inter.woff2` đủ 178 chữ. Giữ nguyên.
- `NotoSansSC-Defilade.woff2` dùng `Fallback/SourceSans3-Variable.ttf` với `wght=400` (mặc định 200) cho 134 chữ thiếu.
- `PermanentMarker.ttf` dùng `Fallback/IBMPlexSansCondensed-SemiBold.ttf` ở độ đậm cố định 600 cho 102 chữ thiếu.
- `OpenSans-SemiBold.woff2` đủ 178 chữ. Giữ nguyên.

Open Sans SemiBold của ThemeDB (600) có thể bù cả 316 lượt thiếu (134 mã khác nhau). Hai cột `theme_glyph` và `theme_gid` cho biết glyph thay thế sẵn có ở những dòng thiếu. Inter cũng có thể dùng cho văn bản tiếng Việt nếu cần nét thường.

Giữ Noto Sans SC cho chữ Hán (3779 mã trong U+4E00–U+9FFF). Source Sans 3 Italic và IBM Plex Sans Condensed khác nét viết tay của Caveat và Permanent Marker. Có thể dùng cùng một font cho cả cụm tiếng Việt để tránh lệch nét.

## Tra cứu

- [Bảng NFC](font_mapping_vi.csv) ghi một dòng cho mỗi cặp tệp và mã. Ô glyph gốc trống khi thiếu. Các cột đích là đề xuất.
- [Toàn bộ cmap](../Evidence/font_cmap.json) ghi tên glyph và GID theo mã, đường dẫn, SHA-256, trục biến thiên và nguồn ZIP đã kiểm kê bằng REA.
- Các chữ có mặt đã qua kiểm tra GID khác 0, riêng biệt, có nét và độ rộng dương. Đây là số đo tĩnh. Xem thêm [mẫu hiển thị trong game](../Evidence/fonts_vi.png) và [kết quả kiểm tra qua TextServer](../Evidence/final.json).
