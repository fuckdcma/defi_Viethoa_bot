# Defilade Việt hóa • 0.1.261

Bộ công cụ dành cho Steam 5246700, build 27568766 trên Windows. Bản mẫu có 56 mục tiếng Việt để thử menu, nhãn và câu có biến. Bạn có thể dịch tiếp trực tiếp trên máy.

## Bắt đầu

1. Mở **DICH.cmd**. Chọn **01 Bảng ngôn ngữ**, lọc **Chưa dịch**, gõ từ cần tìm rồi nhấn Enter. Có thể tìm theo câu, tên script, mã nguồn hoặc gợi ý.
2. Gõ vào ô **Tiếng Việt**. **Ctrl+S** lưu dòng hiện tại. **Ctrl+Enter** lưu rồi chuyển sang dòng sau. Dùng **Dùng gợi ý** nếu muốn chép thử lời dịch cũ, bấm lần nữa để xem phương án khác nếu có. Chỉ dòng đã lưu mới vào game.
3. Mở **CHOI_VI.cmd**. Nếu game đang mở bằng lối tắt Steam, thoát game trước. Ở menu, kiểm tra chữ **CHƠI ĐƠN**, **CẨM NANG**, **TÙY CHỌN**.
4. Khi đang chạy bản mod, **Ctrl+Alt+R** nạp lại chữ và font. **Ctrl+Alt+V** tắt hoặc bật tiếng Việt. Nếu một bảng giữ chữ cũ, đóng rồi mở lại bảng. Nên để ngôn ngữ gốc là English. Tiếng Việt được bật qua mod, không thêm mục thứ ba vào Options.
5. Mở **KIEM_TRA.cmd** để đối chiếu khóa, biến, thẻ, Unicode và tệp chạy. Muốn chơi bản gốc, đóng bản mod rồi chạy Steam như trước.

Trên máy này các tệp cần thiết đã sẵn sàng. Khi bung ZIP vào thư mục mới, dùng Python 3.11 trở lên có Tk. Lần chạy đầu sẽ lấy bản sao EXE cùng hai DLL từ thư mục Steam và tạo liên kết tới PCK. Launcher mặc định dùng D:\SteamLibrary\steamapps\common\Defilade. Nếu chuyển thư viện, chạy python -X utf8 tools/launch.py --game "đường dẫn thư mục Defilade". Có thể thêm --opengl cho bản OpenGL. Không thả ZIP vào thư mục Steam.

Bản chơi thông thường dùng hồ sơ người chơi hiện có của game. Các lần tự kiểm tra dùng hồ sơ trong Test. Mod không sửa tệp lưu, không thay EXE, PCK hay DLL trong thư mục Steam. Thư mục Runtime chạy bản sao game bằng DefiladeSE 1.3.0 độc lập, không kèm mod chỉnh lối chơi. Tệp Runtime/Defilade.pck trỏ tới PCK của Steam, đừng ghi vào tệp này. Tránh nạp hai mod dịch cùng lúc. Chưa kiểm tra chơi mạng.

## Dịch bằng JSON

Tệp nằm trong [Text](Text/). Câu bên trái là khóa tiếng Anh, bên phải là bản dịch. Ô rỗng giữ câu gốc. Dùng UTF-8, giữ nguyên hoa thường, khoảng trắng và xuống dòng của khóa. Ví dụ sau có ba dấu cách ở đầu cả hai vế.

    "   %d LEFT": "   CÒN %d"

Giữ nguyên số lượng và thứ tự biến như %d, %s, %.1f, %%, {DIR}, $PLACE và các thẻ BBCode. Trình dịch tự chuẩn hóa dấu Unicode NFC và tạo một bản sao mỗi tệp trước lần sửa đầu tiên trong ngày, ở Backup. Đừng mở hai trình sửa cùng một tệp. Khi sửa bằng tay hãy chạy KIEM_TRA.cmd trước khi nạp.

