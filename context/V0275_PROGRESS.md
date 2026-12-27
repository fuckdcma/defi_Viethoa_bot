# Defilade – tiếp tục Việt hóa v0.1.275

Nguồn delta do anh Tung cập nhật: `34a302106f23f2479962ac802586ffb6253555e1` (2.388 khóa, theo 7 tệp JSON). Nguồn cũ giữ nguyên. Không coi các khóa trống cũ là đã QA hoàn tất.

Ảnh người dùng ngày 26/12: build v0.1.277 (26 Dec 12:20), giao diện còn chữ Anh tại HUD và Cẩm nang; 2 mod đang hiển thị. Cần kiểm tra nguồn/cơ chế nạp bản dịch tương ứng bản chạy thực tế; không khẳng định đã test trong game.

Lô 01: bổ sung 39 giá trị trong `Translated/01_Game.json` (bao gồm nhãn HUD và Cẩm nang từ ảnh), 192/192 giá trị mới `v0.1.275/01_Game.json`, 49/50 giá trị mới `v0.1.275/02_UI.json`. Kiểm tra tập hợp/thứ tự khóa, token định dạng, số dòng mới và khoảng trắng đầu/cuối: đạt cho lô này. Cần tiếp tục Extra, Review, PatchNotes, Custom và rà các khóa cũ còn trống. Ảnh còn cho thấy lỗi runtime có thể thuộc chuỗi ghép hoặc override; cần đối chiếu key cụ thể trước khi sửa toàn cục.

Lô 02 (27/12 giờ VN): bổ sung 421 giá trị cũ 01_Game, sửa 1 nhãn, 116 Extra mới, 251/251 PatchNotes mới, 2/2 Custom mới. Lũy kế cũ 9.049/27.634, delta 610/2.388. Rà 565 khóa cũ 01_Game dạng nhãn/fragment chữ ngắn; 421 giá trị mới được xác định là ngôn ngữ hiển thị hoặc mô tả game, khóa còn lại chưa điền vì tên/mã, cụm thiếu ngữ cảnh, hoặc cần kiểm riêng. Delta Extra đã sàng lọc một phần; vẫn còn nhiều khóa phải rà, bao gồm các chuỗi không lọt bộ lọc. Review mới có nhiều log định dạng, chưa rà hoàn toàn. PatchNotes chứa cả bản v0.1.277 (26/12), dù thư mục tên v0.1.275; không suy ra tất cả UI export tương ứng build runtime. Ba khối changelog ghép từ các dòng dịch tương ứng (0 dòng thiếu). QA: cấu trúc, token printf/brace, newline, khoảng trắng đầu/cuối, NFC, exact key-order, không sửa Source. Chưa kiểm thử trong game. Danh mục chỉnh chính xác: context/batches/V0275_002.json.

Lô 03 (27/12): 722 giá trị cũ mới (272 Game, 34 UI, 53 Missions, 87 Extra, 276 Review), 4 delta Extra mới, 5 sửa delta UI (railhead = ga tiếp vận theo glossary). Tổng cũ 9.771/27.634, delta 614/2.388. Game đã rà 280 khóa dài tiếp theo theo nhóm (lọc trên 40 đến dưới 300 ký tự, có 272 bản dịch; còn nhóm loại dài và phần không lọt lọc); Missions rà hết phần 79 blank tại đầu lượt, 53 bản dịch, 26 còn lại gồm mã/hash/tên riêng, biến `$…` đứng riêng và mảnh ngữ cảnh. Đối chiếu 700 ứng viên case-variant xuyên tệp, chọn thủ công 276 Review và 87 Extra theo nghĩa cụ thể, không áp dụng hàng loạt các mục đa nghĩa/identifier mơ hồ. Review là đối chiếu từ vựng/nhãn, chưa xác minh callsite. Tiếp tục rà các mô tả dài 01_Game ở sau ordinal 2602, các nhãn ngắn có dấu và biến, phần wiki/card và cụm ghép trong 02_UI; chưa cạn queue. JSON key/order, placeholder/biến `$`, tag, dòng mới, khoảng trắng, NFC đã qua QA tĩnh trên nhóm thay đổi; không test runtime. Danh mục chính xác: context/batches/V0275_003.json.

Lô 04: 362 chuỗi mô tả/hướng dẫn/thoại trong 01_Game tiếp theo, 88 giá trị PatchNotes cũ (76 nhóm dòng và 12 khối changelog ghép; còn 4 tên/mã/thuật ngữ giữ nguyên c-ram, mac, menu, SHAHED). Tổng cũ 10.221/27.634, delta 614/2.388. Rà toàn bộ 644 ứng viên văn bản có độ dài 41–299 ký tự theo bộ lọc của lượt này trong 01_Game, tổng dịch 634 (272 + 362); còn 10 chưa điền, lý do chủ yếu là mô tả chi tiết thiết bị nổ không phù hợp hoặc fragment/cần phân biệt ngữ cảnh. Chưa rà hết các chuỗi khác, nhất là chuỗi >299 ký tự, định dạng biến, mảnh có dấu và script-style, vì vậy không tuyên bố hoàn thành. QA tĩnh: key/order, token, biến `$`, newline, tag, edge whitespace, NFC đạt cho lô. Danh mục chính xác: context/batches/V0275_004.json. Chưa test game.

Lô 05: 666 giá trị cũ 01_Game gồm 656 nhãn, trạng thái, tooltip ngắn, thoại vô tuyến từ 794 ứng viên còn thiếu và 10 đoạn văn dài/WIKI còn thiếu từ bộ lọc. 01_Game hiện 6.252/6.656 (404 trống), cũ 10.887/27.634; delta 614/2.388. Đợt 00:11 VN 27/12 lũy kế 2.632 giá trị mới và 6 hiệu đính (cũ +2.259, delta +373). Còn tiếp tục kiểm tra 404 khóa Game, gồm biến/ID/tên riêng, cụm có biến, lời dài/không lọt lọc và mục không dịch được; không suy tất cả là nội bộ. Ưu tiên lượt sau: nhóm 02_UI còn 1.610 trống, 04_Extra cũ còn 9.169, 05_Review cũ còn 5.534, delta Extra còn 1.413 và Review còn 360; phân biệt UI/cụm ghép, báo cáo AI, log/shader theo bằng chứng. Missions cũ 306/332 và PatchNotes cũ 506/510. JSON key/order, placeholder/biến `$`, tag, newline, edge whitespace, NFC: đạt đối với lô. Chưa test game. Danh mục chính xác context/batches/V0275_005.json.

Lô 06 (00:41 VN 27/12): 280 Game cũ (thoại có biến, báo cáo, chuỗi động `{NAME}`, `{DIR}`, `{PLACE}`, `{TEAM}`, mục tiêu mission, giữ chính xác tag và `=`), 141 UI cũ (gồm 35/36 mục Cẩm nang nhiều dòng còn thiếu và 106 nhãn/cụm hiển thị), 1 UI delta (chú ý quy tắc mới BỘ BINH không có UAV một chiều, khác nội dung cũ). Lũy kế cũ 11.308/27.634, delta 615/2.388. Game 6.532/6.656 (124 blank: đã xem toàn bộ 404 còn lại; nhóm tên/mã đơn vị, mẫu chỉ có token, plural suffix chưa rõ, mảnh không rõ callsite và 7 mô tả IED/thiết bị nổ cần giữ). Cẩm nang còn mục ghép wire/mines/tank traps/IED, chứa phần chi tiết thiết bị nổ không thể chuyển toàn mục; cần phân biệt từng subsection nếu có khóa riêng. Các 53 khóa WIKI dạng `số|NHÓM|tên` chưa đặt value vì có dấu hiệu ID điều hướng, không tự đổi. Các giá trị mới đã kiểm key/order, placeholder/brace/$ và BBCode, xuống dòng, khoảng trắng đầu/cuối, NFC, chưa test runtime. Danh mục: context/batches/V0275_006.json.

Lô 07 (01:00 VN 27/12): bổ sung 704 giá trị Extra cũ và 596 Extra delta, tổng 1.300. Gồm nhãn/tooltip, trạng thái và cụm giao diện, báo cáo game/AI có biến; tiếp tục sàng lọc từng nhóm, không coi toàn bộ khóa chưa dịch là mã nội bộ. Lũy kế cũ 12.012/27.634, delta 1.211/2.388; tổng 13.223 giá trị có bản dịch. Extra cũ 2.151/10.616, delta 716/1.533. Key/order, placeholder/tag, newline, edge whitespace, NFC đạt trên toàn bộ lô; chưa test runtime. Danh mục chính xác: context/batches/V0275_007.json.

Lô 08 (01:04 VN 27/12): bổ sung 279 Extra cũ (trạng thái/nhãn, tooltip cấu hình AI, chế độ thử nghiệm, báo cáo giao diện) và 15 Extra delta. Đã sàng lọc thêm 580 ứng viên Extra cũ theo nhóm ordinal 3157–5169 (danh sách lọc văn bản tự nhiên, không phải mọi ordinal); vẫn còn nhóm sau ordinal 5169 và các chuỗi chưa lọt bộ lọc. Lũy kế cũ 12.291/27.634; delta 1.226/2.388; tổng 13.517/30.022. Extra cũ 2.430/10.616; delta 731/1.533. Lượt 00:41 đến checkpoint này +2.016. QA tĩnh key/order, token, newline, edge whitespace, NFC đạt; chưa test trong game. Danh mục chính xác: context/batches/V0275_008.json.

Lô 09 (01:06 VN 27/12): thêm 128 Extra cũ từ nhóm trạng thái, nhãn và thiết lập game, đã sàng lọc thêm danh sách ứng viên văn bản theo ordinal 5175–6099. Cũ 12.419/27.634; delta 1.226/2.388; tổng 13.645/30.022; Extra cũ 2.558/10.616. Lượt 00:41 tổng +2.144 mới. QA tĩnh key/order, token, newline, edge whitespace và NFC đạt, chưa test runtime. Tiếp tục rà nhóm sau 6099 và các khóa không lọt bộ lọc. Danh mục chính xác context/batches/V0275_009.json.

Lô 10 (01:16 VN 27/12): 330 Extra cũ + 43 UI cũ, 4 hiệu đính Bộ tư lệnh mặt trận theo glossary. Đã sàng lọc 660 ứng viên tự nhiên Extra từ ordinal 6100–7535, 360 ứng viên có biến từ ordinal 56–1198 và nhóm UI còn trống đến ordinal 2604/nhãn ngắn đối chiếu xuyên file. Các chuỗi regex, ID điều hướng, tên tài nguyên/riêng và cụm không đủ rõ không thay. Cũ 12.792/27.634; delta 1.226/2.388; tổng 14.018/30.022. Extra cũ 2.888/10.616, UI 2.275/3.701. QA tĩnh key/order, token, số, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_010.json.

Lô 11 (01:20 VN 27/12): 183 Extra cũ, 106 Extra delta, 20 UI cũ, tổng 309 mới. Sàng lọc thêm 700 ứng viên tự nhiên Extra cũ ordinal 7536–9506, 379 nhóm có định dạng trong Extra delta và phần cuối danh sách UI tới 3675. Lũy kế cũ 12.995/27.634, delta 1.332/2.388, tổng 14.327. Extra cũ 3.071/10.616, Extra delta 837/1.533, UI cũ 2.295/3.701. QA tĩnh key/order, số, placeholder, tag, newline, edge, NFC đạt; chưa test game. Danh mục context/batches/V0275_011.json.

Lô 12 (01:22 VN 27/12): 211 Extra cũ và 184 Review cũ (case-variant nhãn có nghĩa rõ, đối chiếu bản dịch 01/02/04 và delta; chưa xác minh callsite). Đã sàng lọc hết 1.754 ứng viên Extra cũ theo bộ lọc text tự nhiên sau ordinal 6099; phần chuỗi theo format đã sàng lọc đến ordinal 1512. Không coi ứng viên chưa chọn là tất cả mã nội bộ; tiếp tục nhóm có biến và nhóm chưa lọt bộ lọc. Lũy kế cũ 13.390/27.634, delta 1.332/2.388, tổng 14.722. Extra cũ 3.282/10.616, Review cũ 469/5.819. QA tĩnh key/order, số, placeholder, tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_012.json.

Lô 13 (01:26 VN 27/12): 272 Extra cũ (184 nhãn ngắn và 88 báo cáo có biến), 13 Extra delta, 1 Review delta (stand đối chiếu 01 và 04 cũ). Rà 884 ứng viên một từ Extra cũ, 151 Extra delta; giữ tên riêng, tên/signage tiếng Ý có thể là tên cửa hàng, phím/codes, định danh, cụm đa nghĩa không chắc. Rà nhóm format đến ordinal 2976; đoạn 1803–2157 chủ yếu các báo cáo test đồng bộ, chưa hoàn tất từng khóa. Cũ 13.662/27.634, delta 1.346/2.388, tổng 15.008/30.022. Extra cũ 3.554/10.616, Extra delta 850/1.533, Review delta 1/360. QA tĩnh key/order, số, placeholder, tag, newline, whitespace, NFC đạt, chưa test runtime. Danh mục context/batches/V0275_013.json.

Lô 14 (01:31 VN 27/12): thêm 317 Extra cũ gồm cảnh báo, báo cáo chiến dịch/AI, trạng thái và lỗi giao diện. Rà nhóm ứng viên format ordinal 2977–7427 (danh sách lọc, không phải mọi ordinal). Cũ 13.979/27.634, delta 1.346/2.388, tổng 15.325/30.022; Extra cũ 3.871/10.616. Lượt 01:11–01:31 tổng +1.680 giá trị, 4 sửa trước đó; QA tĩnh key/order, số, placeholder, tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_014.json. Tiếp tục danh sách format từ ordinal 7428 và nhóm chưa lọt bộ lọc.

