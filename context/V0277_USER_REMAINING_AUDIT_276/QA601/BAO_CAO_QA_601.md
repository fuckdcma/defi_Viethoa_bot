# QA601 — Radio Jimmy: đối chiếu nguồn mới ngày 28/12/2026

Nguồn: Source/pjzno_radio.json, blob 3e381641cec2ac71bf4fe4ee3f2c0d6acfffdd09. Không chỉnh đè nguồn của người dùng.

## Kết quả
- 391 khóa duy nhất, 391 đã có nội dung dịch. Khớp chính xác toàn bộ 391 câu/448 take của Jimmy; 13 câu cũng có trong East, tương ứng 44 take.
- Rà soát đủ 391: 112 hiệu đính, 279 giữ nguyên. Hai mục giữ nguyên chữ viết tắt RPG và FPV có chủ đích. Một câu nghi lỗi nhận dạng âm thanh, đã có nghĩa RPG do người dùng cung cấp và ngữ cảnh moment RPG hỗ trợ; chưa nghe audio trực tiếp.
- Bản QA600 chỉ có một khóa trùng nguyên văn. 54 khóa đã có bản trùng nguyên văn hoặc in hoa; 129 khóa có biến thể tương đương khi chuẩn hóa dấu/case (không phải khớp runtime). 390 khóa mới được thêm vào bản thử nội bộ, không ghi đè khóa RPG! dùng chung.
- Bản từ điển thử nghiệm 27.408 mục; Godot 4.8 kiểm tra bộ nạp 0 lỗi, 390 ánh xạ mới chính xác và 1 quyết định giữ khóa chung. Chưa kiểm thử đường hiển thị riêng của radio trong game.

## Còn lại
- Bộ gốc chính: 24.772/29.909 khóa có giá trị, 5.137 trống (đã đối chiếu; 678 cần thêm ngữ cảnh, 23 có bản dịch trong scratch nhưng vướng bộ nạp cũ). 390 khóa radio bổ sung ngoài bộ gốc, không cộng vào mẫu số gốc.
- Riêng nguồn Jimmy mới: 0/391 câu trống; 1 câu cần xác minh nghe nguyên bản. Một số nhãn phụ đề radio, giáo quan, tiêu đề chương và cấp bậc cần thử trong game, không đánh đồng với khóa trống.

## Bàn giao
- pjzno_radio_QA601.json: toàn bộ 391 mục hiệu đính riêng; giữ key, không chỉnh source.
- radio_exact_alias_supplement.json: 390 alias để thử vi.json, không đổi bản V02 hay QA600 đã gửi.
- radio_review_QA601.json và radio_review_records_01–05.json: chi tiết từng mục, metadata take và quyết định.
- SHA256 bản thử: 52de098c7a88f1c604229f87e26af5b510f8bf0662c2ff39a57b6e771d545c42
