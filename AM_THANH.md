# Danh sách âm thanh cho Fishing Angler

Đã tải đủ 17 bản nhạc và 52 tệp tiếng động, cắt gọt thành 362 tiếng ngắn (tính cả tiếng tự tạo) trong `Audio/sfx` và 17 bài trong `Audio/music`, thêm 4 bài giằng co tự soạn. Bảng tiếng nào dùng tệp nào nằm trong `Audio/SoundBank.gd`; muốn đổi to nhỏ thì sửa số `db` ở đó.

- **Giấy phép:** trang của mọi tệp đều ghi CC0, tức là dùng tự do, kể cả bán game, không bắt buộc ghi tên. Bản N5 và T9 còn có giấy phép khác để chọn; ta chọn CC0. Game có trang Ghi công đủ tên tác giả ở màn hình chính.
- **Nguồn:** tất cả lấy từ OpenGameArt. Bấm tên tệp để mở trang và nghe thử.
- **Cần tai người nghe:** các tiếng được chọn và cân âm lượng bằng số đo, chưa ai nghe thử từng tiếng. Tiếng nào nghe không hợp thì đổi.

## Phần A. Kế hoạch dùng ở đâu

"Tự tạo" là tiếng làm bằng code, xem phần C.

### 1. Nhạc nền

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Màn hình chính, lúc chờ vào game | N7 | Êm và chậm, vặn nhỏ hơn ở Lilymere |
| Phim mở đầu | N1 |  |
| Verdant ban ngày | N2 | Xen quãng nghỉ 1-2 phút chỉ còn tiếng thiên nhiên |
| Verdant ban đêm | N15 | Âm lượng thấp hơn ban ngày |
| Cửa hàng, tủ đồ trên đảo mây | N3 | Chuyển dần khi tới gần |
| Dunara | N4 |  |
| Ốc đảo Giếng Sao, Lăng Pharaoh | N5 |  |
| Frostholm, Đêm Giáng sinh | N6 | Đêm Giáng sinh thêm chuông leng keng (tự tạo) |
| Lilymere | N7 |  |
| Nghĩa địa Bùn | N8 |  |
| Mê cung Halloween | N9 |  |
| Emberfall | N10 |  |
| Xác Tàu Trôi | N11 |  |
| Lõi động cơ, Tín hiệu cuối | N12 |  |
| Bay trong vũ trụ | N13 |  |
| Kraken, Rồng Ngủ thức giấc, sâu cát tấn công | N17 | Chỉ bật khi đang nguy hiểm, hết thì trả lại nhạc hành tinh |
| Hush | N15 | Bản chậm hơn |

### 2. Tiếng nền thiên nhiên (lặp nhỏ, tuỳ nơi đứng)

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Verdant ngày: chim, rừng | T24, T28 | Gần sông thêm tiếng nước chảy T8 |
| Verdant đêm: dế | T25 | Nhỏ dần khi trời sáng |
| Bờ biển Verdant và Lilymere: sóng, hải âu | T29, T30, T22, T23 | To dần khi gần nước |
| Trên cao, đảo mây: gió | T33 | Càng cao càng to |
| Sa mạc: gió cát | T33 hạ giọng | Ốc đảo thì gió lặng, thêm chim T24 và nước T8 |
| Băng: gió lạnh | T34 |  |
| Đầm lầy: ếch, bọ, sủi bùn | T26, T27, T2, T8 | Khu cá sấu thì ếch im bặt |
| Lửa: dung nham sôi, lửa | T36 hạ giọng, T38 | Gần hồ dung nham thì to |
| Xác Tàu: máy chạy, kim loại cọt kẹt | T7, T4 |  |
| Vũ trụ: gió vũ trụ | T35 |  |
| Hang rồng, lăng mộ: nước nhỏ giọt | T39 | Có tiếng vang |
| Lặn dưới nước | T36 | Mọi tiếng khác bị ù đi |

