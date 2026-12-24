# 03_Missions.json | đối chiếu & QA
- Nguồn: commit `dfc28a04bafe1feef28fb1a3cd4eb4897f728272`, blob `1907f41512c57f4ae702c2b4e4433cc902b05986`. Gốc 332 khóa riêng biệt, cả 332 giá trị trống, đối chiếu theo nguyên văn khóa.
- Đã dịch: 253/332; 79 giá trị còn trống để không ghi đè bằng câu phỏng đoán. Kiểm tra khóa, thứ tự, biến $.../printf, dấu định dạng, chữ số và Unicode NFC: đạt. Chưa kiểm thử trong màn chơi.
- Khóa kĩ thuật/biến đứng riêng (18): 1, 2, 3, 4, 5, 6, 7, 8, 37, 38, 63, 64, 65, 115, 116, 117, 118, 323.
- Tên riêng giữ nguyên trong nguồn (2): 66, 319.
- Mảnh ghép thiếu ngữ cảnh hoặc chưa rõ đây là lệnh hay lời báo (9): 97, 130, 131, 132, 154, 155, 156, 186, 187.
- Câu tác chiến/đánh mục tiêu, chi tiết bố trí, chuỗi hành động chưa chuyển ngữ (50): 12, 24, 25, 26, 27, 29, 31, 32, 42, 45, 50, 55, 56, 58, 69, 77, 80, 86, 89, 93, 94, 102, 104, 112, 138, 147, 148, 162, 171, 174, 176, 185, 190, 194, 208, 213, 260, 270, 271, 279, 287, 289, 291, 292, 301, 303, 307, 322, 331, 332.
- Các số trên là thứ tự khóa từ 1 ở blob đã khóa phiên bản, không phải số dòng văn bản. Không chèn nội dung ghi chú vào tệp game.

## Căn cứ từ vựng
- **Railhead → ga tiếp vận**: đối chiếu UI và sự kiện chuyến tàu đưa quân, vật tư đến ga trong 01/02/04; không tự thêm chi tiết ga nằm ở điểm cuối đường sắt.
- **Carrier → xe bọc thép chở quân** (ngữ cảnh đoàn xe); **IFV → xe chiến đấu bộ binh**; **bridge tank → xe tăng bắc cầu**. Hai cách gọi sau xuất hiện trên [Báo Quân đội nhân dân](https://www.qdnd.vn/quan-su-the-gioi/tin-tuc/quan-su-the-gioi-hom-nay-28-10-f-16-cua-my-se-duoc-trang-bi-ten-lua-sieu-vuot-am-1062288).
- **Recon team / recon squad → tổ trinh sát / tiểu đội trinh sát**; **casualty point → điểm tập trung thương binh**; **CASEVAC → tải thương** ([Báo Quân đội nhân dân](https://www.qdnd.vn/ho-so-su-kien/60-nam-chien-thang-dien-bien-phu/long-dan-voi-thuong-binh-260042)).
- Hướng đông/tây viết thường khi không phải tên phe. Không suy ra vũ khí cụ thể khi bản tiếng Anh chỉ ghi ‘gun’. Không suy thêm số người từ cấp đơn vị; không đổi số, tên phương tiện hay tên địa danh.
