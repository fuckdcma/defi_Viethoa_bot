# Defilade – tiếp tục Việt hóa v0.1.275

Nguồn delta do anh Tung cập nhật: `34a302106f23f2479962ac802586ffb6253555e1` (2.388 khóa, theo 7 tệp JSON). Nguồn cũ giữ nguyên. Không coi các khóa trống cũ là đã QA hoàn tất.

Ảnh người dùng ngày 26/12: build v0.1.277 (26 Dec 12:20), giao diện còn chữ Anh tại HUD và Cẩm nang; 2 mod đang hiển thị. Cần kiểm tra nguồn/cơ chế nạp bản dịch tương ứng bản chạy thực tế; không khẳng định đã test trong game.

Lô 01: bổ sung 39 giá trị trong `Translated/01_Game.json` (bao gồm nhãn HUD và Cẩm nang từ ảnh), 192/192 giá trị mới `v0.1.275/01_Game.json`, 49/50 giá trị mới `v0.1.275/02_UI.json`. Kiểm tra tập hợp/thứ tự khóa, token định dạng, số dòng mới và khoảng trắng đầu/cuối: đạt cho lô này. Cần tiếp tục Extra, Review, PatchNotes, Custom và rà các khóa cũ còn trống. Ảnh còn cho thấy lỗi runtime có thể thuộc chuỗi ghép hoặc override; cần đối chiếu key cụ thể trước khi sửa toàn cục.