### 3. Chú mèo

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Bước trên cỏ, đất, đá | T12 | Đổi cao độ mỗi bước cho đỡ lặp; chạy thì dày hơn |
| Bước trên cát | T14 |  |
| Bước trên tuyết, băng | T13 | Trên băng thêm tiếng lạo xạo nhỏ |
| Bước trên kim loại (Xác Tàu) | T15 |  |
| Bước trên cầu gỗ, trong bùn, nước nông | T5, T8 |  |
| Nhảy, đáp đất, trượt dốc | T5 | Rơi càng cao đáp càng nặng |
| Đai tên lửa mức 1 và 2, cạn nhiên liệu | T41, tự tạo | Mức 2 cao giọng hơn |
| Bơi, ngụp, lên bờ | T8 |  |
| Kêu khi vui, khi bị đau, khi được cá lớn | T17, T18, T19 |  |
| Đứng yên lâu thì gừ | T16 | Rất nhỏ |
| Còn dưới 30 máu: tim đập | T46 | Hết khi hồi máu |
| Gục và sống lại | T11, T17 |  |
| Uống thuốc máu, thuốc điều nhiệt, tàng hình | T36, T1 |  |
| Quá nóng, quá lạnh: vòng điều nhiệt báo | Tự tạo | Bíp thưa, gần cạn thì dồn |
| Bật đèn pin, ống nhòm | T5 |  |
| Vượt kỷ lục nhảy xa | T50 |  |

### 4. Câu cá

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Lấy đà, vung cần, dây bay | T5, tự tạo | Lấy đà càng lâu giọng càng cao |
| Phao chạm nước / mây / cát / dung nham / bùn | T8, T33, T14, T38, T8 | Mỗi nơi một tiếng |
| Phao nhấp nhô lúc chờ | T37 |  |
| Cá cắn câu | T47, T8 | Tiếng quan trọng nhất, luôn nghe rõ |
| Vòng số hiện ra, bấm trúng, bấm trượt | Tự tạo, T9 | Trúng liên tiếp thì nốt nhạc cao dần |
| Cuộn dây, dây căng | Tự tạo | Càng căng càng nhanh |
| Cá quẫy, nhảy khỏi nước | T8 | Cá to tiếng trầm hơn |
| Câu được: Thường, Khá hiếm, Hiếm, mức 4 | T11 (bốn đoạn khác nhau) | Loài mới thì thêm T50 |
| Cá sổng | T11, T17 |  |
| Được ngọc | T45 |  |
| Nhận huy hiệu | T11, T47 |  |
| Câu Cá Sấu Cổ | T3, T8 | Gầm khi giằng co |

### 5. Thú và sinh vật

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Bướm, cừu mây | T2 |  |
| Lạc đà | T2 hạ giọng |  |
| Cánh cụt | T20 |  |
| Gấu trắng: gầm gừ, lao tới, tát | T21 |  |
| Cá sấu: ngáy, thức giấc, đớp | T2, T3 |  |
| Cá mập: lượn gần, táp | T8, T3 | Có nhịp trầm dồn dần khi nó tới gần (tự tạo) |
| Bọ cạp, thằn lằn magma | T3 |  |
| Quạ | T2 |  |
| Dân làng nói: cừu, cánh cụt, lạc đà, quạ | T2, T20 | Dùng chung tiếng với con vật ngoài đồng |
| Dân làng nói: robot, thằn lằn, rùa | Tự tạo | Bíp bo mềm, tặc lưỡi, tiếng ừm trầm |
| Đồ trong làng: cửa gỗ, cửa sắt, rèm vải, mành sậy, gõ cửa, chuông, cồng, đe, tù và, khung dệt, cờ lê, hơi nước, dây thừng | Tự tạo | Cửa làm bằng gì thì kêu tiếng ấy |
| Cá voi: hát, phun nước | Tự tạo, T8 | Nghe được từ rất xa |
| Robot gác: đi tuần, phát hiện, bắn | T6 |  |
| Sâu cát: rung đất, trồi lên, lặn xuống | T49, T3, tự tạo | Rung nghe trước khi thấy |
| Kiến sư tử: kẹp càng, giằng | T1, T3 |  |
| Rồng Ngủ: ngáy, cựa mình, gầm, phun lửa | T2, T3, T38 |  |
| Kraken: gầm, quật vòi | T3, T8, T49 |  |
| Cảnh báo chung khi có con vật sắp đánh | Tự tạo | Một tiếng ngắn, mọi con dùng chung |

