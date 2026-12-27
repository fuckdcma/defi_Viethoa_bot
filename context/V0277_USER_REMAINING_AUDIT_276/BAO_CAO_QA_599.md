# Defilade v0.1.277, build 27690032 — tổng hợp QA

## Số lượng đã xác minh
- Phạm vi dữ liệu đã trích xuất và các khóa bổ sung được chấp nhận: **29.909 khóa**.
- **24.772 có nội dung**, trong đó 24.732 khác nguồn và 40 giữ nguyên nguồn.
- **5.137 khóa trống** đã được đối chiếu từng khóa với dữ liệu nguồn; không đồng nghĩa 5.137 câu hiển thị chưa dịch.
- Riêng tập chính thức 01_Game gồm 6.853 khóa: 6.815 có nội dung trong dữ liệu gốc đang QA. Bản thử nội bộ có 6.824 khóa chính thức khớp chính xác; 29 chưa có mục riêng (20 định dạng/đơn vị/phím và 9 tên riêng hoặc định danh).
- V02 đã giao: 25.602 mục. Bản QA nội bộ hiện có 27.005 mục, tăng 1.403 khóa và sửa 1.087 giá trị đã có; 0 khóa bị xóa. Các khóa bổ sung gồm nhiều biến thể lookup, không phải 1.403 câu mới độc lập.

## Tại sao còn khóa trống?
| Nhóm | Số khóa |
|---|---:|
| Mã, định danh, shader, tài nguyên | 1.885 |
| Tên riêng/định danh | 935 |
| Cần xác nhận ngữ cảnh hiển thị | 678 |
| Mẫu kết cấu hoặc chuỗi ghép | 561 |
| Định dạng, đơn vị, phím | 529 |
| Chuỗi kiểm thử/chẩn đoán | 525 |
| Bản dịch có sẵn nhưng vướng bộ kiểm tra dấu % cũ | 23 |
| Dạng nguồn khác | 1 |
| **Tổng** | **5.137** |

23 bản dịch dấu % đã có trong bản thử dùng bộ nạp đã cung cấp; không tự sửa bộ nạp gốc. Các phân loại còn lại chỉ là căn cứ tĩnh, không phải bằng chứng các chuỗi đó chắc chắn không hiển thị.

Danh sách chính xác theo khóa, vị trí, lý do và bằng chứng: [summary.json](summary.json), [đối chiếu toàn bộ 5.137 mục](remaining_scope_crosswalk_QA_536.json), [kiểm ngữ cảnh P1](P1_context_recheck_QA_530.json), [P2](P2_tutorial_context_QA_533.json), [P3](P3_context_recheck_QA_534.json). [Chi tiết chênh lệch V02](V02_exact_delta_QA_597.json) và chín tệp kiểm kê theo hash/ordinal.

## QA và phần chưa thể xác minh
- 14 tệp bản dịch đã đọc lại trên GitHub; 7 tệp nguồn và 2 tệp bằng chứng gốc có SHA không đổi.
- Bản QA nội bộ: bộ nạp Godot độc lập chấp nhận 27.005 mục, 0 lỗi. Chưa kiểm thử trong game.
- 690 đề xuất sửa bản dịch nền được áp dụng trong bản QA nội bộ, chưa ghi đè bản phát hành. 58 trường hợp khóa dùng chung hoặc chuỗi ghép cần ngữ cảnh.
- 678 khóa cần ngữ cảnh đã rà lại cả ba nhóm; dữ liệu tĩnh chưa xác định được nơi hiển thị.
- Metadata lời thoại được đối chiếu; chưa nghe audio gốc từng take. Không tự ghép lời thoại per-take khi thiếu chứng cứ.
- [22 trường hợp kiểm thử hiển thị](runtime_evidence_checklist_QA_598.json). Với V02, ưu tiên ảnh chữ Anh còn hiển thị, lỗi nhãn trùng nghĩa, chữ tràn hoặc ký tự lạ. Không cần tải PCK gốc chỉ để gửi ảnh.

**V02 giữ nguyên. Chưa phát hành V03. Không tuyên bố game đã Việt hóa 100%.**
