# Kiểm tra bản Việt hóa Defilade (độc lập, chỉ đọc)

Không sửa JSON, không chạy game, không cài mod và không yêu cầu kết nối mạng.
Cần Python 3.9+ và Git; không cần cài thư viện pip. Chạy từ thư mục gốc repo:

```powershell
python tools/qa_localization.py --root .
python tools/qa_localization.py --root . --json > qa-report.json
```

Hai phiên bản nguồn được ghim đúng commit trong script. Nếu checkout quá nông
và không có commit nguồn, công cụ sẽ báo lỗi rõ ràng thay vì tự động dùng nguồn
mới hơn. Có thể cung cấp bản snapshot đã xác minh của hai phiên bản qua
`--pinned-source-dir <thư_mục>` (cấu trúc `Source/*.json` và
`v0.1.275/*.json`, tách biệt khỏi thư mục bản dịch). Không cần tải game.

Khi đang sửa một lô và chưa cập nhật tiến độ/queue, chạy `--data-only`.
Sau khi hoàn tất lô, chạy đầy đủ để xác minh cả metadata.

- 14 tệp đầu ra: tổng khóa, thứ tự, khóa trùng trước khi parser ghi đè, khóa
  nguồn bị thay đổi, printf, placeholder, thẻ BBCode, xuống dòng, khoảng trắng
  và NFC. So bản cũ/delta độc lập.
- 5 phần catalog: khóa trùng, giá trị trống, trùng với bản chính, mâu thuẫn
  giá trị và phân hoạch catalog / giữ nguyên / chưa xử lý.
- Đối chiếu quyết định dạng nguồn và queue theo đúng đường dẫn + ordinal.
- So lại các mẫu ghép, biến thể dòng có nguồn, mẫu động, hậu tố số nhiều và
  context override được lưu; kiểm trạng thái danh sách thử hiển thị.
- Các thay đổi cách ghi số (vd. dấu thập phân, viết số bằng chữ) là **cờ rà
  nghĩa**, không tự đổi số hoặc coi là lỗi. Kiểm tra tĩnh không chứng minh
  mọi bản dịch đúng nghĩa hay thực sự hiển thị trong game.

Mã thoát: 0 = không có lỗi cấu trúc/metadata đã phát hiện; 1 = lỗi cần sửa;
2 = lỗi dữ liệu đầu vào. Bản thử trung tính của công cụ:

```powershell
cd tools
python -m unittest -v test_qa_localization.py
```

Đối chiếu lần đầu tại main `3838c637accbf8632f428e5d63f0447ba6373001`:
43/43 blob GitHub khớp byte snapshot; 14/14 ca kiểm thử tổng hợp đạt;
chạy trên bản dữ liệu thật 30.022 khóa và 5 catalog, 0 lỗi, 211 cờ số cần
rà đã có từ trước (116 chính và 95 catalog). Thời gian chạy kiểm độc lập
~0,6 giây trên máy thử, không tính tải dữ liệu. Kết quả ghi tại
`context/V0275_INDEPENDENT_QA_190.json`. Chưa chạy trực tiếp Defilade.

Bổ sung lô 193: kiểm riêng `context/V0277_SCREENSHOT_LABEL_CANDIDATES.json` (2 nhãn ngoài nguồn và 1 ứng viên context), không trộn vào 30.022 khóa hoặc catalog. Tổng 17 ca test tổng hợp đạt; không tự động cài vào game.

Bổ sung lô 199: kiểm 5.335 dòng audit còn trống (exact đường dẫn, ordinal, khóa nguồn, nhóm và độ phủ tập trống), đối chiếu nhóm queue và 14 thống kê từng file. 22/22 ca test tổng hợp đạt; kết quả độc lập `context/V0275_INDEPENDENT_QA_199.json`.