Lô 15 (01:34 VN 27/12): 319 Extra cũ, gồm các thông báo chiến dịch, lỗi người chơi, trạng thái và nhãn có biến. Rà 804 ứng viên format từ ordinal 7428 đến 10616; nhóm báo cáo test đồng bộ và thao tác/mã không hiển thị, cụm thiếu ngữ cảnh chưa điền. Cũ 14.298/27.634, delta 1.346/2.388, tổng 15.644/30.022 (52,1%). Extra cũ 4.190/10.616. Lượt 01:11 tổng +1.999 bản dịch và 4 sửa. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_015.json. Vẫn cần rà nhóm dài, dòng bắt đầu [, các dạng chưa lọt bộ lọc, Review và UI còn thiếu; không tuyên bố hoàn thành.

Lô 16 (01:36 VN 27/12): 3 chuỗi Game cũ, 2 mô tả AI Extra cũ; tổng mới trong lượt +2.004, 4 hiệu đính. Cũ 14.303/27.634, delta 1.346/2.388, tổng 15.649/30.022 (52,1% số khóa). Đối chiếu đầy đủ 14 tệp trên main trước lô với Source cũ pin dfc28a04bafe1feef28fb1a3cd4eb4897f728272 và delta pin 34a302106f23f2479962ac802586ffb6253555e1: số khóa và thứ tự khớp tất cả. Kiểm tương tự trên 2 tệp thay đổi trong lô, số, token, newline, edge, NFC đạt. Chưa test runtime. Danh mục context/batches/V0275_016.json. Đây là tỷ lệ value đã điền, không phải tỷ lệ chữ hiển thị trong game. Còn rà nhóm chưa lọt bộ lọc, đặc biệt chuỗi bracket/format/cụm, Review và UI; giữ riêng các ID/tên chưa xác minh và các đoạn kỹ thuật không dịch.

Lô 17 (01:44 VN 27/12): 280 giá trị mới, 7 UI cũ + 5 Extra cũ (BBCode có chữ hiển thị), 210 Review cũ và 58 Review delta (trạng thái phòng chờ/kết nối, phát lại, lưu/nạp, nhiệm vụ và lỗi báo cáo; giữ tag log nguyên văn, không khẳng định hiện trong UI). Rà 39 chuỗi bracket UI, 6 Extra, 281 Review cũ trong nhóm campaign/load/lobby/mission/net/quickmatch/replay/report/saves/solosplit/mpsplit, 59 Review delta nhóm tương tự; các template chỉ biến/thẻ, mã tên phương tiện/phím, thông số test và token plural chưa xác minh giữ nguyên. Tổng cũ 14.525/27.634, delta 1.404/2.388; tổng 15.929/30.022. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt. Danh mục context/batches/V0275_017.json; chưa test game.

Lô 18 (01:47 VN 27/12): thêm 191 Review cũ và 108 Review delta, gồm thông báo tiến độ các chế độ Phòng thủ, Chinh phục, RTS, sự kiện, kết nối và trạng thái AI; giữ nguyên tag log, không coi tất cả là UI runtime. Sàng lọc 260 ứng viên bracket theo nhóm mode/gameplay Review cũ và 156 nhóm bracket delta ngoài nettest chưa điền ở đầu lô. Các thông số test, mẫu chỉ token, mã và đoạn thiếu ngữ cảnh hoặc kỹ thuật vũ khí không điền. Tổng cũ 14.716/27.634, delta 1.512/2.388, tổng 16.228/30.022; Review cũ 870/5.819, delta 167/360. QA tĩnh key/order, token/tag, số, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_018.json.

Lô 19 (01:48 VN 27/12): thêm 342 Review cũ, trong đó 114 case variant theo đối chiếu nguồn khác, 228 từ đơn nghĩa rõ ở nhóm nhãn/trạng thái/giao diện/hậu cần. Đã sàng lọc 1.367 khóa dạng chữ đơn (có thể gồm gạch nối), không đổi CamelCase, tên riêng, viết tắt và định danh có dấu hiệu code. Callsite chưa kiểm được, không tuyên bố giá trị nào chắc chắn xuất hiện trong game. Tổng cũ 15.058/27.634, delta 1.512/2.388, tổng 16.570/30.022; Review cũ 1.212/5.819. QA tĩnh key/order, token/số, newline, whitespace, NFC đạt. Danh mục context/batches/V0275_019.json.

Lô 20 (01:51 VN 27/12): 183 Review cũ, 22 UI cũ. Review sàng lọc 143 báo cáo frontgen, mapgen, bridge, loadprogress và tương tự, 128 nhóm trợ cứu, trạng thái trận, kỹ thuật giao diện; chọn thông báo có ngữ nghĩa rõ, không đổi các test mô phỏng nội bộ. UI: đối chiếu 53 mảnh có nguồn đầy đủ đã dịch xuyên tệp, 116 chuỗi dấu/cụm, 38 chuỗi nhiều dòng; chọn mảnh nội dung/nhãn/điều khiển game có nghĩa rõ, giữ code/tag/tên; không thay khối IED ghép. Cũ 15.263/27.634, delta 1.512/2.388, tổng 16.775/30.022. UI cũ 2.324/3.701, Review cũ 1.395/5.819. QA tĩnh key/order, token/tag, số, newline, whitespace, NFC đạt, chưa test runtime. Danh mục context/batches/V0275_020.json.


Lô 21 (01:55 VN 27/12): thêm 120 Extra delta, trạng thái/báo cáo và nhãn rõ nghĩa, giữ token nguyên vẹn. Sàng lọc 507 ứng viên còn trống, không điền test/mã hoặc cụm thiếu ngữ cảnh. Cũ 15.263/27.634, delta 1.632/2.388, tổng 16.895/30.022; Extra delta 970/1.533. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_021.json.

Lô 22 (02:01 VN 27/12): thêm 298 giá trị gồm Game cũ 2, UI cũ 81, Extra cũ 166, Review cũ 44, Extra delta 3, Review delta 2. Rà 374 mảnh có dấu/whitespace của Extra cũ, 98 chuỗi multiline, 315 mẫu format UI, 166 ứng viên đối chiếu chữ hoa/thường, dấu cuối và whitespace xuyên tệp. Chọn nghĩa rõ, giữ nguyên mã/shader và các mảnh không có căn cứ; không suy diễn toàn bộ là nội dung hiển thị. Cũ 15.556/27.634, delta 1.637/2.388, tổng 17.193/30.022. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_022.json.

Lô 23 (02:03 VN 27/12): thêm 278 giá trị gồm Game cũ 25, Extra cũ 189, UI cũ 59, Review delta 5. Rà toàn bộ Game/Missions/PatchNotes còn trống, 987 Extra và 356 UI dạng token, 475 mảnh UI tự nhiên, 403 Review ngoài bracket, toàn bộ Review delta còn trống; thêm các nhãn chương hướng dẫn 01–11, báo cáo, mảnh wiki rõ nghĩa. Tên riêng, mã trang dạng 10|BASES|..., ID/test/shader, mảnh chưa đủ ngữ cảnh và khối kỹ thuật vũ khí giữ nguyên. Cũ 15.829/27.634, delta 1.642/2.388, tổng 17.471/30.022. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_023.json.

Lô 24 (02:03 VN 27/12): thêm 271 Extra cũ, chủ yếu thông báo lỗi tài nguyên/hoạt ảnh bằng ngôn ngữ tự nhiên (không đổi mã nguồn/shader), báo cáo mạng, nhãn AI ECHELON, mô tả cài đặt game và trạng thái. Rà bổ sung nhóm mảnh natural từ danh sách 1.857 còn trống sau lô 23, cụ thể 500 ứng viên thứ tự 2209–5373 (danh sách lọc). Cũ 16.100/27.634, delta 1.642/2.388, tổng 17.742/30.022. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_024.json.

Lô 25 (02:05 VN 27/12): thêm 335 Extra cũ, bao gồm thông báo lỗi hoạt ảnh/tải bản lưu, trạng thái đơn vị, kết nối, nhãn nhiệm vụ và báo cáo bằng chữ tự nhiên. Sàng lọc 450 ứng viên trong phần natural ordinal 5375–6997, chọn câu có nghĩa rõ; không dịch tên file mô hình, mã định danh, chuỗi chỉ số/format, hay đoạn kỹ thuật không phù hợp. Cũ 16.435/27.634, delta 1.642/2.388, tổng 18.077/30.022 (60,2% số khóa). QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_025.json. Tiếp tục nhóm natural Extra từ ordinal 6981 trở đi và nhóm Review/UI còn trống; phân loại theo bằng chứng, không coi tất cả trống là nội bộ.

Lô 26 (02:15 VN 27/12): thêm 652 Extra cũ từ 812 ứng viên natural còn trống trong ordinal 6981–10616. Việt hóa trạng thái, lỗi tài nguyên/hoạt ảnh, kết nối, báo cáo trận và ghi chú người dùng có thể gặp; giữ nguyên tên model/ID, code, shader, biến, đoạn kỹ thuật vũ khí và mảnh không xác định. Cũ 17.087/27.634, delta 1.642/2.388, tổng 18.729/30.022; Extra cũ 5.810/10.616. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_026.json.

Lô 27 (02:16 VN 27/12): thêm 330 Extra cũ, báo cáo/nhãn có biến, nhóm từ ordinal 56–1132 gồm 500 ứng viên format đã rà. Mẫu chỉ số dạng key=value, shader, token trần và đoạn thiếu nghĩa hoặc kỹ thuật không dịch. Cũ 17.417/27.634, delta 1.642/2.388, tổng 19.059/30.022, Extra cũ 6.140/10.616. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_027.json.

Lô 28 (02:20 VN 27/12): thêm 491 Extra cũ, rà tiếp 750 ứng viên format ordinal 1133–2969, ưu tiên trạng thái và thông báo trò chơi, lệnh/hộp tin/ lỗi bằng chữ tự nhiên; nhóm ellipsis test đối chiếu host/joiner chỉ chọn phần nghĩa rõ, giữ mẫu đo/ID/chuỗi kỹ thuật hoặc thiếu ngữ cảnh. Cũ 17.908/27.634, delta 1.642/2.388, tổng 19.550/30.022, Extra cũ 6.631/10.616. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test runtime. Danh mục context/batches/V0275_028.json.

Lô 29 (02:24 VN 27/12): thêm 600 Extra cũ, sàng lọc 750 ứng viên format ordinal 2970–7949; trạng thái chế độ SINH TỒN/TÌM VÀ DIỆT/CHINH PHỤC/PHÒNG THỦ, tiếp tế, lỗi đồ họa/hoạt ảnh, báo cáo mạng. Chừa các chuỗi code, ID, template số thuần, đoạn kỹ thuật không phù hợp và cụm chưa rõ. Cũ 18.508/27.634, delta 1.642/2.388, tổng 20.150/30.022 (67,1% số khóa); Extra cũ 7.231/10.616. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_029.json.

Lô 30 (02:27 VN 27/12): thêm 402 Extra cũ, sàng lọc 460 ứng viên format cuối ordinal 7950–10597, kết thúc lượt rà danh sách format có chữ 2.460 ứng viên (không phải toàn bộ 4.806 khóa trống ban đầu). Chọn thông báo chế độ, nguồn lực, trạng thái trận, báo cáo mạng/lỗi rõ nghĩa. Chừa mẫu code/ID/biến thuần, các trường thống kê nội bộ, mô tả kỹ thuật không phù hợp và mảnh chưa rõ. Cũ 18.910/27.634, delta 1.642/2.388, tổng 20.552/30.022 (68,5% số khóa); Extra cũ 7.633/10.616. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_030.json.

Lô 31 (02:31 VN 27/12): thêm 248 Extra delta sau rà đầy đủ 560 khóa còn trống, gồm báo cáo AI, thông báo có biến, trạng thái, lỗi và mảnh chữ đủ rõ. Giữ nguyên biển hiệu/tên riêng tiếng Ý khi chưa xác định là nhãn dịch được, mã bản đồ, shader/code, token trần, mảnh thiếu ngữ cảnh hay kỹ thuật vũ khí. Cũ 18.910/27.634, delta 1.890/2.388, tổng 20.800/30.022; Extra delta 1.221/1.533. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_031.json.

Lô 32 (02:32 VN 27/12): thêm 246 Review cũ sau khi sàng lọc 203 ứng viên tag báo cáo mode/graphics/network/replay/mission/đường đi, 122 tag hiệu ứng/ghi video/tài nguyên/địa hình. Giữ nguyên tag và mã/định danh, không dịch đoạn kỹ thuật không phù hợp, mẫu biến thuần. Cũ 19.156/27.634, delta 1.890/2.388, tổng 21.046/30.022 (70,1% số khóa); Review cũ 1.685/5.819. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_032.json.

Lô 33 (02:34 VN 27/12): thêm 99 giá trị gồm Review cũ 69, Review delta 23, UI cũ 2, Extra cũ 5. Rà 79 Review delta có tag, 122 ứng viên Review cũ thuộc nhóm hoạt ảnh/đơn vị/đường đi, 63 biến thể đối chiếu xuyên tệp; giữ tag, ID và các mẫu test/kỹ thuật không phù hợp. Cũ 19.232/27.634, delta 1.913/2.388, tổng 21.145/30.022 (70,4%). QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_033.json.

Kiểm toàn bộ sau lô 33 (02:35 VN 27/12): đọc lại 14 JSON từ main, đối chiếu key và thứ tự với hai pin nguồn, kiểm khóa trùng bằng cả scan raw key và JSON parse: 30.022/30.022 khóa khớp, không trùng, 21.145 đã điền, còn 8.877 trống. Đã lập danh mục từng khóa trống tại `context/V0275_REMAINING_AUDIT.json` (ordinal, nhóm sàng lọc, key), phân biệt dấu hiệu mã/shader, tên file, chỉ số/biến, test tag, định danh nghi ngờ và nhóm chữ tự nhiên cần kiểm. Đây là phân nhóm sơ bộ theo cú pháp, không kết luận một nhóm chắc chắn không xuất hiện trong game, không cộng vào số dịch. Tiếp tục ưu tiên 1.792 natural/other, 1.117 format text, 1.825 từ đơn chưa xác định, 718 tagged human; xử lý các trường hợp rõ, ghi riêng ID/tên/mã theo bằng chứng. Chưa test game.

Lô 34 (02:44 VN 27/12): thêm 204 UI cũ, sàng lọc lại 636 khóa nhóm natural/other + format text trong danh mục còn trống. Chọn các mảnh Wiki/nhãn điều khiển, báo cáo rõ nghĩa, nhãn bảng AI với tiền tố cm_/hull_/man_ giữ nguyên và lỗi/tấm hiệu ứng có chữ. Tên người/tài nguyên, định danh/mã nguồn, đoạn thiếu căn cứ hoặc kỹ thuật vũ khí giữ nguyên. Cũ 19.436/27.634, delta 1.913/2.388, tổng 21.349/30.022; UI cũ 2.670/3.701. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_034.json.

Lô 35 (02:48 VN 27/12): thêm 420 giá trị, Extra cũ 418 từ 686 ứng viên chữ tự nhiên còn trống không chứa định dạng printf, Game cũ 2 thông báo rõ nghĩa; chọn trạng thái/lỗi, mảnh báo cáo, mô tả AI và điều chỉnh game. Giữ các tên/định danh, đường dẫn, shader, đoạn kỹ thuật không phù hợp và nhóm thiếu ngữ cảnh. Cũ 19.856/27.634, delta 1.913/2.388, tổng 21.769/30.022; Extra cũ 8.056/10.616, Game cũ 6.564/6.656. QA tĩnh key/order, số, placeholder/tag, newline, whitespace, NFC đạt; chưa test game. Danh mục context/batches/V0275_035.json.

Lô 36 (27/12 VN): thêm 196 chuỗi Extra cũ định dạng log/trạng thái đọc được; Cũ 20.052/27.634, delta 1.913/2.388, tổng 21.965/30.022; Extra cũ 8.252/10.616. QA tĩnh không lỗi khóa/thứ tự/placeholder/xuống dòng/biên; chưa test game. Danh mục context/batches/V0275_036.json.

Lô 37 (27/12 VN): thêm 178 chuỗi Review cũ đọc được (log giao diện, bản đồ, âm thanh, hiệu năng, lỗi), 59 Extra v0.1.275 (nhãn địa hình/biển hiệu chung tiếng Ý và tiếng Anh; chưa có ảnh cảnh xác minh biển hiệu). Cũ 20.230/27.634, delta 1.972/2.388, tổng 22.202/30.022; Review cũ 1.932/5.819; Extra delta 1.280/1.533. QA tĩnh không lỗi khóa/thứ tự/placeholder/xuống dòng/biên; chưa test game. Danh mục context/batches/V0275_037.json.

Lô 38 (27/12 VN): thêm 327 chuỗi Review cũ có dấu thử nghiệm mạng/phần mềm, chủ yếu đồng bộ giao diện, kết nối, bản đồ, hoạt ảnh, âm thanh, lỗi trạng thái. Đây là bản dịch log thử nghiệm, không phải 327 câu thoại hoặc nhãn người chơi. Cũ 20.557/27.634, delta 1.972/2.388, tổng 22.529/30.022; Review cũ 2.259/5.819. QA tĩnh không lỗi khóa/thứ tự/placeholder/xuống dòng/biên; chưa test game. Danh mục context/batches/V0275_038.json.

Lô 39 (27/12 VN): thêm 18 Review delta + 1 UI cũ, chỉnh 4 giá trị cũ để đồng bộ nguồn trùng giữa hai phiên bản. Tổng cũ 20.558/27.634; delta 1.990/2.388; tổng 22.548/30.022 (75,10%), trong đó 18 giá trị nguyên văn (không tính là câu đã dịch sang tiếng Việt), còn 7.474 trống. Review delta 215/360. Đối chiếu đủ 14 tệp với nguồn gốc đã ghim: 30.022 khóa, đúng thứ tự, không trùng khóa; 0 lỗi token/xuống dòng/biên/NFC. 118 cờ số được đối chiếu, không phát hiện sai lượng. Chưa test game. Danh mục context/batches/V0275_039.json; phân loại còn trống: context/V0275_REMAINING_AUDIT.json; báo cáo QA: context/V0275_STATIC_QA.json.

Lô 40 (27/12 VN): thêm 21 chuỗi Extra cũ (nhãn/cụm trạng thái và điều khiển công cụ thử), sửa 3 giá trị BIOME theo glossary và lobby = phòng chờ. Tổng cũ 20.579/27.634, delta 1.990/2.388, tổng 22.569/30.022 (75,17%), trong đó 18 giá trị trùng nguyên văn; còn 7.453 khóa trống. Hai đoạn hướng dẫn dài chỉ đổi thuật ngữ, lượng số và token giữ nguyên như bản trước đã kiểm. Cập nhật kiểm kê và QA tĩnh. Chưa test game. Danh mục context/batches/V0275_040.json.

Lô 41 (27/12 VN): thêm 82 chuỗi Review cũ có dấu thử phần mềm (benchmark, thao tác menu, trạng thái xây dựng, quân y, lỗi/UI). Cũ 20.661/27.634, delta 1.990/2.388, tổng 22.651/30.022 (75,45%), còn 7.371 khóa trống; 18 giá trị trùng nguyên văn. Review cũ 2.341/5.819. QA tĩnh lô này 0 lỗi. Chưa test game. Danh mục context/batches/V0275_041.json; cập nhật phân loại còn lại và báo cáo tĩnh.

Lô 42 (27/12 VN): hiệu đính 16 nhãn/tham chiếu POP SMOKE/SMOKE OUT thành THẢ KHÓI/ĐÃ THẢ KHÓI xuyên 01_Game, 02_UI, Extra và PatchNotes, cập nhật glossary; không tăng số khóa. Số lượng vẫn 22.651/30.022 (75,45%), 7.371 trống. Kiểm token/dòng mới/biên/NFC đạt; đoạn 01_Game 6118 giữ nguyên toàn bộ chữ số từ bản đã đối chiếu. Danh mục context/batches/V0275_042.json.

Lô 43 (27/12 VN): Thêm 9 khóa UI/Extra cũ có căn cứ (nhãn ghép, email, khu giam giữ, tấm hiệu ứng và trạng thái); sửa 9 khóa, đặc biệt trang MINDS và nhãn THINKING SPEED là XỬ LÝ AI / TỐC ĐỘ XỬ LÝ AI căn cứ mô tả trang. Cũ 20.670/27.634, delta 1.990/2.388, tổng 22.660/30.022. Còn 7.362 trống. QA tĩnh lô mới không lỗi, chưa test runtime. Danh mục context/batches/V0275_043.json.

Lô 44 (27/12 VN): Thêm 18 chuỗi Extra delta về trạng thái mô phỏng và 12 UI cũ (chuỗi mẫu giao diện, mô tả đồ họa, nhãn hiệu ứng). Không đổi định danh shader/tệp, không dịch tên riêng hoặc mã. Cũ 20.682/27.634, delta 2.008/2.388, tổng 22.690/30.022; còn 7.332 trống. QA tĩnh lô này đạt, chưa test game. Danh mục context/batches/V0275_044.json.

Lô 45 (27/12 VN): Sàng lọc 589 chuỗi Extra cũ định dạng còn lại, thêm 61 log đọc được (hiệu ứng, bản đồ, đồng bộ, hoạt ảnh, báo lỗi UI) và sửa 3 chỗ giờ H → giờ G theo thuật ngữ đã duyệt. Giữ các trường key=value, mẫu định dạng, tên tệp và phần thiếu ngữ cảnh. Cũ 20.743/27.634, delta 2.008/2.388, tổng 22.751/30.022; còn 7.271 trống. QA tĩnh lô này không lỗi, chưa test game. Danh mục context/batches/V0275_045.json.

Lô 46 (27/12 VN): Hiệu đính 40 khóa UI/cẩm nang/changelog theo nguồn: TRAIN AMBULANCE thực tế mua xe, TRAIN MEDEVAC huấn luyện người tải thương; đồng nhất nhãn marksman với mô tả vai trò, dùng UAV gọn như thuật ngữ QĐND, rút gọn các nhãn HUD mà không đổi nghĩa. Cập nhật glossary với nguồn cách gọi và bằng chứng cẩm nang. Không tăng số khóa: 22.751/30.022; còn 7.271 trống. QA tĩnh đạt, độ rộng thực tế chưa test. Danh mục context/batches/V0275_046.json.

Lô 47 (27/12 VN): Rà 345 chuỗi nettest chưa nằm trong bộ lọc host/joiner/UI trước đó và nhóm đầu tệp có khoảng trắng/ngoặc; thêm 227 bản dịch Review (log kiểm tra phần mềm, UI, kết nối, chọn đơn vị, bản đồ, hoạt ảnh), chỉnh 6 tham chiếu nút theo UI đang dùng. Không tính log thành câu thoại. Cũ 20.970/27.634, delta 2.008/2.388, tổng 22.978/30.022 (76,54%), còn 7.044. QA tĩnh đạt, chưa test runtime. Danh mục context/batches/V0275_047.json.

Lô 48 (27/12 VN): Thêm 101 log Review về đồng bộ hình ảnh, âm thanh, đơn vị, bảng điều khiển, công trình và thao tác người chơi. Hiệu đính 9 tham chiếu DOANH TRẠI TRONG HẦM giữa Review và ghi chú cập nhật v0.1.277. Cũ 21.071/27.634, delta 2.008/2.388, tổng 23.079/30.022, còn 6.943; 18 giá trị giữ nguyên văn. QA tĩnh đạt; số 1,500 → 1.500 trong changelog đã kiểm trước, chỉ thay thuật ngữ. Chưa test runtime. Danh mục context/batches/V0275_048.json.

Lô 49 (27/12 VN): Nguồn đối chiếu độc lập v0.1.275 Build 27672840: 475 khóa trống có khớp chính xác và vị trí script/UI; +48 bản dịch, 2 sửa thuật ngữ, 23.127/30.022. Giữ hàng đợi 427 khớp chưa xử lý, không khẳng định hiển thị thực tế. QA tĩnh đạt; chưa thử trong game. Danh mục context/batches/V0275_049.json.

Lô 50 (27/12 VN): +8 bản dịch, 1 sửa thuật ngữ trực tiếp từ callsite; 23.135/30.022. Đối chiếu toàn bộ POT: 10.445 khóa độc nhất khớp chính xác; 1.991 không khớp exact gồm 102 khớp sau chuẩn hóa, 1.135 nằm trong khóa dài, 754 chưa có khớp trực tiếp. 479/754 là cue radio; đã tạo bản nháp bổ sung 479 mục tách riêng, không cộng vào 30.022 và chưa xác minh audio/runtime. QA tĩnh đạt. Danh mục context/batches/V0275_050.json.

Lô 51 (27/12 VN): Chốt đợt đối chiếu: 23.135/30.022 có giá trị (77,06%), gồm 20 giá trị giữ nguyên, 23.115 khác nguồn, 6.887 trống. Từ đầu đợt +484 giá trị trong nguồn chính; 479 mục radio bổ sung ở tệp ngữ cảnh riêng, không cộng vào tiến độ. Đọc lại 14/14 đích và 14/14 nguồn đã pin; khóa/thứ tự/không trùng đúng, QA placeholder/tag/newline/edge/NFC 0 lỗi, 118 cờ số cũ không đổi. Không thử runtime. Danh mục context/batches/V0275_051.json.

Lô 52 (27/12 VN): Thêm bản nháp riêng 73 chuỗi UI/campaign/patch caption từ nhóm no-direct ngoài nguồn user, QA token và cạnh chuỗi đạt. Nguồn chính không đổi 23.135/30.022. Bổ sung tổng 552 mục ngoài 30.022, chưa xác minh import/runtime. Danh mục context/batches/V0275_052.json.

Lô 53 (27/12 VN): Phát hiện 52 nhóm UI tách mảnh câu trong nguồn người dùng, 49 nhóm khớp đầy đủ với câu trong POT v0.1.275. Đã dịch thêm 36 phân mảnh UI, sửa 59 mảnh theo cả câu và 2 nhãn CTRL+CLICK/DRAG; tổng 23.173/30.022. QA cấu trúc đạt, chưa thử runtime. Bảng đối chiếu mảnh câu riêng. Danh mục context/batches/V0275_053.json.

Lô 54 (27/12 VN): Dịch thêm 125 log đối chiếu máy chủ/máy khách (UI, điều khiển đơn vị, đồng bộ map, xây dựng, trạng thái hoạt ảnh và kết nối); giữ tag, nhãn điều khiển khớp 01_Game, mã tham số và số. Tổng 23.298/30.022; QA tĩnh đạt, không phải số câu thoại và chưa thử runtime. Danh mục context/batches/V0275_054.json.

Lô 55 (27/12 VN): Dịch thêm 100 log Review về điều khiển, trạng thái xe/binh sĩ, đồng bộ tầng nhà, xây dựng, tù binh, hệ thống tiếp tế và tạo tiểu đội. Giữ mã, số, placeholder và thuật ngữ ĐỘT KÍCH ĐÔ THỊ. Tổng 23.398/30.022, QA tĩnh đạt, chưa kiểm runtime. Danh mục context/batches/V0275_055.json.

Lô 56 (27/12 VN): Dịch thêm 99 log mạng về giao diện, điều khiển phương tiện, xây dựng, hiệu ứng, lựa chọn và các kiểm thử SKIP/PASS. Giữ mã dòng lệnh game và thuật ngữ nhãn. Tổng 23.497/30.022; QA tĩnh đạt, chưa thử runtime. Danh mục context/batches/V0275_056.json.

Lô 57 (27/12 VN): Dịch thêm 51 báo cáo kiểm thử mạng về thao tác, đường hầm, trạng thái SKIP/FAIL, bản đồ và lựa chọn, không đổi mã kiểm thử. Tổng 23.548/30.022; kiểm kỹ cấu trúc đạt, chưa test runtime. Danh mục context/batches/V0275_057.json.

Lô 58 (27/12 VN): Dịch thêm 19 khóa có callsite: tường bê tông/campaign note, trạng thái khẩu đội được xác định (đối chiếu Radar has fixed a battery...), tên chế độ, nhãn công sự và mô tả tính cách AI trong game. Tổng 23.567/30.022. Giữ mã nội bộ, không thêm hướng dẫn thực tế. QA tĩnh đạt. Danh mục context/batches/V0275_058.json.

Lô 59 (27/12 VN): Dịch thêm 18 nhãn/trạng thái có bằng chứng callsite, gồm tỷ lệ trận, tên loại xe/robot, cấu trúc sở hữu UI và thông báo chiến dịch. Tổng 23.585/30.022. Đã xem từng 380 khóa exact còn trống: 354 đề nghị giữ nguyên dạng nguồn theo chứng cứ tên/model, phím, định dạng, mã; 26 chưa giải quyết (12 mơ hồ, 5 xung đột ngữ cảnh/nối chuỗi, 9 nội dung nhạy cảm). Không tính 354 thành bản dịch; không chứng minh không hiển thị. Vẫn tiếp tục 6.437 khóa trống và phần nguồn không exact. QA tĩnh đạt. Danh mục context/batches/V0275_059.json.

Lô 60 (27/12 VN): Đối chiếu trọn câu UI theo callsite: +51 mảnh còn thiếu, hiệu đính 57 mảnh để ghép câu tự nhiên, sửa nghĩa group=độ tản mát đạn trong chỉ số game và các hướng dẫn đồ họa. Tổng 23.636/30.022. 46/52 nhóm mẫu đã có bản Việt đủ từng mảnh; 3 nhóm thiếu mảnh nguồn, 3 nhóm mô tả drone/IED chưa xử lý. QA tĩnh đạt. Danh mục context/batches/V0275_060.json.

Lô 61 (27/12 VN): Dịch thêm 117 log mô phỏng game về hoạt ảnh, camera, công sự, di chuyển/đón quân, sửa chữa, UI và hiệu năng. Sửa thứ tự placeholder sau QA và không điền dòng nguyên văn. Tổng 23.753/30.022; kiểm tĩnh đạt, chưa test runtime. Danh mục context/batches/V0275_061.json.

Lô 62 (27/12 VN): Đối chiếu ngược các câu POT không exact: 115 nguyên câu ghép từ các mảnh nguồn user, 113 có bản Việt đủ; 2 còn mảnh nhạy cảm chưa dịch. 113 bản ghép không phải bản dịch mới; QA token/tag/newline đạt, 5 cờ số là cách viết số thập phân/chữ đã kiểm. Còn 639 không có khớp đầy đủ: 479 radio và 146 bản nháp UI/tutorial (73 mới lượt này), 14 mã/đường dẫn/đơn vị cần giữ nguyên. Tổng 625 bản nháp ngoài nguồn chính. Không cộng vào 23.753/30.022, chưa xác minh import/runtime. Danh mục context/batches/V0275_062.json.

Lô 63 (27/12 VN): Dịch thêm 132 log Review về xử lý AI, quân y, điều hướng, vật lý/hoạt ảnh, hiển thị, báo lỗi, người chơi, hệ thống đối thoại và cấu trúc. Kiểm placeholder phát hiện một dòng thứ tự sai và sửa trước khi ghi. Tổng 23.885/30.022. QA tĩnh đạt. Danh mục context/batches/V0275_063.json.

Lô 64 (27/12 VN): Thêm 111 giá trị Extra/Review cũ và delta: trạng thái điều khiển hầm, giao diện hiển thị, mô phỏng tuyến đường, hiệu năng và AI game. QA giữ cú pháp bracket/placeholder, sửa một dòng thứ tự biến. Tổng 23.996/30.022 (79,93%). Chưa test runtime. Danh mục context/batches/V0275_064.json.

Lô 65 (27/12 VN): Thêm 24 trạng thái/chuỗi hiển thị chẩn đoán Extra có nghĩa (điểm tiếp tế, quân số, hoạt ảnh, UI và công sự), giữ nguyên mã biến/placeholder. Tổng 24.020/30.022 khóa điền, vượt 80%; các mục giữ nguyên văn và log không đồng nghĩa câu thoại hoặc độ phủ game. QA tĩnh đạt. Danh mục context/batches/V0275_065.json.

Lô 66 (27/12 VN): Chốt đợt: 24.020/30.022 khóa có giá trị (80,01%), 23.999 khác nguồn, 21 giữ nguyên, 6.002 trống. Từ đầu đợt +885 giá trị nguồn chính, 116 hiệu đính, 625 bản nháp ngoài nguồn chính, 113 câu nguyên văn ghép từ mảnh đã dịch không tính là mới. Đọc lại 14/14 đích và 14/14 nguồn pin; raw key và thứ tự đúng, 0 lỗi placeholder/tag/newline/edge/NFC, 117 cờ số cũ (giảm 1, không thêm mới). Không test trong game. Danh mục context/batches/V0275_066.json.

Lô 67 (27/12 VN): Đính chính số hiệu đính từ ledger từng lô: 116 (59 ở lô 53 + 57 ở lô 60), không phải 176. Số khóa đã điền 24.020, 6.002 trống, 625 nháp riêng không đổi. Danh mục context/batches/V0275_067.json.

Lô 68 (27/12 VN): Đối chiếu 104 câu/nhãn có bản Việt khác nhau giữa nguồn cũ và delta v0.1.275 theo dòng exact; chuẩn hóa 23 khóa dài UI (101+ dòng sửa), gồm ARMY FULL, NO MEN, TỰ DO, VỪA/TRUNG BÌNH, CÔNG SỰ PHÒNG THỦ, TẠO BẢN ĐỒ và cách gọi quân số. Không cộng khóa mới; giữ 24.020/30.022. QA token/tag/newline đạt; 7 cờ số địa phương cũ giữ nguyên, chỉnh thứ tự số ở hai khóa theo nguồn. Danh mục context/batches/V0275_068.json.

Lô 69 (27/12 VN): Đối chiếu 30 key đa nghĩa theo msgctxt của POT và callsite, đề xuất 51 override theo vị trí vẽ riêng trong tệp dữ liệu (chưa biết importer của anh có hỗ trợ). Sửa WHEEL=CUỘN CHUỘT theo 7 mục hướng dẫn, COMMS=HÀO GIAO THÔNG, HOME=Ở CĂN CỨ theo dossier; UNDER=THẤP là nhãn game. +1, 3 hiệu đính; tổng 24.021/30.022. Không sửa loader hoặc game, chưa thử runtime. Danh mục context/batches/V0275_069.json.

Lô 70 (27/12 VN): Hiệu đính thêm 8 khóa (NO MEN là thiếu quân theo thời gian chờ, not enough space thuộc save_store, một nhãn xe). Tách 1.237 key POT normalized/embedded theo dòng nguồn/đích đối chiếu; 1.226 giá trị render candidate, 3 giữ tên/viết tắt, 8 chi tiết mìn/IED chưa xử lý. Đây là đối chiếu/ghép từ bản dịch hiện có và 19 mẩu được rà, KHÔNG cộng vào số dịch chính. Tổng 24.021/30.022; chưa test game. Danh mục context/batches/V0275_070.json.

Lô 71 (27/12 VN): Tạo danh mục candidate riêng theo 12.436 key unique POT đúng v0.1.275: 12.022 khác EN, 379 giữ nguyên dạng nguồn/giá trị tương tự, 35 unresolved; 0 lỗi token/tag/newline/edge/NFC trên ứng viên, 96 cờ số đã phân loại. 5 shard JSON và manifest; không phải độ phủ runtime, không tính vào 24.021/30.022. Ghi chú rủi ro ghép câu, ngữ cảnh và hậu tố số nhiều theo kiến trúc mod cộng đồng; không sửa loader. Danh mục context/batches/V0275_071.json.

Lô 72 (27/12 VN): Dịch thêm 65 log đồng bộ hiển thị máy chủ/máy khách: hiệu ứng mô hình, trạng thái ẩn/hiện, thông báo cận cảnh, UAV trinh sát trong game và nhãn thao tác. QA kiểm thứ tự thông số BMP-3 100 mm và placeholder. Tổng 24.086/30.022. Không thử runtime. Danh mục context/batches/V0275_072.json.

Lô 73 (27/12 VN): 66 nhật ký thử nghiệm hiển thị, trạng thái lệnh và hoạt ảnh trong trò chơi; kiểm tra placeholder, số, khoảng trắng và nguồn Danh mục context/batches/V0275_073.json.

Lô 74 (27/12 VN): Đối chiếu 75 bản ghi Cẩm nang: 75 danh mục, 64 nhãn Việt, 11 danh xưng/mã; thêm bằng chứng giữ nguyên 839 khóa dạng literal hoặc bản ghi, không gộp vào số đã dịch Danh mục context/batches/V0275_074.json.

Lô 75 (27/12 VN): 44 dòng nhật ký trạng thái, hiển thị và đồng bộ trong game; ghi riêng 15 ứng viên chuỗi máy có thể mất khớp regex nếu dịch trước tầng parser, chưa xác nhận runtime Danh mục context/batches/V0275_075.json.

Lô 76 (27/12 VN): 1 nhãn %d OFF theo mẫu hiệu năng; giữ SPEARHEAD (tên AI), TX/AR (nhãn viết tắt chưa đủ ngữ cảnh mở rộng). Danh mục hiển thị cập nhật 12.023 bản Việt khác nguồn, 382 giữ nguyên và 31 mục chờ; chưa thử runtime Danh mục context/batches/V0275_076.json.

Lô 77 (27/12 VN): Đồng bộ tiêu đề Cẩm nang 'rifle squad' và 'supply lorry' với nhãn TIỂU ĐỘI BỘ BINH và XE TẢI TIẾP TẾ; 2 bản hiệu đính, các số thập phân giữ nguyên cách viết Việt Danh mục context/batches/V0275_077.json.

Lô 78 (27/12 VN): 15 chuỗi trạng thái/miêu tả gameplay bổ sung; đối chiếu 35 nhãn HUD/Cẩm nang, trong đó hai ứng viên ảnh .277 không có key exact POT .275; thêm checklist kiểm runtime, không tuyên bố đã thử game Danh mục context/batches/V0275_078.json.

Lô 79 (27/12 VN): QA tĩnh 14/14 file + 14 nguồn pin: 24.212/30.022 có giá trị (80,65%), 21 nguyên văn, 5.810 trống; 842 có bằng chứng giữ dạng nguồn hoặc record, 4.968 còn rà soát. 12.023 bản Việt khác nguồn trong POT riêng, 382 giữ dạng nguồn, 31 chờ; 0 lỗi cấu trúc, 115 cờ số cũ và 96 cờ catalog đã ghi. Chưa thử runtime. Danh mục context/batches/V0275_079.json.

Lô 80 (27/12 VN): Rà đối chiếu 33 biến thể chữ hoa/thường tên/mã với POT: 25 có khả năng giữ nguyên, 8 đa nghĩa; chưa tự động loại khỏi hàng chờ, cần callsite. Không đổi tổng đã dịch. Danh mục context/batches/V0275_080.json.

Lô 81 (27/12 VN): Cập nhật PROGRESS.json còn báo 19.045 khóa trống của 25/12: thay dữ liệu hiện tại 24.212/30.022, giữ báo cáo lịch sử riêng, thêm cảnh báo rõ QA nguồn cũ không phải tiến độ hiện tại. Không đổi file ngôn ngữ. Danh mục context/batches/V0275_081.json.

Lô 82 (27/12 VN): Đối chiếu đúng build POT + tham chiếu PO cùng phiên bản, thêm 3 khóa (as bare, WALKING|, FAR OTHER) có ngữ cảnh; catalog 12.025 bản Việt khác nguồn, 382 giữ dạng, 29 chờ. Không sao chép bản dịch cộng đồng; chưa thử game. Danh mục context/batches/V0275_082.json.

Lô 83 (27/12 VN): 3 hiệu đính có bằng chứng callsite và mẫu render: OUT=BỊ LOẠI (roster), STRIP=ĐƯỜNG BĂNG (sân bay), GHOST giữ nickname. Không dịch tên hiển thị người chơi. Catalog 12.024 khác nguồn, 383 giữ nguyên, 29 chờ. Danh mục context/batches/V0275_083.json.

Lô 84 (27/12 VN): Mẫu AAR thăng quân hàm từ chuỗi render giúp giải quyết 1 khóa %s %s %s for it.; hiệu đính 11 dòng (was made, Made, rose to, for his %s man down, v.v.) theo nghĩa thăng bậc và chiến công, không còn dịch 'đã được tạo' hay 'binh sĩ của nhân vật đã gục'. Catalog 12.025 khác nguồn, 383 giữ nguyên, 28 chờ. Danh mục context/batches/V0275_084.json.

Lô 85 (27/12 VN): Sửa HULLS/hull/hulls trong báo cáo quân số thành phương tiện thay vì thân xe. Đối chiếu 173 nhóm render động từ mẫu tiếng Anh cùng build: 229 mẫu, 221 Việt khác nguồn, 4 giữ nguyên tên, 4 chờ; 38 mẫu có thể khớp template gốc và 5 khớp exact cũ. Không coi là khóa gốc hoặc runtime PASS. Danh mục context/batches/V0275_085.json.

Lô 86 (27/12 VN): 12 hiệu đính nhãn: trạng thái bị loại, đợt đã tới, trinh sát, mỗi xe/viên, đổ bộ đường không, phạm vi phím có hiệu lực, thả đạn và trạng thái ARMED, tên đối thủ AI. AIRBORNE và TRAIN IN có 2 context candidate bổ sung, chưa thử loader. Danh mục context/batches/V0275_086.json.

Lô 87 (27/12 VN): 18 hiệu đính có source ref: DRAW=HÒA (kết quả), BROKEN=suy sụp sĩ khí, BUILD UP=tập kết lực lượng, CLOSING=vùng thu hẹp, CABIN=khoang chở quân, DAMAGE=sát thương, DRIVEN BY điều khiển bởi AI/người chơi. Tách 2 ngữ cảnh CHARGE và LAYING, chưa kiểm runtime. Danh mục context/batches/V0275_087.json.

Lô 88 (27/12 VN): 24 hiệu đính từ nguồn/callsite; GET HIM là cứu thương binh, HAND UP là giúp đứng dậy, FIELD/XẠ GIỚI và CLEAR FIELD/XÓA XẠ GIỚI, HITS=tỷ lệ trúng, GOING UP=đang xây, HELD DOWN=giữ phím. Ghi căn cứ thuật ngữ QĐND, 3 trường hợp đa nghĩa dự kiến kiểm runtime. Danh mục context/batches/V0275_088.json.

Lô 89 (27/12 VN): 16 hiệu đính tiếp: MAYOR quân hàm Thiếu tá, IN HAND điều khiển trực tiếp, in square ô bản đồ, LAST TRAIN chuyến trước, ITS MEN danh sách thành viên, IMMENSE/VAST phân biệt kích cỡ. Bổ sung ngữ cảnh IN/JUMP/LOST/LIVE và hai khóa đa nghĩa chưa có callsite chính xác. Không đổi LINE CUT vì nguồn xác nhận đường sắt. Danh mục context/batches/V0275_089.json.

Lô 90 (27/12 VN): 19 hiệu đính nhãn UI và mode: NAVY xanh hải quân, Parks công viên, PICK-UP tăng tốc, PINS bán kính chế áp, OPERATION=TÁC CHIẾN đồng bộ nguyên câu ghép, ONLINE trạng thái hoạt động, RANGE trường bắn. PASS tách đèo và kết quả ĐẠT. Không đổi nguồn. Danh mục context/batches/V0275_090.json.

Lô 91 (27/12 VN): 15 hiệu đính tiếp theo, RETURN stance=BẮN TRẢ, RPM=PHÁT/PHÚT trong bảng chỉ số game, RUNNER=người vận chuyển tiếp tế, ROLL=tạo ngẫu nhiên, SAVES=tiết kiệm hiệu năng, REACTS và SHAKE OFF đúng loại chỉ số. Không sửa logic game. Danh mục context/batches/V0275_091.json.

Lô 92 (27/12 VN): QA kết thúc lượt: 24.216/30.022 khóa có giá trị (80,66%), 22 nguyên văn, 5.806 trống; +4 mới, 121 hiệu đính. 864 có bằng chứng giữ dạng nguồn; 4.942 còn rà. 14+14 exact, 0 lỗi cấu trúc, 115 số cũ. POT 12.025 khác nguồn +383 giữ +28 chờ; 229 mẫu render thường gặp độc lập. Sửa biến thể parks theo city_gen.gd:44, cập nhật PROGRESS.json; chưa test game. Danh mục context/batches/V0275_092.json.

Lô 93 (27/12 VN): 33 hiệu đính các nhãn còn lại trong nhóm short UI: STEALTH=ẨN MÌNH, SURFACE=MẶT ĐẤT, TAKE IT phím tắt, THE PIN=mũi ghìm chân, TO DOWN đúng loại chỉ số game, TRACKED radar đang theo dõi, WIRE=dây thép gai, WATCH IT xem clip, WARM/COLD thái độ tù binh. Đồng bộ 2 log STEALTH, thêm 2 ngữ cảnh WHOLE/THINKING. Không đổi số khóa. Danh mục context/batches/V0275_093.json.

Lô 94 (27/12 VN): 12 hiệu đính template có biến: tù binh thương binh được trao trả vô điều kiện, trạng thái OUT bị loại, số xe bổ sung, thông số AI được điều chỉnh, độ trễ chủ phòng, độ cao chênh lệch và map tạo mới. Giữ thứ tự placeholder/số. Danh mục context/batches/V0275_094.json.

Lô 95 (27/12 VN): 24 hiệu đính cụm ngắn và hội thoại: XP còn thiếu, phím đã gán, held after all là phát hiện vị trí có quân giữ, Going up là công trình đang xây, ARMS BACK là đưa tay ra sau, radial wedge là ô hình quạt, nhãn binh sĩ thay thế và mật khẩu phòng. Giữ nguyên số và biến. Danh mục context/batches/V0275_095.json.

Lô 96 (27/12 VN): 23 hiệu đính ngắn: dự bị bên tiến công, BASE TAKEN -%d là căn cứ bị chiếm, KHÔI PHỤC TẤT CẢ trong bảng hiệu năng, hầm chiến đấu, hủy vị trí xây dựng, gọi viện binh. Đối chiếu cả cụm thoại cứu người bằng dây (squad_talk 543–549), không dịch nhầm thành phát bắn/lựu đạn. Danh mục context/batches/V0275_096.json.

Lô 97 (27/12 VN): Vietnamese progress: clarify visibility layer, AI readout, and speech labels Danh mục context/batches/V0275_097.json.

Lô 98 (27/12 VN): Vietnamese progress: rescue lines, labels, lighting presets and ammunition context Danh mục context/batches/V0275_098.json.

Lô 99 (27/12 VN): Vietnamese progress: 11 verified veteran display nicknames, no blanket exclusion of proper-name candidates Danh mục context/batches/V0275_099.json.

Lô 100 (27/12 VN): Vietnamese progress: verify four additional veterancy nicknames Danh mục context/batches/V0275_100.json.

Lô 101 (27/12 VN): Vietnamese progress: neutral affiliation format with exact five placeholders preserved Danh mục context/batches/V0275_101.json.

Lô 102 (27/12 VN): Vietnamese progress: correct surrender vs rescue dialogue, prisoner intel and HUD wording Danh mục context/batches/V0275_102.json.

Lô 103 (27/12 VN): Vietnamese progress: correct prisoner exchange, supply income and fatigued prisoner dialogue Danh mục context/batches/V0275_103.json.

Lô 104 (27/12 VN): Vietnamese progress: improve tutorial notification, vehicle occupancy, rescue and POW status Danh mục context/batches/V0275_104.json.

Lô 105 (27/12 VN): Vietnamese progress: fix logistics runner role, vehicle mobility and rescue calls Danh mục context/batches/V0275_105.json.

Lô 106 (27/12 VN): Vietnamese progress: ammunition interrogation, prisoner handoff and speech UI Danh mục context/batches/V0275_106.json.

Lô 107 (27/12 VN): Vietnamese progress: match the visibility layer label and refine campaign POW terminology Danh mục context/batches/V0275_107.json.

Lô 108 (27/12 VN): Vietnamese progress: fix rescue line, reinforcement waiting state and manpower pool Danh mục context/batches/V0275_108.json.

Lô 109 (27/12 VN): Vietnamese progress: finish 11–27 character UI/radio review slice and correct ambiguous stats Danh mục context/batches/V0275_109.json.

Lô 110 (27/12 VN): Đọc lại 14 JSON và 14 nguồn pin: 24.232/30.022 khóa có giá trị (80,71%), +16 khóa mới và 251 lượt sửa lô 93–109; 5.790 trống; 1.561 bằng chứng giữ dạng nguồn, 4.229 vẫn cần quyết định. Catalog tham chiếu 12.041/12.436 đã Việt hóa khác nguồn, 368 giữ nguyên, 27 cần xử lý. Không có lỗi cấu trúc; chưa kiểm thử trong game. Danh mục context/batches/V0275_110.json.

Lô 111 (27/12 VN): Vietnamese progress: synchronize UI labels in all related fragments and joined strings; correct direction of visibility wording Danh mục context/batches/V0275_111.json.

Lô 112 (27/12 VN): Kiểm tra lại sau đồng bộ thuật ngữ: tổng số không đổi 24.232/30.022 (80,71%); lô 93–109, 111 thêm 16, hiệu đính 261 lượt. 14 JSON cùng catalog 12.041 thay đổi: không lỗi cấu trúc, các cờ số từ trước không tăng. Chưa test trong game. Danh mục context/batches/V0275_112.json.

Lô 113 (27/12 VN): Đồng bộ nhãn điều khiển với Cẩm nang: FIRE FREE, HOLD FIRE, ATTACK MOVE, GET OFF, SHELL, TRAIN MEDEVAC, A NEW WAR và các biến thể line. Danh mục context/batches/V0275_113.json.

Lô 114 (27/12 VN): Đồng bộ Cẩm nang CHIẾN TUYẾN/PHÒNG THỦ, nhãn cảnh báo đếm ngược, menu bản đồ và thuật ngữ nhóm lực lượng. 3 cờ số có từ trước giữ nguyên cả dãy số; không thay đổi placeholder hoặc cấu trúc. Danh mục context/batches/V0275_114.json.

Lô 115 (27/12 VN): Dịch thêm 23 khóa nguồn rõ nghĩa (nhãn cảnh quan, vật thể, hiệu ứng, chế độ và một nhãn tham số). Không cộng vào độ phủ POT; chưa xác minh hiển thị runtime. Danh mục context/batches/V0275_115.json.

Lô 116 (27/12 VN): Hiệu đính yểm trợ trong lời radio, nhãn tầng nhà, lời về tù binh và mô tả trận huấn luyện AI; giữ 1 cờ số có từ trước với dãy số không đổi. Danh mục context/batches/V0275_116.json.

Lô 117 (27/12 VN): Hiệu đính mô tả ẩn mình vs lỗi mất hình, quân số AI, cảnh báo đợt và các nhãn nhiệm vụ; không thay đổi số hoặc placeholder. Danh mục context/batches/V0275_117.json.

Lô 118 (27/12 VN): Sửa hướng dẫn phím 0 (chỉ khi không có tiểu đội thứ mười), mô tả chu kỳ AI và nhãn tổ chức tiểu đội, các thiết lập luân phiên. Danh mục context/batches/V0275_118.json.

Lô 119 (27/12 VN): Sửa thuật ngữ thủ hiệu, trạng thái phương tiện, quân số chưa gục, giá trị tiếp tế và mô tả UI. Giữ cách viết số thập phân đã được duyệt trước. Danh mục context/batches/V0275_119.json.

Lô 120 (27/12 VN): Hoàn tất lượt rà 476 chuỗi Game/UI/Missions dài 100–199 ký tự; sửa nhãn tầm nhìn, trạng thái xích xe, cứu thương và mô tả tài nguyên. Không thay đổi thông số. Danh mục context/batches/V0275_120.json.

Lô 121 (27/12 VN): Chuẩn hóa người chơi AI, hướng chủ yếu, hộp tiếp đạn và nhãn hiệu năng; thêm 9 ứng viên ngữ cảnh riêng cho COMMAND/HOLD/FREE/WATCH/LIGHT/EVERYTHING/SQUADS/COVER, không sửa bộ nạp. Danh mục context/batches/V0275_121.json.

Lô 122 (27/12 VN): Rà 360/634 chuỗi 60–99 ký tự, sửa nhãn hộp tiếp đạn, mức tăng đợt, hướng dẫn phím F4 và trạng thái HELD của AI bằng ứng viên ngữ cảnh riêng. Danh mục context/batches/V0275_122.json.

Lô 123 (27/12 VN): Hoàn tất rà 634 chuỗi 60–99 ký tự: sửa lỗi hướng nhìn của DEFILADE LENS, lựu đạn khói thay cho 'ống khói', màu HUD, giải thích cấp bậc và nhãn khai hỏa. Danh mục context/batches/V0275_123.json.

Lô 124 (27/12 VN): Sửa CLEAR BUILDING thành QUÉT ĐỊCH TRONG NHÀ và đồng bộ Cẩm nang; mở rộng checklist kiểm tra chữ trên HUD lên 54 mục, tất cả PENDING. Danh mục context/batches/V0275_124.json.

Lô 125 (27/12 VN): Đọc lại 14 JSON và 14 nguồn pin: 24.255/30.022 khóa có giá trị (80,79%); +23 khóa mới, 219 lượt hiệu đính lô 113–124. 5.767 trống, 1.898 có căn cứ giữ dạng nguồn, 3.869 còn cần rà (351 có marker test/bench xác định, không suy ra không hiển thị). POT 12.041 bản Việt khác nguồn, 368 giữ, 27 chờ; QA tĩnh 0 lỗi, runtime PENDING 54 mục. Danh mục context/batches/V0275_125.json.

Lô 126 (27/12 VN): Rà 420 chuỗi 28–59 ký tự đầu tiên; hiệu đính 63 khóa (gồm điểm trang bị, mốc lộ trình và nhãn HUD), không tăng số khóa điền. Danh mục context/batches/V0275_126.json.

Lô 127 (27/12 VN): Rà 380 chuỗi 28–59 ký tự tiếp theo; 66 hiệu đính trên HUD, chiến dịch, điều khiển và khẩu lệnh. Danh mục context/batches/V0275_127.json.

Lô 128 (27/12 VN): Rà 400 chuỗi 28–59 ký tự tiếp theo; 76 hiệu đính gồm giới hạn lực lượng, các đợt quân, tiếp tế và báo cáo. Danh mục context/batches/V0275_128.json.

Lô 129 (27/12 VN): Rà 383 chuỗi cuối trong nhóm 28–59 ký tự; 91 hiệu đính. Toàn bộ 1.583 chuỗi direct Game/UI/Missions dài 28–59 đã được sàng lọc ngữ nghĩa. Danh mục context/batches/V0275_129.json.

Lô 130 (27/12 VN): Thêm 20 khóa source-only có nghĩa rõ, gồm bó vỉa, cột, bụi cỏ, thân cây, đống đổ nát, tên người dùng và nhãn giật khựng; không tính là có bằng chứng xuất hiện trong game. Danh mục context/batches/V0275_130.json.

Lô 131 (27/12 VN): Đối chiếu toàn bộ 1.226 line_variant với đúng dòng nguồn; 3 nhãn Cẩm nang đồng bộ theo GIA CỐ/CHỜ LỆNH KHAI HỎA/VIỆN BINH, 10 khóa chính hiệu đính. Danh mục context/batches/V0275_131.json.

Lô 132 (27/12 VN): Rà 1.206 chuỗi direct Extra/Review ngắn; sửa 81 khóa, gồm PATIENT là KIÊN NHẪN (service_record), ATGM NO.2, thông báo save, trạng thái quyền kiểm soát; IN THE FIELD tách 2 ngữ cảnh. Danh mục context/batches/V0275_132.json.

Lô 133 (27/12 VN): Rà 534 chuỗi direct Extra/Review dài 28–59; 97 hiệu đính, gồm thương binh/tù binh, suất căn cứ tiền phương, kết nối phòng và CHIẾN TUYẾN BIẾN ĐỘNG. Danh mục context/batches/V0275_133.json.

Lô 134 (27/12 VN): Rà 188 chuỗi direct Extra/Review dài >=60; 69 hiệu đính về đồ họa LOD, phòng chờ, báo cáo trận, thuật ngữ tiếp tế và quyền chỉ huy. Danh mục context/batches/V0275_134.json.

Lô 135 (27/12 VN): Rà toàn bộ 479 radio supplement, hiệu đính 103 mục hiển thị bổ sung. Chưa nghe audio, không cộng khóa mới vào 30.022. Danh mục context/batches/V0275_135.json.

Lô 136 (27/12 VN): Rà toàn bộ 146 UI supplement; hiệu đính 34 khóa hiển thị ngoài nguồn, nhất là hướng dẫn về tiếp tế, công sự, nhãn Cẩm nang. Không cộng vào 30.022. Danh mục context/batches/V0275_136.json.

Lô 137 (27/12 VN): đối chiếu 115 chuỗi ghép, 113 có bản dịch khớp đúng các mảnh và 2 chưa giải quyết; đồng bộ FROM ZOOM = THU PHÓNG BẮT ĐẦU tại 3 khóa nguồn và 1 chuỗi ghép. Danh mục context/batches/V0275_137.json.

Lô 138 (27/12 VN): Dịch 1 khóa nguồn dài 6.251 ký tự, tài liệu giải thích nhật ký SKIRMISH LAB (63 dòng), giữ nguyên schema/biến/format và không tính vào POT. Danh mục context/batches/V0275_138.json.

### 06:34 VN 27/12 – Audit lô 126–138
- 24.276/30.022 khóa có giá trị (80,86%): 24.254 khác EN, 22 không đổi. 21 khóa mới, 556 lượt hiệu đính (555 khóa khác nhau); 138 hiệu đính danh mục bổ sung, không tính vào khóa chính. 13 commit dịch được xác minh.
- 5.746 trống, 2.163 có quyết định giữ dạng nguồn cụ thể (tăng 265), 3.583 chưa quyết định. Không xác nhận không hiển thị hoặc hoàn thành. Danh mục POT 12.041 dịch khác, 368 giữ, 27 chờ; 229 mẫu động riêng.
- 14 đích/14 pin nguồn; 0 lỗi cấu trúc, 114 cờ số cũ, giảm 1; danh mục POT 95 cờ số (giảm 1). 67 mục runtime PENDING, chưa chạy game. GPT-6.2 Astra Max yêu cầu nhưng chưa xác minh model.

Lô 140 (27/12 VN): +39 khóa nguồn riêng gồm nhãn Ý v0.1.275 và tên ngôn ngữ 简体中文, giữ thành tố tên quán, không tự đổi locale hoặc tên thực thể. Đối chiếu nhóm bảng hiệu có bản dịch (FORNO, CAFFÈ, VIGNA), tham khảo từ điển Treccani cho từ thực vật/vật liệu. Chưa xác nhận nơi hiển thị. Danh mục context/batches/V0275_140.json.

Lô 141 (27/12 VN): +19 khóa source-only: thông báo AI game, nhãn ảnh thu nhỏ, các ngày build 21/12 và 26/12 (26 Dec 12:20 trùng ảnh .277 anh gửi). Hai chuyển đổi tháng Dec -> 12 được ghi cờ số có giải thích; chưa xác nhận game đã nhận bản Việt. Danh mục context/batches/V0275_141.json.

Lô 142 (27/12 VN): +617 quyết định giữ dạng nguồn có căn cứ cụ thể (109 tên ghép khớp basename script POT, nhóm mã HC/CE/BS, tag log/printf, code, tên riêng và model). Không tính là dịch mới, không coi là không hiển thị. Danh mục context/batches/V0275_142.json.

- Batch 143 (27/12, VN): 16 hiệu đính; xác minh nghĩa DOWN trong Hunt qua mô tả viện binh nhảy dù của cùng mode, nhãn sức chứa trong Royale, đồng nhất GARRISON và viện binh; cập nhật bản ghép Conquest và catalog exact. Không tăng số khóa.

- Batch 144 (27/12 VN): 30 khóa hiệu đính (24 khóa riêng, 8 dòng trong 6 khóa bản ghép PatchNotes), 7 render variants cập nhật và 1 mục override SEATS phân ngữ cảnh UI/chỗ ngồi. Không tăng số khóa chính.

- Batch 145 (27/12 VN): phát hiện và đồng bộ 21 nhóm dòng nguồn EN giống tuyệt đối nhưng bản Việt khác nhau, 28 lần sửa dòng trong 14 khóa, 8 cập nhật exact catalog. Kiểm các bản hướng dẫn Game/UI, delta, patch notes. Không tính vào khóa mới.

- Batch 146 (27/12 VN): thêm 9 khóa nhãn phổ thông nguồn-only (7 cũ, 2 delta), đối chiếu gelato, atelier, Kino, parfum bằng từ điển và 2 khóa dạng khối mallgen theo nguồn. Chưa xác nhận xuất hiện trên màn hình; không cộng catalog POT.

- Batch 147 (27/12 VN): 36 quyết định giữ dạng nguồn thêm theo cụm shader, số La Mã, danh xưng, tên kỹ thuật/bone và field exact. Ghi 59 ứng viên rủi ro tên trường log trong bản dịch và 49 đối chiếu trường của hàng trống; chưa kiểm parser của bộ nạp, không khẳng định không hiển thị.

- Batch 148 (27/12 VN): rà 40 nhóm tiêu đề ngắn có các bản Việt khác nhau; sửa 33 dòng trong 29 khóa ở các tiêu đề cùng vai trò và WAYPOINTS theo glossary, giữ khác biệt ngữ cảnh thực. 3 ứng viên render đồng bộ.

- 07:03 VN 27/12, audit 149: 24.343 / 30.022 khóa đã điền (81,08%); 24.321 khác nguồn, 22 giữ nguyên có giá trị; 5.679 trống, 2.816 quyết định giữ literal/danh xưng theo bằng chứng và 2.863 chưa quyết định. +67 khóa, 89 lượt hiệu đính (84 khóa riêng), 653 quyết định nguồn mới trong lô 140–148. 14 file + 5 catalog readback, 0 lỗi cấu trúc; 116 cờ số (2 mới là Dec -> tháng 12), catalog 95 cờ đã ghi chú, 0 mâu thuẫn exact. 12.041 mục POT khác nguồn, 368 giữ, 27 chờ; chưa chạy game.

- Batch 150 (27/12 VN): kiểm 119 dòng (111 bullet, 8 tiêu đề) của thông báo Steam .277, tất cả khớp exact delta 06_PatchNotes và có giá trị Việt; 21 câu hiệu đính, đồng bộ 21 dòng ghép trong 22 khóa. So POT .261/.275: 98 key bỏ ở .275, 95 có dòng nguồn cũ đã Việt hóa. Chưa có full extraction .277/kiểm trực tiếp game; không tự thêm nguồn web.

- Batch 151 (27/12 VN): thống nhất BUNKER = HẦM CHIẾN ĐẤU, DUGOUT = HẦM TRÚ ẨN và TUNNEL BARRACKS theo nhãn, các trạng thái sĩ khí cá nhân và quyền sở hữu của đồng đội. 46 dòng trong 39 khóa, 10 render variant, 0 joined. Không thay cơ chế, số liệu hoặc code.

- Batch 152 (27/12 VN): thêm 19 giá trị nguồn cũ, gồm nhãn thông dụng/đồ họa, ATT/DEF theo nguồn, từ viết tắt SMG/DMR theo QĐND, và mảnh tên phương tiện có mạo từ. Có ghi bằng chứng và giới hạn hiển thị, không thêm key catalog.

- Batch 153 (27/12 VN): thêm 15 nhãn Review có căn cứ từ thuật ngữ cùng nguồn, sửa 10 khóa với nghĩa cache trong Royale/Squads là kho vật tư, không phải bộ đệm; xe đa dụng theo nhãn. Cache riêng còn chờ context override.

- Batch 154 (27/12 VN): 43 quyết định giữ dạng nguồn theo nhóm model/định danh/trường kỹ thuật/viết tắt, và 30 template UI có hậu tố số nhiều với 60 ví dụ render ngôn ngữ giả lập. IES/ES exact cùng callsite; THE mạo từ còn cần kiểm loader. Không bỏ placeholder trong bản chính, không thay game, không tính vào khóa dịch mới.

- Batch 155 (27/12 VN): 18 mảnh nhãn/trạng thái chung có nghĩa và giữ whitespace, 48 quyết định dạng format/prefix/đường dẫn exact. Không đổi code/flag, không thêm vào POT, chưa runtime.

- Batch 156 (27/12 VN): 7 sửa nhãn Unit markers trong Review và 24 điểm checklist runtime mới theo đối chiếu .277, phân biệt các nút lưu, quyền sở hữu, hầm chiến đấu/hầm trú ẩn, suffix IES/ES. Tổng 91 mục đều PENDING.

- 07:33 VN 27/12, audit 157: 24.395/30.022 khóa đã điền (81,26%), 24.373 khác nguồn, 22 giữ nguyên có giá trị; 5.627 trống, 2.907 quyết định dạng nguồn, 2.720 chưa quyết định. +52 khóa, 78 lượt hiệu đính (77 khóa riêng), 91 quyết định nguồn mới trong lô 150–156. 0 lỗi cấu trúc, 116 cờ số đã phân loại không có cờ mới, catalog 95 không thay đổi; 0 mâu thuẫn dòng exact dài hoặc khóa trùng, 23 biến thể ngắn có ngữ cảnh/kiểu chữ. Changelog .277 119/119 đã có bản Việt trong delta, 91 mục runtime chưa test.

- Batch 158 (27/12 VN): đối chiếu nhãn minh họa trang chính thức defiladerts.com; 1 key peek mới, 4 nhãn DRAGGING/ROPE/DEPOT/SCAVENGE hiệu đính theo vị trí, 8 mục checklist runtime thêm. WATCH và DOWN cập nhật bằng chứng ngữ cảnh; chưa kiểm trực tiếp game.

- 07:36 VN 27/12, audit 159: 24.396 / 30.022 khóa (81,26%), 24.374 khác nguồn, 22 nguyên văn có giá trị, 5.626 trống; 2.907 có căn cứ giữ dạng nguồn, 2.719 còn rà. Tổng lượt này +53 khóa và 82 lượt hiệu đính (81 khóa riêng, 109 dòng), 91 quyết định giữ dạng nguồn; QA tĩnh 0 lỗi, 116/95 cờ số không đổi, catalog không mâu thuẫn; 99 điểm runtime chờ kiểm.


- Batch 160 (27/12 VN): 10 nhãn nguồn-only, 44 sửa khóa, 5 dòng variant, 27 sửa catalog. Đối chiếu nhãn được nhắc rõ trong Cẩm nang/PatchNotes (AUTO RE-ARM, CHECK MY PC, TAKE SEAT, CONFIRM KICK, LOAD GAME, INTEL LEAKED, GET HIM), biệt hiệu GHOST/SHADOW theo callsite veterancy và thuật ngữ hiệp đồng binh chủng, quan sát viên, hướng chủ yếu. Không chạy game.

- Batch 161 (27/12 VN): 39 từ đơn có nguồn đối chiếu trong Review cũ/delta, 9 sửa nguồn chính và 5 render variant (TYPE credits = PHÔNG CHỮ; không đổi Type/type chưa rõ ngữ cảnh), 11 cập nhật catalog. GHI CÔNG không chỉ là đội ngũ phát triển; tên PabloCZ giữ nguyên theo PatchNotes:21, bổ sung nguồn reasonloc/liltollie. Không khẳng định các từ đơn đều xuất hiện riêng trên màn hình.

- Batch 162 (27/12 VN): 16 hiệu đính các nhãn thẻ binh sĩ/chỉ huy và DEFILADE LENS, 16 sửa catalog, 24 mục kiểm tra runtime. Đối chiếu tài liệu chính tác giả DefiladeSE/Godot 4.7; bảng riêng 1963 khóa catalog có bản Việt nhưng không nằm trong dictionary chính exact. 162 cờ độ dài và 157 ký tự ngoài ASCII cần đối chiếu font; không kiểm thực tế.

- Batch 163 (27/12 VN): 25 từ rõ nghĩa nguồn-only và 10 quyết định giữ nguồn dựa trên lệnh/tên file/tag/panel. Thống kê 632 token Review chữ thường còn chờ: 381 xuất hiện trong ít nhất một khóa nhiều từ có bản Việt, 227 không tìm thấy trong chuỗi đa từ; 0 exact POT .275. Không coi là đã dịch/không hiển thị.

- Batch 164 (27/12 VN): 31 từ đơn có đối chiếu đa từ, 46 quyết định dạng nguồn: 17 token viết liền có nhãn phân tách đã dịch (POT exact) và 29 chuỗi đậm dạng tên/handle. Không coi các token/tên đó đã dịch hoặc chứng minh không hiển thị.

- Batch 165 (27/12 VN): delta .275 thêm 7 mảnh từ rõ nghĩa, 5 sửa nhãn/tháo dỡ theo PatchNotes:224, 14 quyết định tên biển hiệu/mã/format. Danh mục riêng 51 tên/nhãn nhóm biển thương mại/kiến trúc Ý, 32 cần context; chưa có ảnh từng tên. Không sửa nhãn hiệu mơ hồ chỉ dựa trên từ điển.


- 08:04 VN 27/12, audit 166: 24.508/30.022 khóa đã điền (81,63%); 24.487 khác nguồn, 21 giữ nguyên có giá trị; 5.514 trống, 2.978 quyết định giữ dạng nguồn có căn cứ, 2.536 chưa quyết định. +112 khóa, 74 lượt hiệu đính (74 khóa riêng), 71 quyết định nguồn mới. 14 nguồn pin/14 output/5 catalog đọc lại, 0 lỗi cấu trúc, 116 cờ số nguồn và 95 cờ catalog không thay đổi; Godot format/BBCode không hồi quy, 0 mâu thuẫn khóa/dòng dài, 23 biến thể ngắn. Catalog 12.042 mục khác nguồn, 367 giữ, 27 chờ; 123 mục runtime chưa test. Changelog .277 119/119 khớp. Main dịch ad1c00c, chưa kiểm trực tiếp game.

- Tạo `context/V0275_FONT_STRESS.txt` từ codepoint thực tế để thử font Việt hóa; không phải kiểm tra font đã nạp.

- Batch 167 (27/12 VN): kiểm riêng hai font ứng viên Caveat/Permanent Marker, đủ 146 ký tự Việt; phát hiện rủi ro cắt dấu theo metrics và FreeType. Hai bản ứng viên chỉnh metrics giữ glyph/weight; 111/111 + 37/37 trường hợp cỡ 12–48 px nằm trong line-box. Inter tham chiếu + Noto Sans Symbols2 phủ 157 ký tự ngoài ASCII trong dữ liệu. Không xác nhận font thực tế game, không xuất font lên repo; thêm 3 mục checklist runtime.

- Batch 168 (27/12 VN): 29 hiệu đính nhãn và dòng ghép, 1 render variant, 2 joined UI, 22 catalog. Đo Inter tham chiếu 18 px trên 2.688 nhãn, cờ độ dài >=140 px và >=1,7× giảm 295→287; một số nhãn giảm 13–47% chiều rộng. Không coi là pass hiển thị, thêm 10 mục runtime.

- Batch 169: 25 từ đơn nguồn-only, 18 hiệu đính thuật ngữ TIẾP ĐẠN khác NẠP ĐẠN, HỘP TIẾP ĐẠN/băng đạn theo văn bản/thoại, 8 quyết định mã kỹ thuật. Cập nhật glossary, 12 catalog, 0 variant, 0 joined, 6 mục runtime.

### Lượt 167–172 (27/12, 08:11–08:34 VN)

- Thêm 26 giá trị, hiệu đính 78 khóa khác, thêm 8 quyết định giữ dạng nguồn có căn cứ theo khóa. Đọc lại **24.534/30.022 mục có giá trị (81,72%)**, gồm 24.513 khác nguồn và 21 nguyên văn. Còn 5.488 trống (2.986 có quyết định dạng nguồn; 2.502 chưa quyết định). Cũ 22.451/27.634; delta 2.083/2.388.
- 14 JSON và 5 phần catalog đối chiếu pin, khóa/thứ tự, token, BBCode, số, whitespace và NFC: không có lỗi cấu trúc hoặc cờ số mới. 119 dòng changelog v0.1.277 khớp và điền đủ. Catalog độc lập 12.042 khác nguồn, 367 giữ, 27 chờ. Không cộng trùng vào tiến độ chính hoặc khẳng định độ phủ game.
- QA font ứng viên: Caveat và Permanent Marker đủ 146 ký tự Việt; Pillow/FreeType 148 trường hợp, bản cũ 114 vượt linebox, ứng viên 0; giữ nét chữ/trục biến thiên. Godot 4.8 headless dự án độc lập: 40 mẫu văn bản và 5 probe đạt, 148 cỡ/trọng lượng font, độ rộng chuỗi thử không đổi. Inter tham chiếu: 2.688 nhãn, cờ ưu tiên độ dài từ 295 xuống 278; chưa biết chiều rộng nút thật.
- 149 mục kiểm runtime (143 ứng viên khớp chính/catalog, 1 TOW cần context, 5 mục ảnh/font), chưa có mục kiểm trực tiếp game. Không sửa loader, không cài font, không xác minh được GPT-6.2 Astra Max. Tiếp tục rà khóa chưa quyết định khi có căn cứ, không loại theo tên nhóm.

### Lượt 173–180 (27/12, 08:41–09:05 VN)

- Thêm **53 giá trị**; hiệu đính 100 khóa khác (48 mảnh trong 25 đoạn UI ghép exact, 4 nhãn context, 29 sửa FORFEIT/lưu lặp từ, 7 sửa prefix/đối số, 12 nhiệm vụ); thêm 32 quyết định dạng nguồn có căn cứ. 24.587/30.022 mục có giá trị (81,90%), trong đó 24.566 khác nguồn và 21 nguyên văn. Cũ 22.504/27.634, delta 2.083/2.388. 5.435 trống, 3.018 có quyết định và 2.417 chưa quyết định.
- 51 lượt cập nhật catalog; 113/113 đoạn ghép điền exact, 2 chờ; 1.102 variant aligned readback khác case/whitespace hợp lệ, 38/38 mẫu template dynamic không stale. 60 key context ứng viên (101 override), sửa 2 anchor CHARGE/PASS, không có override gắn cờ matched POT sai. Tách context DELETE phím/nút xóa; TRAINING, BUILDING, DIGGING IN trạng thái/tiêu đề; WATCH camera; HIDDEN/SHOWN lọc sảnh; LEAVE. Chưa kiểm runtime.
- Sửa lỗi hiển thị có bằng chứng POT: ` · LOADS` ở bảng hiệu năng phải THỬ TẢI, `  ·  OUT` ở match_end phải BỊ LOẠI. FORFEIT = BỎ CUỘC, không lẫn với đầu hàng của đơn vị. Kiểm 14 source pin/14 output/5 catalog, 0 lỗi cấu trúc, 0 cờ số mới, 119 dòng .277 exact đủ bản Việt. Catalog 12.042 khác nguồn, 367 giữ, 27 chờ; 26.541 key nonblank kết hợp không trùng, không phải tỷ lệ runtime.
- Godot 4.8 headless độc lập: 13 mẫu template số nhiều, 26 trường hợp số 1/2, 26 lookup/format nguồn và ứng viên VI đạt khi dùng suffix rỗng làm đối chứng; 14 mẫu còn ký tự hậu tố khi truyền literal English. Ví dụ 2 CĂN CỨS. Chưa xác nhận lỗi trong game, không sửa bộ nạp, không xóa placeholder. Đã đề nghị anh cung cấp file/repo bộ nạp thực tế. 161 mục runtime, 0 đã kiểm game. Inter tham chiếu 2.688 nhãn đo lại, 278 cờ độ rộng không đổi.
- Queue riêng 2.417 mục chưa quyết định: 17 khớp POT exact (chưa giải quyết context/giới hạn), 73 biến thể cần rà, 393 ứng viên đối chiếu từ trong câu, 1.934 chưa thêm context. Không dùng heuristic làm chứng minh không hiển thị. 03_Missions 307/332, 20 dạng nguồn có căn cứ, 5 mảnh giới từ+số thiếu context.

Lô 181 (27/12, 09:17 VN): thêm 10 giá trị có đối chiếu nguồn, hiệu đính 32 nhãn/câu (quầng sáng, xe đa dụng, ghi/phát lại, phòng chờ, lượng từ, nhật ký máy khách). Đồng bộ 16+ giá trị catalog exact. Rà các dấu hiệu biến thể chuẩn hóa/lexical và giữ mục còn đa nghĩa. QA cấu trúc và đối số của mục thay đổi đạt; chưa kiểm trực tiếp trong game. Chi tiết context/batches/V0275_181.json.

Lô 182: sửa 19 mục quân hàm, quân y/tải thương và tên cài đặt đồ họa, đồng nhất cụm đầy đủ với mảnh ghép. Chi tiết context/batches/V0275_182.json; QA tĩnh từng mục, chưa thử game.

Lô 185: rút gọn ĐÃ THĂNG HÀM và QUẦNG SÁNG theo phép đo chữ Inter 18 px; chưa xác minh kích thước nút trong game. Chi tiết context/batches/V0275_185.json.

Lô 186: sửa 7 khóa ROAD CUT/LINE CUT và đoạn Cẩm nang exact; xác minh context LOST, bổ sung RECORD và ứng viên MEN. Chi tiết context/batches/V0275_186.json.

Lô 187: đồng nhất 9 giá trị ngắn còn lệch cách gọi TIỂU ĐỘI BỘ BINH/PHÂN ĐỘI BỘ BINH; giữ nguyên tài liệu cấu trúc dài 04_Extra:3864 chờ kiểm riêng. Chi tiết context/batches/V0275_187.json.

Lô 189 (27/12): kiểm lại đầy đủ 14 JSON đầu ra, 14 tệp nguồn pin và 5 catalog exact. Lũy kế **24.597/30.022 khóa có giá trị (81,93%)**, cũ 22.513, delta 2.084; tăng 10 khóa mới, hiệu đính 67 khóa cũ (69 lượt gồm 2 lần rút gọn); catalog 12.042 mục khác nguồn, 367 giữ, 27 chờ, hợp nhất 26.551 khóa duy nhất nếu có bộ nạp phù hợp. 5.425 trống = 3.024 quyết định dạng nguồn có căn cứ + 2.401 chưa quyết định. 168 điểm kiểm runtime chờ; chưa nhận file bộ nạp, không thử game. QA tĩnh: 0 hồi quy cấu trúc, 0 mâu thuẫn exact key/cross-catalog, 113 joined chính xác, 1102 biến thể dòng, 38 template dynamic, 30 plural refs đúng. 37 cờ regex rộng là dấu % literal trước từ thông thường, không phải placeholder, không đổi. 2.688 nhãn Inter tham chiếu: vẫn 278 cờ chiều rộng, nhãn BLOOM đo ngoài tập cố định được rút 215,14→122,27 px. Main bản dịch 0ab884391435fc5c92e6c15c12d55918767c5ce3. Lịch tiếp tục theo yêu cầu, không kết luận đã Việt hóa xong game.

Lô 190: bổ sung công cụ kiểm bản dịch chỉ đọc `tools/qa_localization.py` và 14 ca test trung tính, hướng dẫn `tools/QA_README.md`. 43/43 blob GitHub khớp chính xác snapshot; chạy Python độc lập ~0,6 giây trên 14 nguồn, 14 đầu ra và 5 catalog, 0 lỗi, 116 cờ số chính +95 catalog có từ trước. Xác minh cả queue, context, mẫu ghép, variant, dynamic/plural và trạng thái runtime; không kiểm game hay mod loader. Kết quả context/V0275_INDEPENDENT_QA_190.json. Số khóa chính không đổi.

Lô 191: hiệu đính 8 nhãn Map Generator, căn cứ nguồn và ảnh/ghi chú công khai ngày 21/12; bổ sung context FACING và ACROSS, không suy runtime .277. Chi tiết context/batches/V0275_191.json.

Lô 192: điền 14 nhãn/cụm nguồn-only có đối chiếu, sửa LEAVE THE GAME tại màn hình kết quả = THOÁT TRẬN. Bản dịch đúng nghĩa từ nguồn ngắn, chưa xác minh callsite runtime. Chi tiết context/batches/V0275_192.json.

Lô 193: thêm 12 quyết định dạng nguồn có bằng chứng (tên bản đồ, mẫu mã/định dạng, tên riêng/loanword), 10 điểm kiểm runtime Map Generator/kết quả trận; tách 2 ứng viên nhãn từ ảnh v0.1.277 và 1 ứng viên context FACING tại context/V0277_SCREENSHOT_LABEL_CANDIDATES.json. Không ghép vào 14 JSON hoặc catalog .275. Công cụ QA độc lập kiểm riêng file này, 17/17 ca kiểm tổng hợp đạt. Chưa thử trong game.

Lô 194: thêm 18 nhãn/cụm nguồn-only theo nghĩa cụ thể của vật thể, UI và quân y, kèm refs/ghi rõ chưa xác nhận callsite. Chi tiết context/batches/V0275_194.json.

Lô 195: dịch thêm 22 nhãn từ đơn/mảnh Review có nguồn chéo, ưu tiên UI, quân hàm, âm thanh và đồ họa. Chưa xác nhận hiển thị thực tế. Chi tiết context/batches/V0275_195.json.

### Lô 196 — phân biệt preset đồ họa và nhãn đối chiếu
- 5 khóa mới, 3 chỉnh sửa. POTATO = TỐI THIỂU; ULTRA LOW = SIÊU THẤP; EXTREME = CỰC HẠN. BATTLES ở Performance Lab = TRẬN THỬ.

### Lô 197 — đối chiếu thêm nhãn nguồn
- 31 khóa mới, gồm các từ kỹ thuật/giao diện có đối chiếu rõ và biến thể chữ thường; chưa kiểm thử ở runtime.

### Lô 198 — kiểm toán độc lập và đồng bộ thống kê
- Main bản dịch trước audit: `755dea0791a5da37f9daaddb21b8ed256069d311`. 24.687/30.022 (82.23%) khóa có giá trị, 24.666 khác nguồn, 21 dạng nguyên văn; 90 khóa mới, 12 lượt sửa cũ, 12 quyết định dạng nguồn. Bản cũ 22.603/27.634, delta 2.084/2.388.
- 5.335 khóa trống; 3.036 quyết định có căn cứ dạng nguồn và 2.299 chưa quyết định, không phải bằng chứng không hiển thị. Catalog 12.042 ứng viên, 10.079 trùng khóa với bản chính, 0 mâu thuẫn, 26.641 khóa ứng viên duy nhất khi ghép; không phải tỷ lệ phủ runtime.
- Python QA độc lập: 25/25 blob readback, 14 pin nguồn; 0 lỗi, 116+95 cờ số cần rà, 17/17 unit tests; 113 đoạn ghép, 1.102 biến thể dòng, 38 template, 30 plural, 65 khóa/109 overrides đúng anchor. 2.688 nhãn font tham chiếu giữ 278 cờ; 182 mục game chưa thử, 0 pass runtime. Chưa có bộ nạp thực.

### Lô 199 — tăng độ tin cậy của báo cáo
- Không đổi bản dịch. Kiểm Python exact 5.335 khóa trống theo ordinal + English + nhóm, 14 thống kê file, 6/6 blob metadata mới; 22/22 unit tests, 0 lỗi, 211 cờ rà số cũ. 24.687/30.022 giữ nguyên. Chưa kiểm trực tiếp game.

### Lô 200 — chuẩn hóa nhãn vị trí căn cứ và sĩ khí
- 6 khóa sửa: MID = GIỮA trong lựa chọn GẦN/GIỮA/XA, đồng bộ hướng dẫn cũ và delta. MORALE BROKEN = SĨ KHÍ SUY SỤP.

### Lô 201 — rà nhãn nguồn và thuật ngữ dạng ngắn
- 30 khóa mới có căn cứ đối chiếu cụm trong dữ liệu; tập trung nhãn chung, đồ họa/hoạt ảnh và đơn vị đo.

### Lô 202 — đối chiếu thông tin độ phủ của build .277
- Issue công khai #44 của bản trích xuất độc lập ghi 154 chuỗi mới: 119 patch notes đã có exact crosswalk, 35 thuộc các nhóm UI khác; 7 tệp ngoài phạm vi trích với 45 ứng viên. Issue không có nguyên văn 35/45, không coi đây là số thiếu từ repo anh. 16 khóa delta ứng viên theo chủ đề đã có bản Việt, không xác nhận callsite .277. Báo cáo `context/V0277_EXTRACTION_STATUS.json`, cần dữ liệu .277 đầy đủ/loader thực để kiểm tiếp.

### Lô 203 — rà phần tiếng Anh còn sót trong giá trị đã điền
- 1 khóa mới (exe), 11 sửa cũ; chuẩn hóa tệp, bộ nhớ GPU và mã khởi tạo ở nhãn/log người đọc. Giữ nguyên ID, token seed= và danh xưng/mã chuẩn.

### Lô 204 — rút gọn nhãn UI theo callsite chính xác
- 16 sửa cũ: A DELIVERY, MEDEVACS, NEW DICE, KICK, NO ALLY, THEIR BEST và thống nhất runner ở tiền đồn = LÍNH TIẾP TẾ (văn xuôi: chiến sĩ tiếp tế).

### Lô 205 — sắc độ và nhãn chẩn đoán; rà dạng định danh
- 1 mới, 2 sửa màu. Đối chiếu 12 định danh cặp CamelCase ở nguồn, giữ dạng nguồn có căn cứ theo từng cặp, không coi là không hiển thị. Rút một quyết định exe cũ vì đã dịch nhãn đọc được ở lô 203.

### Lô 206 — sửa nghĩa theo ngữ cảnh giao diện
- 15 chỉnh sửa: VÀNG CHUẨN, GOT IT = ĐÃ HIỂU ở nút xác nhận; các General trong bot/lab = CHỈ HUY AI. Thêm 2 khóa context riêng: ON IT tại gun_panel = ĐÃ VÀO VỊ TRÍ, GENERALS trong wiki = CÁC CHỈ HUY AI; giữ flat cũ.

### Lô 207 — kiểm exact toàn bộ POT tham chiếu độc lập
- Đọc blob POT pin 1ec942b11cc5ca266bf0b7581ef67dd8ebf8a2e2; 12.772 bản ghi theo context, 12.436 khóa duy nhất. Đối chiếu union catalog/giữ nguyên/chờ: 0 thiếu, 0 thừa, 0 chồng nhóm. 316 khóa đa context. Phát hiện IN trước đó gộp nhầm ref UI vào script; tách đúng POT `ui` match_wait_card và đổi thành context exact. WHOLE/HELD mở đầy đủ các reference đã rút gọn; cache vẫn source-only. Không phải trích xuất .277 hoặc thử bộ nạp.

### Lô 208 — đồng bộ thuật ngữ quân sự ở nhãn game
- 7 sửa cũ, thuật ngữ CHỐNG TĂNG/UAV FPV/GIẾNG PHÓNG, không thêm hoặc thay cơ chế gameplay.

### Lô 209 — điền nhãn danh từ nguồn rõ nghĩa
- 15 khóa mới, từ chỉ địa hình, hình học, vật thể và thành phần trung tính; chưa xác nhận hiển thị.

### Lô 210 — sửa hồi quy hai dòng ghép PatchNotes
- 2 khóa đã có được đồng bộ với bản dòng riêng sau lô 208; không phát sinh nội dung mới.

### Lô 211 — QA độc lập, kiểm POT và catalog-only
- 24.734/30.022 khóa điền (82.39%); 24.716 khác nguồn, 18 nguyên văn. +47 mới, 59 chỉnh sửa cũ; 12 quyết định dạng nguồn bổ sung, 1 rút. Cũ 22.647/27.634, delta 2.087/2.388. 5.288 trống: 3.047 quyết định dạng nguồn, 2.241 chưa quyết định.
- Exact POT .275: 12.772 bản ghi, 12.436 khóa; 0 thiếu/thừa, 0 chồng nhóm. 1.963 khóa chỉ có giá trị riêng ở catalog; 1.352 exact ui context, 1.084 dòng đã có trong văn bản dài +110 joined +96 context conflicts đã rà +5 fragment +57 UI supplement. Tổng catalog 12.042, union 26.688 key ứng viên, không phải runtime. Issue .277 báo 35 chuỗi ngoài 119 patch note và 45 ứng viên ở 7 tệp mới, chưa có nguyên văn để đối chiếu đầy đủ; không khẳng định tất cả thiếu trong repo.
- Independent Python: 26/26 blob trước hai repair metadata/catalog, 14 pin nguồn; 22/22 tests, 0 errors, 116+95 cờ rà số. Sửa 2 dòng patch note ghép và 1 variant; 0 long-line conflicts, 34 short context variants. 67 khóa/111 context overrides, 65 exact POT context, 46 ứng viên riêng; 0 ref mismatch. 2.688 nhãn font tham chiếu: 278→271 cờ, 193 mục game chưa thử, 0 runtime pass.

### Lô 212 — đối chiếu từ ngữ và tên trang bị
- 19 khóa mới (13 dịch nhãn, 6 tên dạng số nhiều chuẩn hóa); 1 hiệu đính nhãn UAV FPV. Toàn bộ source-only là ứng viên, chưa thử runtime.

- Lô 213: thêm 12 nhãn đơn (2 đối chiếu cụm nguồn; 10 nghĩa từ vựng dự kiến), tiếp tục giữ bằng chứng hiển thị riêng.

- Lô 215: sửa 15 nhãn/mô tả UI và log theo exact POT (máy chạy trận, chỉ huy AI, điểm/cấp trang bị, ghép số AI, góc nhìn đẳng cự).

- Lô 216: sửa 9 nhãn UI, quan trọng WORKSHOP không phải nhà sửa chữa và Save every match nằm trong REPORTS. Đồng bộ variant THE WORKSHOP.

- Lô 217: sửa 13 mục UI/mô tả theo POT, gồm Metal (API, không phải kim loại), kích thước bản đồ cố định, dải nhận diện màu, bàn chiến dịch.

- Lô 219: thêm 4 nhãn có đối chiếu source LOCO, REC, arrivals và PID. Không tính là 4 câu thoại.

- QA lô 220: 24.769/30.022 khóa điền (82,50%), 24.751 khác tiếng Anh, 18 nguyên văn; bản gốc 22.682/27.634, delta 2.087/2.388. Còn 5.253 trống = 3.052 quyết định dạng nguồn + 2.201 chưa quyết định. Lô 212–219 thêm 35, sửa 38 primary, đồng bộ 2 catalog. 70 key context/114 ứng viên; 228 mục kiểm hiển thị PENDING (32 exact catalog-only ưu tiên). Kiểm độc lập 14 tệp, 5 catalog, 22 tests; 0 lỗi tĩnh, 211 numeric flags cũ, 271 cờ width tham chiếu. Không kiểm thử game/bộ nạp, không gọi hoàn thành.

- Lô 221: sửa 2 khóa AAR/Co-op; kiểm độc lập nguồn Nhật v1.1.3 (27/12, tác giả nêu .277) và nguồn user để xác định biến thể render còn thiếu.

- Lô 222: nguồn tham chiếu Nhật v1.1.3 báo hỗ trợ .277; 76 key exact không có primary/POT, 61 ứng viên Việt dựa vào nguồn anh cung cấp và nhãn đã dịch, 15 cần thêm nguồn/ngữ cảnh. Không nhập vào JSON chính hoặc catalog POT. 26 mục ưu tiên runtime, cộng PvP context UI. Không tính vào 30.022 khóa.

- Lô 223: thêm 2 nhãn CONVERGE, Trap theo đối chiếu fingerprint exact, không tuyên bố ngữ cảnh game đã thử.

- Lô 224: kiểm fingerprint nguồn Babel .275 (10.725), 7.947 row exact, 59 blank trước lô 223; 2 đã điền. Tái dựng 85 khóa ghép, hash exact 85/85; 84 ứng viên Việt, 1 giữ FPS, 2 trùng nhóm Nhật, thêm 82 distinct. Bổ sung ví dụ 4 fragment ghép ngữ cảnh; chưa bộ nạp/runtime.

- Lô 225: xuất riêng JSON phẳng 143 ứng viên render mới duy nhất từ 61 nhóm Nhật + 84 nhóm Babel − 2 trùng. Không trộn primary/POT, không coi đã kiểm thử game; giữ FPS nguyên dạng riêng.

- Lô 226: đồng bộ tiêu đề Wiki chữ thường/chữ hoa theo nguồn Babel fingerprint exact: xe tải bị phá hủy, đợt tiến công, công sự, hàng tiếp tế, dây kéo thương binh, không kích, tác dụng cấp bậc.

- Lô 227: thêm 49 biến thể tiêu đề Cẩm nang chữ thường khớp fingerprint Babel và nguồn user, 6 tên giữ nguyên. JSON render bổ sung hiện có 192 khóa khác nguồn, độc lập với 30.022 primary và 12.042 catalog. Không phải 192 câu mới hay độ phủ runtime.

- Lô 228: thêm 3 biến thể chữ hoa đầu từ Effort, Good, Retreat, exact fingerprint. JSON render bổ sung 195 khóa. Đối chiếu Nhật v1.1.3 so với commit trước: 214 key mới; 196 khớp primary đều đã điền (183 thuộc delta), không phải full .277 extraction.

- Lô 229: QA 727 nhãn exact cross-reference; sửa 11 trường hợp có căn cứ, đặc biệt hai tooltip phím tắt bị hiểu sai, cơ cấu lực lượng, trạng thái ngừng chỉ huy và nhãn UAV.

- QA lô 230: 24.771/30.022 khóa (82,51%), 24.753 khác tiếng Anh, 18 nguyên văn; bản gốc 22.684/27.634, delta 2.087/2.388. 5.251 blank = 3.052 dạng nguồn có căn cứ + 2.199 chưa quyết định. Lô 221–229 thêm 2 primary, sửa 21 primary, 7 catalog; 195 ứng viên render exact riêng (195/195 QA tĩnh, 0 numeric flags), 300 kiểm hiển thị PENDING; 75 key context /119 ứng viên. 34 blob bản chính/metadata kiểm SHA, 14 pin, 22 tests, 0 lỗi cấu trúc, 211 numeric flags cũ, 271 cờ width. Chưa kiểm thử game, không tự trộn/nạp loader.

- Lô 231: thêm 12 nhãn role/status (AMM, ATG, CRW, ENG, EVC, MED, MTR, RFL, SNP, SPT, SUP, building). Nguồn Nga public .256 làm bằng chứng bổ trợ, không chép bản dịch; đối chiếu tên vai trò trong source user.

- Lô 232: thêm nades, sửa mẫu HUD đạn và trạng thái vượt giới hạn lực lượng; đủ token và ngữ cảnh nguồn game.

- Lô 233: đối chiếu thêm tài nguyên Nga .256 (8.643 khóa unique). 533 key ngoài primary/POT/195 render; 174 ứng viên tương thích riêng (86 native, 88 alias), 10 dạng nguồn giữ, 349 chưa đủ căn cứ hoặc chỉ thuộc bản cũ. Không nhập chung file .275/.277, không chép bản dịch hiện có, không tính 174 câu chính mới.

- Lô 234: sửa 3 nhãn radio/chỉ huy; 3 ứng viên context OVER, STATUS, SPECIALIST. Không thay nghĩa chung của UI ngoài phạm vi.

- Lô 235: đo 11 nhãn role bằng Inter tham chiếu 18 px (6 tỷ lệ ≥2,5×, chưa biết font/cột game); thêm 24 ứng viên runtime, phân biệt primary/context/alias .256. 102 khóa primary còn trống trong exact reference Nga (15 chưa quyết định).

- 236: +1 key, 1 correction; exact multiline source anchors for `building` and `fire`.

- 237: QA độc lập 24.785/30.022 (82,56%), 5.237 trống = 3.054 quyết định dạng nguồn + 2.183 chưa quyết định; +14 khóa chính, 6 sửa, 2 quyết định. 174 ứng viên .256 tách riêng khỏi 195 ứng viên render hiện hành; 22/22 test, 0 lỗi cấu trúc; 325 runtime PENDING, chưa game fit.

- 238: 4 sửa thuật ngữ UI, không thêm key: seats, generals, training, SEATS. Đối chiếu tiêu đề guide và POT .275.

- 239: rà chéo SEATS xác nhận dùng cả thống kê chỗ ngồi phương tiện và vị trí người chơi; giữ flat CHỖ, context đã tách chính xác.

- 240: đọc lại main + QA độc lập 24.785/30.022 (82,56%), +14 key và 9 chỉnh sửa thuần trong đợt. Giảm 6 lượt lệch dòng tiêu đề ngắn (34→28), 20 khác biệt distinct còn cần context. 328 runtime PENDING; chưa thử trực tiếp.

- 241: đối chiếu 3.019 key từ bản Nga .261, 12 chuỗi ngoài primary/POT/195 khớp fingerprint .275 chính xác, tự dịch và xuất riêng (không tăng số primary). Chưa runtime.

- 242: phát hiện tham chiếu v0.1.277 mới công bố 12:00 VN (13.981 khóa). Đối chiếu được 9.694 row chính, 169 blank (120 dạng nguồn, 49 chưa quyết định); ngoài primary/POT/195 có 2.974 khóa, 695 ứng viên đã dịch/đối chiếu chính xác, 5 dạng nguồn, 7 aligned còn chờ và 2.267 chưa khớp. 122/125 khóa novel thêm trong diff .277 của tác giả đã xử lý; 45 alias .256 đã có bằng chứng thành viên .277 độc lập. Không cộng vào số row chính, không dùng bản dịch ngoại, không thử runtime.

- 243: thêm 482 exact dynamic render key .277 (đếm số lượng trong game, quân hàm, ngày tháng, phòng chơi, lưu game, hiệu năng và UI). Tổng 1.177 ứng viên từ tham chiếu .277 mới, 18 cờ số đã giải thích: tháng và viết tắt quân hàm. Còn 1.785 key tham chiếu novel chưa khớp +7 pending +5 giữ nguyên. Không cộng row chính, chưa thử game.

- 244: +1 primary OWN → TỰ CHIẾN ĐẤU, exact .277 SQ status và hướng dẫn user-source. Không áp cho own chữ thường.

- 245: +316 exact .277 UI/render (kết quả trận, tọa danh bản đồ, vị trí lobby, nhãn tiểu đội, phím tắt, thẻ đơn vị); 3 mẫu chỉ đơn vị/placeholder giữ nguồn, không đếm dịch. Tổng 1.493 ứng viên tham chiếu .277 mới, còn 1.466 novel chưa khớp +7 pending +8 giữ; chưa thử runtime.

- 246: QA độc lập tổng 24.786/30.022 primary (82,56%), 5.236 trống = 3.054 quyết định dạng nguồn +2.182 chưa quyết định. 1.505 ứng viên render mới (12 .275, 1.493 .277), tổng 1.700 hiện hành, 45 trùng alias cũ .256 được tính một lần. 26.740 core+POT, 28.440 optional distinct dictionary keys nếu ghép current render, không phải runtime coverage. 46 blob và 14+6 pin, 22/22 test, 0 lỗi primary/POT/render, 19 số dạng tháng/quân hàm/locale đã giải thích. 449 PENDING, chưa chạy game.

- 247: lập ưu tiên 1.466 key novel .277 chưa khớp. 144 exact substring qua biên từ, gồm 95 suffix/cụm cuối câu có thể đối chiếu ngay; 4 exact .261 (3 trùng substring, 1 riêng), 846 formatted, 475 context. Đây là tín hiệu rà, không phải quyết định không hiển thị. Không đổi số dịch.

- 248: xử lý 145 exact .277 render fragments: 95 source suffix, 49 source substring, 1 older .261 cross-reference + parallel user status. 0 lỗi định dạng/số, tất cả có anchor user-source. Tổng 1.638 .277 candidates, 1.321 novel chưa đối chiếu +7 aligned pending +8 preserve. Không cộng primary, chưa runtime.

- 249: 13 sửa primary theo exact POT interrogation + current .277 compass variants. FROM THE TOP → NÓI LẠI TỪ ĐẦU; where you took me → chỗ tôi bị bắt; hướng địa lý không phải tên phe.

- 250: sửa 2 template primary theo exact .277 count render, bỏ lặp từ NGƯỜI/KHOẢNG trong phần tĩnh (không bỏ placeholder).

- 251: +258 exact .277 render câu thẩm vấn/radio, 149 thay đối số từ primary có ngữ cảnh, số lượng, hướng địa lý, nhãn UI. Giữ 8 mẫu literal; sửa 26 label GUN count có loại từ KHẨU. Tổng 1.896 .277 render, còn 1.055 novel chưa khớp +7 aligned pending +16 giữ. 15 primary chỉnh ở 249–250, không đổi số primary fill.

- 252: 3 sửa primary ngữ cảnh PERF map ON/BUILT IN và host-room HELD FROM cap; giữ nguyên token.

- 253: +164 exact .277 UI/hiệu năng/bảng kết quả, thông báo kết nối, map/nhãn căn cứ và trạng thái; 1 mẫu FPS literal giữ nguồn. Tổng 2.060 maco .277, còn 890 novel chưa đối chiếu +7 aligned pending +17 source preserve. 18 sửa primary lô 249–252. Chưa runtime.

- 254: sửa grounded by the %s theo campaign_air.gd (không thể cất cánh do %s), không phải bị giữ lại chung chung.


## 2026-12-27 13:05 VN — QA 248–256
- Primary: 24.786/30.022 (82,56%), 19 mục hiệu đính, không thêm khóa primary. 5.236 trống, gồm 3.054 quyết định dạng nguồn và 2.182 chưa quyết định.
- Thêm 1.057 exact render .277; tổng 2.757 current candidates, 26 ứng viên dynamic cũ hiệu đính. 2.550 Maco novel / 2.974, còn 396 chưa khớp, 21 giữ dạng nguồn, 7 aligned chờ.
- 54 blob đối chiếu, 22 unit tests, 0 lỗi static, 211 cờ số baseline không đổi, 31 exception số render đã rà. 119 cờ chiều rộng tham chiếu, không phải lỗi game. Chưa test game/loader.
- Commit dữ liệu: 6f539850950e5d2c6e5c4d04ed3141f3902e8fe4


## 2026-12-27 13:35 VN — QA 257–266
- Primary 24.789/30.022 (82,57%): +3 khóa, 8 hiệu đính theo POT/class roles; 5.233 trống, trong đó 3.072 quyết định dạng nguồn, 2.161 chưa quyết định.
- +358 Maco .277, +2 POT .277 mới; xuất flat 2 nhãn ảnh user đã ghi. Tổng current render 3.119, optional union 29.862 exact dictionary keys (không phải số câu hay độ phủ game).
- POT .277 độc lập v0.5.2 commit eaa95fe: 12.920 records /12.581 unique; 156 mới (151 đã có, 2 vừa dịch, 3 chờ), 11 bỏ so .275. 12.191 có giá trị, 360 giữ dạng nguồn, 30 chờ. Thêm context SAVES BẢN LƯU trong patch notes, bảo toàn TIẾT KIỆM cho performance.
- 71 blob kiểm hash trước commit, 22 tests; 211 cờ số baseline không đổi; 32 ngoại lệ số render đã rà. Không có xung đột trong union; 34 nhãn kiểm tra hiển thị ưu tiên, PENDING. Actual game/loader NOT_TESTED.
- Commit dữ liệu: cd28ba5657c12b6085bbb44c224e4c5a616c0913