| Tệp | Số khóa | Nội dung |
|---|---:|---|
| [01_Game.json](Text/01_Game.json) | 6.656 | Toàn bộ khóa của bảng ngôn ngữ đi kèm game. Ưu tiên nhóm này. |
| [02_UI.json](Text/02_UI.json) | 3.701 | Giao diện, hướng dẫn, Wiki, hội thoại và nhãn ngoài bảng chính |
| [03_Missions.json](Text/03_Missions.json) | 332 | Chuỗi ứng viên từ nhiệm vụ và chiến dịch |
| [04_Extra.json](Text/04_Extra.json) | 10.616 | Chuỗi ngoài UI, gồm cả nội dung kỹ thuật |
| [05_Review.json](Text/05_Review.json) | 5.819 | Nhãn ngắn, thông báo gỡ lỗi, mã cần kiểm tra |
| [06_PatchNotes.json](Text/06_PatchNotes.json) | 510 | Toàn văn và từng dòng từ 30 bản ghi cập nhật |
| [07_Custom.json](Text/07_Custom.json) | 0 ban đầu | Thêm chuỗi còn thiếu, tránh trùng với sáu tệp trước |

Tổng cộng có 27.634 khóa trong các nhóm dịch. Ngoài bảng chính, việc phân nhóm dựa trên đường dẫn và nội dung. Không cần dịch hàng loạt các nhãn kỹ thuật. **Kho chuỗi còn lại** trong trình dịch tra thêm 38.310 chuỗi gồm cả đường dẫn, ID và mã. Lưu một dòng ở kho này sẽ đưa nó vào 07_Custom.json. Chuỗi giống hệt nhau ở nhiều vị trí có chung một bản dịch. Dùng mục Vị trí trong game để kiểm tra ngữ cảnh.

[Chỉ mục](Text/Reference/by_text.json) lưu 65.944 chuỗi khác rỗng và vị trí nguồn. [Bảng Anh–Trung](Text/Reference/zh_CN.json) và [30 bản cập nhật](Text/Reference/patch_notes.json) để đối chiếu. [Gợi ý](Text/Reference/previous_vi.json) lấy từ bản 0.4.2 có sẵn trên máy, khớp chính xác 5.580 khóa qua văn bản hoặc mã SHA-256. Các câu này chưa được duyệt theo ngữ cảnh. Không nạp tự động. Bộ dữ liệu phục vụ việc dịch cá nhân trên máy này.

## Font

[Font gốc](Fonts/Original) có 4 font tài nguyên và Open Sans của ThemeDB. [Cấu hình](Fonts/font_map.json) ánh xạ riêng từng font. Trường replace rỗng giữ kiểu gốc, fallback chỉ định font bù chữ thiếu. Nếu muốn thay toàn bộ một font, chép TTF hoặc OTF vào Fonts và đặt replace bằng đường dẫn tương đối bên trong Fonts. Ví dụ Fallback/IBMPlexSansCondensed-SemiBold.ttf. Trường weight áp dụng cho font dự phòng biến thiên. Không ghi đè font gốc. Để nguyên Noto nếu còn dùng chữ Hán.

- [Bảng từng ký tự và glyph](Fonts/font_mapping_vi.csv) · [Kiểm tra font](Fonts/font_audit.md) · [Ánh xạ Unicode đầy đủ](Evidence/font_cmap.json)
- [Ảnh menu thực tế](Evidence/menu_vi.png) · [Năm mẫu font trong game](Evidence/fonts_vi.png)
- [Phân tích REA, cách hook và giới hạn](PHAN_TICH.md)

Chuỗi ghép lúc chạy, chữ vẽ trực tiếp không qua hàm dịch, ảnh chứa chữ, nội dung máy chủ và lời nói không có phụ đề có thể nằm ngoài bảng. Việc có một khóa trong kho chưa bảo đảm mọi chỗ vẽ chữ đó đều dùng bộ dịch. Bản thử chưa đi qua mọi nhiệm vụ hoặc màn hình trong trận.
