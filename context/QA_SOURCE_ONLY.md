> **BẢN GHI LỊCH SỬ NGÀY 25/12, KHÔNG PHẢI TRẠNG THÁI HIỆN TẠI.** Dự án tiếp tục từ sau phản hồi của anh; xem [PROGRESS.json](PROGRESS.json), [V0275_PROGRESS.md](V0275_PROGRESS.md) và [V0275_STATIC_QA.json](V0275_STATIC_QA.json). Không dùng kết luận nguồn cũ để dừng dịch bản mới.

# Defilade Việt hóa — chốt lượt chỉ dựa trên dữ liệu nguồn

Ngày 25/12/2026 (giờ Việt Nam). Source gốc cố định tại `dfc28a04bafe1feef28fb1a3cd4eb4897f728272`. Changelog mới nhất trong tệp nguồn: v0.1.261 (21/12/2026); chưa xác minh phiên bản game chạy thực tế.

## Kết quả

| Tệp | Khóa nguồn | Có nội dung Việt | Giá trị giữ trống |
|---|---:|---:|---:|
| 01_Game.json | 6,656 | 4,492 | 2,164 |
| 02_UI.json | 3,701 | 2,057 | 1,644 |
| 03_Missions.json | 332 | 253 | 79 |
| 04_Extra.json | 10,616 | 1,360 | 9,256 |
| 05_Review.json | 5,819 | 9 | 5,810 |
| 06_PatchNotes.json | 510 | 418 | 92 |
| 07_Custom.json | 0 | 0 | 0 |
| Tổng | 27,634 | 8,589 | 19,045 |

Lũy kế 8,533 chuỗi mới được điền kể từ baseline, 348 lượt hiệu đính. Lượt 00:41: 81 mới, 90 hiệu đính. Riêng 04_Extra đã rà thủ công 4.645 ordinal khác nhau trong lượt này, không phải 4.645 bản dịch. Các dòng dịch mới/hiệu đính đều có ledger khóa nguồn chính xác.

Tất cả khóa nguồn được giữ nguyên. Số giá trị trống **không đồng nghĩa** với số câu người chơi chưa được dịch: nhiều mục là mã, shader, định danh, tên riêng, log/test, placeholder, mảnh ghép chưa xác minh và mục giới hạn phạm vi. Các bảng `context/triage/` phân loại các ordinal còn lại, không giả định log hay diagnostic chắc chắn vô hình trong game.

## Kiểm tra tĩnh

- JSON parse không ghi đè khóa trùng; thứ tự và số khóa khớp nguồn. Biến printf/dấu phần trăm, biến đặt tên, BBCode/markup, xuống dòng, tab, backslash, khoảng trắng có ý nghĩa và NFC được kiểm trên toàn bộ 8,589 giá trị.
- Không phát hiện lỗi cấu trúc hoặc lệch nhóm khoảng trắng trong kiểm tra tĩnh cuối; cảnh báo số liệu đã đối chiếu (cách viết số thứ tự và dấu thập phân, không thay đổi giá trị).
- 18 bản ghi tổng hợp PatchNotes, 148 dòng thành phần có bản dịch, không phát hiện lệch bản dịch.
- 172 nhãn dài hơn nguồn theo ngưỡng đếm ký tự, chỉ là danh sách cần kiểm tra độ rộng. **NOT_TESTED:** chưa chạy bản Việt trong game; chưa xác minh font, chiều rộng bảng, chuỗi ghép runtime, hoặc mọi ngữ cảnh hiển thị.

## Để xử lý tiếp các mục còn chờ

Các nhóm chuỗi còn khả thi với bằng chứng trong 7 tệp JSON đã được khai thác và rà lại theo nguồn/cụm ngữ nghĩa. Không điền bừa các mảnh ghép, mã hoặc tiếng lóng chỉ vì còn giá trị trống. Hữu ích nhất là có một trong các bộ dữ liệu:
1. Bản xuất văn bản kèm đường dẫn scene/UI, nơi gọi chuỗi hoặc tên bảng/loại chức năng, và nếu có, giá trị thay vào placeholder.
2. Ảnh/chụp giao diện đúng phiên bản, đặc biệt các màn hình cài đặt, phòng chờ, bảng trạng thái và nhãn chưa xác định.
3. Bản locale tiếng Trung giản thể chính thức nếu công cụ trích xuất hỗ trợ, để đối chiếu nghĩa (Steam xác nhận hỗ trợ giao diện; vẫn cần xác minh đúng key và phiên bản).

Ví dụ các mục chờ: `LOWER`, `%d EACH`/ `%d each` đứng riêng, `%s taken`/ `%s TAKEN`, `PATIENT`; nhãn đầy đủ `%d EACH · %d TOTAL` đã được giải quyết bằng câu nguồn UI về vị trí người chơi. Không suy ngữ cảnh cho trường khác chỉ vì giống chữ. Một số mục kỹ thuật hoặc phạm vi không phù hợp được giữ nguyên.

Nguồn tham chiếu ngữ cảnh: [Steam chính thức](https://store.steampowered.com/app/5246700/Defilade/), [RBGames](https://defiladerts.com/), [press kit](https://defiladerts.com/press/), cùng nguồn thuật ngữ Việt trong `context/GLOSSARY.md`. Trang công khai không thay cho callsite và kiểm thử thực tế.
