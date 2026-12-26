# Cơ chế Việt hóa Defilade

## Nguồn đối chiếu

Bản Steam 27568766, v0.1.261. Game tự báo Godot 4.7.1-stable, defilade_mt8a. REA được chạy bằng CLI 6.7.0 trên máy. Phần nhận diện tệp ở dưới do REA thực hiện. Số lượng chuỗi, cấu trúc bảng, việc gọi hàm và ảnh thử đến từ mod kiểm tra bên trong game.

| Bằng chứng REA | Mã Evidence | Kết luận giới hạn |
|---|---|---|
| [Defilade.exe](Evidence/rea-exe.json) | ev_3915f806f679fa754dcf6ac1f7798befc32a5ad88c3ff1d23e8032b3b9f95372 | PE, SHA-256 96223dc08ac47c3bd19d0280850367d154b851689913cee82db9a189b58b2674 |
| [DLL gốc](Evidence/rea-sentry.json) | ev_299e4e39756870ce34928dba08202a4ed2662987e195247b8a2417170261efb4 | DLL x86-64 của game, giữ nguyên trong thư mục Steam |
| [DLL DefiladeSE](Evidence/rea-se.json) | ev_3d351c5e6c73138d8edeec738ac3a2303d6131c347e35b80cd0f3863a43734f7 | DLL x86-64 tương ứng với gói DefiladeSE sẵn có |
| [ZIP của bản dịch cũ](Evidence/font_cmap.json) | ev_2159cd6ed86b8e217c62031470d3889d652ab41e3336438bca74363e7ae9d751 | Nhận diện ZIP, tệp font và giấy phép được so sánh riêng bằng SHA-256 |

Trình đọc PE resources của REA [báo vùng byte chồng lấn](Evidence/rea-pe.json) khi đọc riêng EXE. Thao tác inspect-artifact nhận diện được tệp. REA không xác nhận luồng xử lý của từng hàm GDScript. Luồng sau được đối chiếu bằng API game và quan sát thực thi. SHA-256 của PCK trên máy là b781ef64ae558553b58017e9248ef9fa883000ce85f00d97127687a09830ed71, dung lượng 6.415.105.452 byte.

## Game nạp chữ ở đâu

1. [Thiết lập Godot](Evidence/probe.json) dùng res://scenes/main.tscn, fallback en, tự dịch bật ở gốc, danh sách translations của dự án rỗng. [Kiểm kê tài nguyên](Evidence/paths.txt) có 19.402 đường dẫn. Godot tự mở PCK. Bộ xuất chỉ dùng tài nguyên qua FileAccess, ResourceLoader, SceneState và FontFile trong tiến trình.
2. [Giao diện script](Evidence/interfaces.json) và [quan sát](Evidence/lang-probe.json) xác định res://scripts/ui/language.gd có boot, use, choose, look, _compile, _fit, _fill, _off, _font_on và _font_off. Hai ngôn ngữ đăng ký sẵn là en và zh_CN. res://Assets/lang/zh_CN.json chứa 6.656 cặp, lấy câu tiếng Anh làm khóa. Script lang_translation.gd triển khai _get_message. MenuStyle tham chiếu Inter, HandFont tham chiếu Caveat và Permanent Marker. Language tham chiếu Noto Sans SC.
3. [Probe nạp thử](Evidence/hook-probe.json) kiểm tra Language.look, Translation.get_message, TranslationServer.translate và Node.tr. Chỉ gọi _compile xử lý được mẫu động nhưng không đủ cho khóa tĩnh. Khi thêm LangTranslation và bảng Dossier.lang, cả bốn đường gọi đều trả về cùng bản dịch cho các ví dụ đã đo.
4. [Mod](Runtime/mods/defilade_vn/main.gd) chạy từ _mod_init của DefiladeSE. Mod đọc bảy bảng JSON, bỏ bản dịch rỗng, kiểm tra biến và thẻ, chuẩn bị font trước khi đổi ngôn ngữ. Trong RAM, mod tạo LangTranslation locale vi, thêm các cặp gốc → đích, đặt Language._tr, Language.current, Dossier.lang, Dossier.lang_on, xóa cache cũ và biên dịch mẫu động. Sau khi đăng ký TranslationServer, nó báo thay đổi ngôn ngữ để vẽ lại UI. Khi tắt, mod gỡ bộ dịch và phục hồi font, locale. Không ghi tùy chọn tiếng Việt vào save. Không gắn vào tiến trình đang chạy sẵn.
5. [Bộ xuất](Runtime/mods/defilade_vn/export.gd) lấy các hằng chuỗi, StringName và NodePath của 1.899 GDC phiên bản 101. Chỉ mục lưu số thứ tự hằng trong script, không phải số dòng mã nguồn. JSON lưu đường dẫn thành phần, cảnh lưu node và thuộc tính. [Thống kê](Evidence/extract.json) ghi 303 tệp JSON gồm bảng chính và 302 tệp khác, 292 cảnh và 5 font. Hai cảnh phản hồi lỗi dùng lớp của Sentry, nên lượt xuất cuối dùng DLL gốc nối qua DefiladeSE trong một thư mục thử riêng. [Nhật ký xuất](Evidence/extract.log) không có lỗi đọc. [Chỉ mục](Evidence/catalog.json) có 142.989 tham chiếu, bao gồm toàn văn và các dòng tách từ patch notes.
6. Các đối tượng FontFile có sẵn được giữ tham chiếu. Khi cần, mod bổ sung Font.fallbacks trên đúng đối tượng. Trường replace tùy chọn đổi dữ liệu trên đối tượng đó và lưu dữ liệu cũ để trả lại. Inter và Open Sans đủ 178/178 chữ NFC. Caveat thiếu 80, Permanent Marker thiếu 102, Noto Sans SC thiếu 134. Bảng ánh xạ giữ nguyên Unicode cho từng ký tự. Số glyph của hai tệp font khác nhau có thể khác nhau. Một từ có thể phối hợp nét của nhiều phông.