### 6. Khu khó

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Vào khu, thắp đèn 1 / 2 / 3 | T11, T47 | Mỗi đèn cao hơn một nốt |
| Mở rương | T44, T45 |  |
| Đảo Mây Bão: sét đánh, gió giật, mây tan | T5, T33, T4 | Sét đánh cả chùm, lệch nhịp nhau |
| Thung lũng Sâu Cát: thanh tiếng động, sâu nghe ngóng | Tự tạo, T46 |  |
| Đầm cá sấu ngủ: giẫm cành khô, ngáy | T1, T2 |  |
| Lõi động cơ: tia quét, trúng tia | T43, T6 | Tia lại gần thì ù to |
| Mắt Bão: lá sen chìm, mưa bão | T8, T31 |  |
| Hồ Băng Nứt: rạn, vỡ, rơi xuống nước | T4, T40, T8 |  |
| Miệng Núi Lửa: dung nham dâng, bom lửa | T36, T49, T38 | Dâng thì có hồi còi trầm |

### 7. Sự kiện thời tiết

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Báo trước mọi sự kiện | T4 (cồng) |  |
| Bão cát, bão tuyết, tuyết rơi | T33, T34 | Nấp sau đá thì nhỏ đi |
| Lốc xoáy, lốc lửa | T33, T38 | Mỗi cột một tiếng riêng, nghe được hướng |
| Kiến sư tử lún cát | T3, T1 |  |
| Tuyết lở, từng đợt | T40, T49, tự tạo |  |
| Núi lửa phun, đá rơi, động đất | T49, T51, tự tạo |  |
| Bão sương mù | T34 rất nhỏ | Các tiếng khác nghe xa hơn |
| Bão điện từ: sét tím, tia điện | T32, T6 | Nhạc bị méo theo |
| Mưa giông, mưa nhẹ, sấm | T31, T32, T5 | Sấm đến sau chớp, tuỳ khoảng cách |
| Cầu vồng hiện | T47 |  |

### 8. Kịch bản ẩn

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Tìm ra bí mật, xong bí mật, nhận trang phục | T44, T11, T45 |  |
| Cây Đầu Tiên | T28, T47 |  |
| Lăng Pharaoh: gạch lún, đá rơi, cửa đá mở | T51, T1, T5 |  |
| Đêm Giáng sinh: chuông, gói quà | T47, T4 |  |
| Kraken: xoáy nước | T8, T32 |  |
| Mê cung Halloween: ma cười, cửa kẹt | T2, T4 |  |
| Rồng Ngủ: nhặt vảy, làm rồng giật mình | T45, T2 |  |
| Tín hiệu cuối: rè sóng, bíp theo nhịp | T6, tự tạo |  |

### 9. Tàu và du hành

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Nhẫn phát tia, tàu phóng to / thu nhỏ | T6, tự tạo | Có tiếng hút của hố đen nhỏ |
| Tàu dựng đứng, bung chân đáp | T1, T4 |  |
| Leo thang, vào cửa | T5 |  |
| Cất cánh, hạ cánh | T42, T41 |  |
| Bay thường, tăng tốc, trong khoang | T41 | Trong khoang nghe đục hơn |
| Luồng sáng hút lên / thả xuống | T43, tự tạo |  |
| Khoá mục tiêu, bay tự động, tới nơi | T6, T11 |  |
| Chạm ranh giới hệ sao | T7 |  |

### 10. Giao diện

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Rê vào nút, bấm, quay lại, nút bị khoá | T10, T9 |  |
| Mở túi đồ, sổ cá, bản đồ, lật trang | T1 |  |
| Mua, bán ngọc, không đủ gemi | T1, T45, T10 |  |
| Nâng vòng điều nhiệt | T11 |  |
| Mở tủ đồ, thay trang phục | T1 (vải), T10 |  |
| Bật tắt công tắc, kéo thanh trượt | T5, T10 |  |
| Lưu game, tạo thế giới mới | T47, T11 |  |

### 11. Các đoạn phim

