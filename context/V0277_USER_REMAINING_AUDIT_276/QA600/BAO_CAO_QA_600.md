# QA600 — 10 ảnh kiểm thử thực tế 28/12/2026

Build v0.1.277 / 27690032. V02 và QA599 giữ nguyên. Cả 10 nội dung có khóa nguồn đầy đủ và bản dịch; 5 khóa hiển thị còn thiếu, 5 khóa chính xác đã dịch nhưng vẫn hiện tiếng Anh. Không kết luận lỗi game/mod đã được sửa chỉ từ kiểm thử tĩnh.

|Ảnh|Chuỗi hiển thị|QA599|Đề xuất|
|---|---|---|---|
|1|Move the camera with W, A, S and D,|Dùng W, A, S và D để di chuyển góc nhìn,|Kiểm tra đường lấy chuỗi tại runtime|
|2|press SKIP up here and we move on to the next point.|nhấn BỎ QUA ở phía trên để chuyển sang bước tiếp theo.|Kiểm tra đường lấy chuỗi tại runtime|
|3|That selects only him.|Thao tác đó chỉ chọn một binh sĩ.|Kiểm tra đường lấy chuỗi tại runtime|
|4|click one to select the whole squad.|Thiếu khóa riêng|nhấp một mục để chọn cả tiểu đội.|
|5|The card at the bottom left shows every man in the squad,|Thiếu khóa riêng|Thẻ ở góc dưới bên trái hiển thị từng binh sĩ trong tiểu đội,|
|6|Select your squad and right click the trench|Thiếu khóa riêng|Chọn tiểu đội và nhấp chuột phải vào chiến hào|
|7|and each one picks his own spot in it.|Thiếu khóa riêng|và mỗi người tự chọn vị trí của mình.|
|8|The attack is over, and some of the enemy have run into that house.|Đợt tấn công đã kết thúc. Một số lính địch đã chạy vào ngôi nhà kia.|Kiểm tra đường lấy chuỗi tại runtime|
|9|3 · THE ASSAULT|Thiếu khóa riêng|3 · TẤN CÔNG|
|10|PRIVATE FIRST CLASS|Binh nhất|Kiểm tra đường lấy chuỗi tại runtime|

13 khóa bổ sung: 5 khóa quan sát + 8 biến thể và tiêu đề các chương song song (không tính là khóa gốc). Bản thử nội bộ 27.018 mục, _messages() không báo lỗi, Godot Translation.get_message() trả lại tiếng Việt cho 11 dạng chuỗi đối chiếu. Chưa kiểm nghiệm đường hiển thị trong game.

Cần xác minh số mục thực tế bộ nạp báo sau Ctrl+Alt+R. Nếu đã nạp đúng mà vẫn tiếng Anh, cần code GDScript đã giải mã của first_battle.gd, first_battle_lines.gd, first_battle_steps.gd, language.gd, lang_translation.gd, veterancy.gd và phần hiển thị cấp bậc; scripts.json hiện có chỉ chứng minh hằng chuỗi, không cho biết đầy đủ luồng gọi hiển thị. Không cần PCK gốc.

SHA256 bản thử nội bộ: 571f34822e8c239ee3bdbcf50ee4fa7d47d8c5480335bf50c72bdde66492cfd8