## Kiểm tra và giới hạn

| Thử nghiệm | Kết quả |
|---|---|
| [Toàn bộ bảng chính](Evidence/full.json) | 6.656/6.656 trả đúng giá trị kiểm tra qua tr. Các khóa chưa dịch dùng tiền tố thử tạm thời. Có thêm hai khóa mẫu ngoài bảng. Đây là phép kiểm tra tra cứu, không phải số câu đã dịch. |
| [Tắt, bật và nạp lại](Evidence/final.json) | Gửi sự kiện đến hàm xử lý phím của mod. OPTIONS trở về tiếng Anh rồi đổi lại TÙY CHỌN. Mẫu có hai số giữ đúng số. Chuỗi không khớp được giữ nguyên. |
| [Menu](Evidence/menu_vi.png) | Ảnh từ viewport Windows Vulkan của chính game, hiển thị tám mục chính, nhãn SẮP CÓ, CẬP NHẬT và dòng phím tắt. |
| [Font](Evidence/fonts_vi.png) | TextServer ICU / HarfBuzz / Graphite nhận đủ 178 mã trên từng chuỗi font sau bù. Ảnh là bảng thử thêm tạm trong viewport. |
| Trình dịch | Thử tìm, sửa, lưu, Unicode NFC, khóa bổ sung và sao lưu trên bản sao trong thư mục thử. |

Khi ép game thoát sớm bằng --quit-after, stderr ghi cảnh báo ObjectDB và tài nguyên còn giữ. Điều này cũng xuất hiện khi chạy game gốc trong phép thử đối chứng. Chưa xác định nguyên nhân hay tác động ở phiên chơi dài. Nhật ký thử có cảnh báo SteamMatchMakingServers003 giống lần chạy bản gốc trên máy. Chưa kiểm chứng sảnh mạng, vào trận, mọi bố cục hoặc tất cả câu ghép. Tệp ảnh, âm thanh và dữ liệu chỉ tạo khi chơi không được chuyển thành chữ. Các trường hiển thị trực tiếp bỏ qua Language hoặc TranslationServer có thể cần xử lý riêng. Các hàm nội bộ của game có thể thay đổi sau cập nhật.

## Tái kiểm tra tại thư mục dự án

- python -X utf8 tools/launch.py --test chạy nhanh với hồ sơ Test riêng.
- python -X utf8 tools/extract.py xuất bản kiểm kê mới vào Test/export-<thời điểm>. Đọc kết quả ở đó trước khi thay nguồn. Công cụ không tự thay bản dịch của bạn.
- python -X utf8 tools/catalog.py check kiểm tra bảy tệp. Lệnh build lập lại danh mục từ Evidence, ghép bản dịch cũ theo câu gốc, có thể thay thứ tự và phân nhóm. Sao lưu Text trước khi chủ động tái tạo.
- py -3.12 -B tools/font_audit.py lập bảng cmap, cần fontTools, Brotli và ZIP v0.4.2 trên máy. Trình dịch và launcher không cần các thư viện font.

Tài liệu API đối chiếu gồm [TranslationServer](https://docs.godotengine.org/en/stable/classes/class_translationserver.html), [Translation](https://docs.godotengine.org/en/stable/classes/class_translation.html), [Font](https://docs.godotengine.org/en/stable/classes/class_font.html) và [bố cục hằng GDScript của Godot](https://github.com/godotengine/godot/blob/master/modules/gdscript/gdscript_tokenizer_buffer.cpp). Chi tiết bản Defilade được kiểm tra tại máy. Xem [giấy phép DefiladeSE](Runtime/DefiladeSE-LICENSE.txt) và giấy phép font tại Fonts/Fallback.