| Khi nào | Tệp | Ghi chú |
|---|---|---|
| Câu được loài mới: máy quay lia, cá vút lên | T8, T5, T11 | 4-6 giây, bỏ qua được |
| Cá mức 4: mỗi con một cảnh | N17, T3, T49 |  |
| Mở đầu: phòng cúp của mèo, đồng hồ, tiếng gừ | N1, T16, T52 | Chữ hiện kèm tiếng gõ |
| Mở đầu: lái tàu lên đường, hố đen mở ra nuốt cả con tàu | N13, T42, T49, tự tạo | Nhạc tắt khi hố đen hiện, còi tàu báo động |
| Mở mắt ở Verdant | T24, T17 | Nhìn bằng mắt chú mèo, khung hình sáng dần |
| Kết: trong khoang tàu, lắp từng huy hiệu vào găng | T1, T47 | Bảy huy hiệu là bảy nốt đi lên |
| Kết: búng tay | T48 | Im lặng hoàn toàn nửa giây trước đó |
| Kết: hố đen mở trước mũi tàu, hút tàu rồi nuốt màn hình | Tự tạo, T49 | Bảy hành tinh đứng yên |
| Lời cảm ơn | N16 |  |
| Câu được Cá Cuối Cùng, treo ảnh vào khung trống | N15, T4 |  |

## Phần B. Các tệp đã tải

### Nhạc (38 MB)

