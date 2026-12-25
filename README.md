# Fishing Angler

Trò chơi câu cá low-poly giữa một hệ sao nhỏ, làm bằng Godot 4.8. Một chú mèo phi hành gia đi qua từng hành tinh bé xíu, câu đủ cá để nhận bảy huy hiệu, rồi tìm đường tới con cá cuối cùng.

Một trò chơi của TT.

## Có gì trong game

- Bảy hành tinh có thời tiết, trọng lực, loài cá và động vật riêng: Emberfall, Dunara, Mudgrave, Verdant, The Driftwreck, Lilymere, Frostholm. Hành tinh thứ tám, Hush, hiện ra khi đủ bảy huy hiệu.
- Giằng co với cá bằng Q W E R và Space theo nhịp nhạc. Cá có 1 đến 5 sao, tính bằng kg.
- Sáu loài thú dữ, mỗi loài ba kiểu đánh. Không đánh lại được, phải nhìn dáng lấy đà mà né.
- Bảy ngôi làng, mỗi hành tinh một làng: mở cửa vào nhà, leo tháp, lên giường ngủ, nói chuyện, nhận việc dân làng nhờ, càng thân càng có quà. Thân với cả bảy thì ghép được một công thức nấu ăn.
- Lái tàu giữa các hành tinh, bản đồ lớn, khảm ngọc cá, túi chín ô và rương, thành tựu, cưỡi sâu cát và trượt tuyết.
- Mỗi thế giới mới có địa hình khác nhau.

## Phím chính

| Phím | Việc |
|---|---|
| WASD, chuột, Shift | Di chuyển, nhìn, chạy nhanh |
| Space | Nhảy; bấm lần nữa trên không rồi giữ để bay |
| Chuột trái | Câu cá: giữ lấy đà, thả để quăng |
| F | Lên xuống tàu, cửa hàng, rương, tương tác |
| Q W E R, Space | Giằng co với cá |
| 1-9, lăn chuột | Chọn ô trên thanh đồ; ô thuốc thì bấm số là uống |
| ~ | Uống lại loại thuốc vừa dùng; giữ để chọn |
| E, Q | Khảm ngọc, đánh dấu chỗ đang đứng |
| G | Gọi hoặc cất tàu; giữ để mở vòng chọn đồ |
| C, R, P | Đổi góc nhìn, ống nhòm, chụp ảnh |
| M, J, Esc | Bản đồ, sổ tay, tạm dừng |

## Mở mã nguồn

1. Tải [Godot 4.8](https://godotengine.org/download) bản thường.
2. Mở Godot, chọn **Import** rồi chọn file `project.godot`. Lần đầu mở sẽ mất một lúc để nạp âm thanh.
3. Bấm F5 để chơi.

Các bài kiểm tra nằm trong `Tests`, ví dụ: `godot --headless --path . res://Tests/ShipChecks.tscn`

## Ghi công

Nhạc và tiếng động lấy từ OpenGameArt, giấy phép CC0. Danh sách đầy đủ ở [AM_THANH.md](AM_THANH.md).