| Mã | Tệp | Dung lượng | Tác giả | Nội dung |
|---|---|---|---|---|
| N1 | [the_field_of_dreams.mp3](https://opengameart.org/content/the-field-of-dreams) | 3,4 MB | pauliuw | Bản hoà tấu nhẹ, khoảng 1 phút 24 |
| N2 | [calm_theme.ogg](https://opengameart.org/content/calm-theme) | 1,3 MB | pebonius | Nhạc êm để dạo chơi |
| N3 | [TownTheme.mp3](https://opengameart.org/content/town-theme-rpg) | 1,3 MB | cynicmusic | Đàn hạc và sáo, kiểu thị trấn |
| N4 | [desertvibes.mp3](https://opengameart.org/content/desert-theme-0) | 3,0 MB | Tarush Singhal | Nhạc sa mạc |
| N5 | [v312.ogg](https://opengameart.org/content/egyptian-meditation-music) | 1,8 MB | HaelDB | Nhạc thiền Ai Cập, kiểu đền thờ |
| N6 | [Snowfall (Looped ver.).ogg](https://opengameart.org/content/snowfall) | 878 KB | Kistol | Nhạc tuyết, lặp liền mạch |
| N7 | [Cleyton RX - Underwater.mp3](https://opengameart.org/content/underwater-theme) | 6,8 MB | CleytonKauffman | Nhạc dưới nước |
| N8 | [swamp_in_game.ogg](https://opengameart.org/content/swamp-theme-loop) | 306 KB | beardalaxy | Nhạc đầm lầy, lặp |
| N9 | [GameMusic_ForestTheme_24.mp3](https://opengameart.org/content/dark-forest-theme) | 1,9 MB | cynicmusic | Ghi ta mộc và đàn dây, ma mị |
| N10 | [Danish Mega Pony v. 4 OST - Track 02 (Fire Level).mp3](https://opengameart.org/content/fire-level) | 1,3 MB | Spring Spring | Nhạc màn lửa, dồn dập |
| N11 | [space_echo.ogg](https://opengameart.org/content/space-echo) | 2,0 MB | Centurion_of_war | Nhạc vũ trụ chậm |
| N12 | [Factory.ogg](https://opengameart.org/content/factory-ambiance) | 2,5 MB | yd | Nhạc khu công nghiệp |
| N13 | [outer_space.mp3](https://opengameart.org/content/outer-space-loop) | 1,7 MB | wipics | Nhạc không gian, lặp |
| N14 | [magic space.mp3](https://opengameart.org/content/magic-space) | 2,2 MB | CodeManu | Đoạn ngắn, viễn tưởng, bay bổng |
| N15 | [song17.mp3](https://opengameart.org/content/happy-lullaby-song17) | 442 KB | cynicmusic | Chuông và rải hợp âm, kiểu hát ru |
| N16 | [Rising_Moon.mp3](https://opengameart.org/content/fantasy-rising-moon) | 5,4 MB | RandomMind | Nhạc đêm gió, kỳ ảo |
| N17 | [lava_dungeon_8-bit.mp3](https://opengameart.org/content/lava-dungeon-battle) | 1,5 MB | Sorth | Nhạc chiến đấu 8-bit |

### Tiếng động (44 MB)

| Mã | Tệp | Dung lượng | Tác giả | Nội dung |
|---|---|---|---|---|
| T1 | [80-CC0-RPG-SFX.zip](https://opengameart.org/content/80-cc0-rpg-sfx) | 1,8 MB | rubberduck | 80 tiếng: xu, ngọc, lật trang, xích, khoá, đá, gỗ, phép, quái |
| T2 | [80-CC0-creature-SFX.zip](https://opengameart.org/content/80-cc0-creature-sfx) | 1,9 MB | rubberduck | 80 tiếng: gầm, tru, ngáy, bọ, ăn, sủa, tiếng dễ thương |
| T3 | [80-CC0-creature-sfx-2.zip](https://opengameart.org/content/80-cc0-creture-sfx-2) | 1,9 MB | rubberduck | Thêm: tấn công, bọ, gầm, giậm chân, nhớt |
| T4 | [100-CC0-SFX.zip](https://opengameart.org/content/100-cc0-sfx) | 2,9 MB | rubberduck | 100 tiếng: chuông, cửa, nổ, kính vỡ, cồng, kim loại, giấy, lò xo |
| T5 | [sfx_100_v2.zip](https://opengameart.org/content/100-cc0-sfx-2) | 2,4 MB | rubberduck | 100 tiếng: bước chân nhiều loại, gió, cửa, đá, sấm, công tắc, gỗ |
| T6 | [sci-fi-sfx.zip](https://opengameart.org/content/50-cc0-sci-fi-sfx) | 2,4 MB | rubberduck | 50 tiếng: bíp, dịch chuyển, tên lửa, bàn phím máy, nổ, vòng lặp |
| T7 | [sfx_loops.zip](https://opengameart.org/content/30-cc0-sfx-loops) | 3,5 MB | rubberduck | 30 vòng lặp: máy chạy, báo động, nền, nước sôi, mưa |
| T8 | [water-splash-slime-sfx.zip](https://opengameart.org/content/40-cc0-water-splash-slime-sfx) | 2,3 MB | rubberduck | 15 tiếng tạt nước, 16 tiếng bùn nhớt, bong bóng, nước lặp |
| T9 | [FisheefectsComplete.zip](https://opengameart.org/content/fisheefects) | 4,3 MB | You're Perfect Studio | Bộ tiếng của một game câu cá: điểm, con trỏ, bong bóng |
| T10 | [ui_ogg.zip](https://opengameart.org/content/ui-sound-effects-button-clicks-user-feedback-notifications) | 231 KB | Robin Lamb | Tiếng nút bấm từ nhạc cụ thật |
| T11 | [jingleSounds_Kenney.zip](https://opengameart.org/content/85-short-music-jingles) | 1,1 MB | Kenney | 85 đoạn nhạc báo tin ngắn |
| T12 | [Fantozzi-footsteps.7z](https://opengameart.org/content/fantozzis-footsteps-grasssand-stone) | 476 KB | Fantozzi | 12 bước chân trên cỏ, cát, đá |
| T13 | [SnowWalk.zip](https://opengameart.org/content/walking-on-snow-sound) | 21 KB | IgnasD | Bước trên tuyết |
| T14 | [sand_footsteps.mp3](https://opengameart.org/content/water-splash-and-sand-footsteps) | 333 KB | Peludo | Bước trên cát |
| T15 | [metal_steps_48k24b.7z](https://opengameart.org/content/metal-footsteps-on-concrete) | 672 KB | Thimras | 25 bước chân kim loại |
| T16 | [cat_purrsleepy_loop.wav](https://opengameart.org/content/cat-purr-meow) | 499 KB | Kerzoven | Mèo gừ, lặp |
| T17 | [cat_softmew.wav](https://opengameart.org/content/cat-purr-meow) | 219 KB | Kerzoven | Mèo kêu nhỏ |
| T18 | [cat_mewfood.wav](https://opengameart.org/content/cat-purr-meow) | 100 KB | Kerzoven | Mèo đòi ăn |
| T19 | [cat_mewpurr.wav](https://opengameart.org/content/cat-purr-meow) | 124 KB | Kerzoven | Mèo kêu vui |
| T20 | [penguin.zip](https://opengameart.org/content/penguin-sounds) | 52 KB | AntumDeluge | Cánh cụt |
| T21 | [bear.zip](https://opengameart.org/content/bear-growls) | 115 KB | AntumDeluge | Gấu gầm |
| T22 | [Seagull Ambient 2.wav](https://opengameart.org/content/solo-seagull-sound-effects) | 274 KB | Rango Mango | Hải âu |
| T23 | [Seagull Ambient 4.wav](https://opengameart.org/content/solo-seagull-sound-effects) | 182 KB | Rango Mango | Hải âu, tiếng khác |
| T24 | [birds-isaiah658.ogg](https://opengameart.org/content/ambient-bird-sounds) | 545 KB | isaiah658 | Chim hót ban ngày |
| T25 | [crickets.mp3](https://opengameart.org/content/crickets-ambient-noise-loopable) | 184 KB | Wolfgang_ | Dế đêm, lặp |
| T26 | [croak_01.mp3](https://opengameart.org/content/frog-croaks) | 13 KB | EZduzziteh | Ếch kêu |
| T27 | [croak_03.mp3](https://opengameart.org/content/frog-croaks) | 16 KB | EZduzziteh | Ếch kêu, tiếng khác |
| T28 | [Forest_Ambience.mp3](https://opengameart.org/content/forest-ambience) | 717 KB | TinyWorlds | Nền rừng, lặp liền mạch |
| T29 | [wave_02_cc0-18363__jasinski__alkaibeach.flac](https://opengameart.org/content/beach-ocean-waves) | 404 KB | jasinski | Sóng vỗ bờ |
| T30 | [wave_03_cc0-18363__jasinski__alkaibeach.flac](https://opengameart.org/content/beach-ocean-waves) | 368 KB | jasinski | Sóng vỗ bờ, tiếng khác |
| T31 | [Rain OGG.zip](https://opengameart.org/content/rain-loopable) | 2,7 MB | Ylmir | Bốn đoạn mưa, lặp |
| T32 | [rain-thunder.ogg](https://opengameart.org/content/rain-long-thunder) | 876 KB | WuxiaScrub | Mưa có một tiếng sấm dài |
| T33 | [wind woosh loop.ogg](https://opengameart.org/content/wind-whoosh-loop) | 252 KB | SketchMan3 | Gió rít, lặp |
| T34 | [wind.ogg](https://opengameart.org/content/icy-heights) | 957 KB | Écrivain | Gió lạnh |
| T35 | [space-wind.mp3](https://opengameart.org/content/space-winds) | 778 KB | aquinn | Gió vũ trụ |
| T36 | [bubbles-loop1-amp.wav](https://opengameart.org/content/bubble-sound-effects) | 428 KB | BMacZero | Sủi bọt, lặp |
| T37 | [bubbles-single1.wav](https://opengameart.org/content/bubble-sound-effects) | 28 KB | BMacZero | Một bong bóng |
| T38 | [fire-1.ogg](https://opengameart.org/content/fire-crackling) | 23 KB | AntumDeluge | Lửa nổ lách tách |
| T39 | [atmosbasement.mp3_.flac](https://opengameart.org/content/dripping-water-loop) | 1,3 MB | Independent.nu | Nước nhỏ giọt trong hầm |
| T40 | [25_sounds_from_avalanche_minigame.zip](https://opengameart.org/content/25-sounds-from-avalanche-minigame) | 291 KB | fvcalderan | 25 tiếng của một game tuyết lở |
| T41 | [rocket_engine.001.wav](https://opengameart.org/content/rocket-engine) | 1,2 MB | theMinesAreShakin | Động cơ tên lửa, ù trầm |
| T42 | [launch.7z](https://opengameart.org/content/rocket-launch) | 2,2 MB | qubodup | Tên lửa phóng |
| T43 | [laserbeam.flac](https://opengameart.org/content/laser-beam) | 328 KB | frosty ham | Tia laser kéo dài |
| T44 | [open chest.wav](https://opengameart.org/content/open-chest-sfx) | 446 KB | Oiboo | Mở rương, phòng bí mật |
| T45 | [gem-gather-stereo.wav](https://opengameart.org/content/gem-collect-sfx) | 51 KB | Bobjt | Nhặt ngọc |
| T46 | [heartbeat_fast_0.wav](https://opengameart.org/content/heartbeat-sounds) | 397 KB | bart | Tim đập nhanh, lặp |
| T47 | [pleasing-bell.wav](https://opengameart.org/content/pleasing-bell-sound-effect) | 109 KB | Spring Spring | Tiếng chuông trong |
| T48 | [snap_of_the_fingers1.wav](https://opengameart.org/content/snap-of-the-fingers-sounds) | 59 KB | Vinrax | Búng tay |
| T49 | [synthetic_explosion_1.flac](https://opengameart.org/content/synthesized-explosion) | 164 KB | qubodup | Tiếng nổ trầm |
| T50 | [winfretless.ogg](https://opengameart.org/content/win-jingle) | 37 KB | Fupi | Nhạc báo thắng ngắn |
| T51 | [break_stone.wav](https://opengameart.org/content/various-sound-effects-0) | 931 KB | Spring Spring | Đá vỡ |
| T52 | [typewriter1.wav](https://opengameart.org/content/typewriter-sounds) | 29 KB | Cassie-OrbitGames | Gõ máy chữ |

## Phần C. Tiếng tự tạo bằng code, không cần tải

| Tiếng | Cách làm |
|---|---|
| Vòng số hiện, bấm trúng | Nốt nhạc ngắn, cao dần theo chuỗi trúng |
| Nhạc giằng co, bốn mức khó (`fight_1` đến `fight_4`) | Soạn riêng: trống, trầm, đàn gảy, mõ gỗ; 88, 100, 110, 116 phách mỗi phút. Vòng số hiện ở một phách và khép lại đúng phách sau. Chưa ai nghe thử |
| Bấm trượt | Nốt trầm, tắt nhanh |
| Cuộn dây | Chuỗi tiếng tách, nhịp theo lực kéo |
| Vung cần | Tiếng gió quét ngắn |
| Vòng đỏ của sét, đá, bom lửa | Nhịp bíp dồn dần tới lúc rơi |
| Vòng điều nhiệt | Bíp hai nốt |
| Đai tên lửa | Tiếng phụt, đổi giọng theo mức |
| Rung đất | Tiếng trầm dưới 60 Hz |
| Nhịp cá mập, thanh tiếng động | Hai nốt trầm lặp, nhanh dần |
| Cửa, chuông, đồ nghề trong làng | Tiếng ồn lọc theo chất liệu; chuông, cồng, đe là vài nốt lệch nhau tắt dần. Chưa ai nghe thử |
| Hố đen | Âm trầm trượt xuống kèm tiếng hút ngược |
| Nhẫn, luồng sáng | Âm ngân rung nhẹ |
| Tín hiệu vô tuyến | Bíp kèm tiếng rè |
| Chuông Giáng sinh | Chuỗi chuông nhỏ |
| Cá voi hát | Âm trầm trượt chậm, có vang |

## Phần D. Cách âm thanh hoạt động trong game

- Bốn thanh âm lượng trong trang Cài đặt: tất cả, nhạc, tiếng động, tiếng nền thiên nhiên.
- Tiếng ngoài thế giới có hướng và nhỏ dần theo khoảng cách, nên nghe là biết cá sấu hay lốc ở phía nào.
- Nhạc chuyển êm khoảng 2 giây khi đổi nơi, và tự nhỏ lại khi cá cắn câu, khi có cảnh báo hoặc đang chiếu phim.
- Mỗi tiếng lặp nhiều (bước chân, tạt nước) có ít nhất 3 biến thể và đổi cao độ nhẹ.
- Tiếng báo nguy hiểm luôn được ưu tiên, không bị nhạc hay mưa át mất.
- Mở bảng tạm dừng thì tiếng động dừng, nhạc nhỏ lại.
