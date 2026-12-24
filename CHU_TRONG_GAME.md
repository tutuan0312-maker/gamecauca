# Mọi chữ trong Fishing Angler

Trích thẳng từ game ngày 24/12/2026. Mỗi dòng có mã riêng (ví dụ E3), muốn sửa dòng nào bạn chỉ cần ghi mã và câu mới.

- `%s`, `%d`, `%.1f` là chỗ game tự điền tên hoặc số, khi viết lại cần giữ đủ và đúng thứ tự.
- `\n` là xuống dòng.
- Chữ lặp lại trong cùng một file chỉ ghi một lần.
- Tên riêng (hành tinh, cá, khu khó, bí mật, thành tựu) đã đổi sang tiếng Anh. Mục T và U có cột tên cũ để đối chiếu.

## Mục lục

- A. Màn hình chào và màn hình chính (35 dòng)
- B. Cài đặt (30 dòng)
- C. Ghi công (5 dòng)
- D. Menu tạm dừng (17 dòng)
- E. Phim và lời dẫn truyện (40 dòng)
- F. Hướng dẫn từng bước cho người mới (16 dòng)
- G. Trang Hướng dẫn trong menu (52 dòng)
- H. Màn hình lúc chơi: phím, vòng chọn, thanh máu, bản đồ, trọng lực (86 dòng)
- I. Câu cá: thông báo và vòng số (39 dòng)
- J. Sổ tay, thành tựu, nhật ký (135 dòng)
- K. Túi đồ, cửa hàng, trang phục (81 dòng)
- L. Chế độ chơi, vật phẩm (15 dòng)
- M. Máu, nhiệt độ, gục và hồi sinh, ghế, nhân vật (31 dòng)
- N. Tàu và hệ sao (30 dòng)
- O. Động vật, cưỡi thú, ổ nhện (88 dòng)
- P. Sự kiện thời tiết (50 dòng)
- Q. Khu thử thách (44 dòng)
- R. Bí mật và bia đá (122 dòng)
- S. Bảng admin (thế giới Cheat) (47 dòng)
- T. Hành tinh, huy hiệu, chỗ câu
- U. Cá và ngọc (30 loài)

## A. Màn hình chào và màn hình chính

**UI/Title.gd**

- **A1** Một trò chơi của TT
- **A2** Chơi
- **A3** Tạo thế giới mới
- **A4** Đổi hoặc xoá thế giới
- **A5** Màn hình
- **A6** Toàn màn hình
- **A7** Cửa sổ
- **A8** Cài đặt
- **A9** Phim mở đầu
- **A10** Ghi công
- **A11** Thoát
- **A12** GHI CÔNG
- **A13** Cảm ơn những người đã chia sẻ nhạc và tiếng động miễn phí.
- **A14** Quay lại
- **A15** THẾ GIỚI MỚI
- **A16** Núi, sông, biển của các hành tinh sẽ được tạo ngẫu nhiên. Vị trí hành tinh trong hệ sao giữ nguyên. Lượt chơi cũ vẫn còn.
- **A17** Thế giới %d
- **A18** Chế độ chơi
- **A19** Gục vẫn giữ đồ
- **A20** Tạo và chơi
- **A21** CHỌN THẾ GIỚI
- **A22** Mỗi thế giới có địa hình, sổ tay và túi ngọc riêng.
- **A23** Xoá %s
- **A24** XOÁ THẾ GIỚI?
- **A25** File lưu sẽ nằm trong Thùng rác của máy, lỡ tay thì vẫn lấy lại được.
- **A26** Giữ lại
- **A27** Xoá thế giới này
- **A28** CHƯA XOÁ ĐƯỢC
- **A29** File lưu đang bị khoá. Thế giới vẫn còn nguyên.
- **A30** Đang dựng %s…

**UI/UiKit.gd**

- **A31** Quay lại

**Fishing/Worlds.gd**

- **A32** Thế giới 1
- **A33** Thế giới %d
- **A34** Trung bình   ·   chưa câu con nào
- **A35** %s   ·   %d / 7 huy hiệu   ·   đã câu %d con


## B. Cài đặt

**UI/Options.gd**

- **B1** CÀI ĐẶT
- **B2** Mức đồ họa
- **B3** Hình ảnh
- **B4** Độ nét
- **B5** Khử răng cưa
- **B6** Tắt
- **B7** Vừa
- **B8** Bóng đổ
- **B9** Thấp
- **B10** Khung hình mỗi giây
- **B11** Tối đa
- **B12** Chống xé hình (khớp với màn hình)
- **B13** Toàn màn hình (F11)
- **B14** Điều khiển
- **B15** Độ nhạy chuột
- **B16** Giảm rung lắc và chớp sáng
- **B17** Ánh sáng và màu
- **B18** Độ sáng
- **B19** Độ rực màu
- **B20** Quầng sáng quanh đồ phát sáng
- **B21** Bóng tối trong khe và góc
- **B22** Âm thanh
- **B23** Tất cả
- **B24** Nhạc
- **B25** Tiếng động
- **B26** Thiên nhiên
- **B27** Về mặc định

**UI/Settings.gd**

- **B28** Thấp
- **B29** Vừa
- **B30** Rất cao


## C. Ghi công

**UI/Credits.gd**

- **C1** rubberduck, You're Perfect Studio, Robin Lamb, Kenney, Fantozzi, IgnasD, Peludo, Thimras, Kerzoven, AntumDeluge, Rango Mango, isaiah658, Wolfgang_, EZduzziteh, TinyWorlds, jasinski, Ylmir, WuxiaScrub, SketchMan3, Écrivain, aquinn, BMacZero, Independent.nu, fvcalderan, theMinesAreShakin, qubodup, frosty ham, Oiboo, Bobjt, bart, Spring Spring, Vinrax, Fupi, Cassie-OrbitGames
- **C2** Nhạc
- **C3** Tiếng động
- **C4** Nhạc và tiếng động lấy từ OpenGameArt.org, giấy phép CC0. Một số tiếng được tạo riêng cho game. Game làm bằng Godot Engine, giấy phép MIT.
- **C5** Một trò chơi của


## D. Menu tạm dừng

**UI/PauseMenu.tscn**

- **D1** FISHING ANGLER
- **D2** Chơi tiếp
- **D3** Sổ tay
- **D4** Túi đồ
- **D5** Hướng dẫn
- **D6** Về xuất phát
- **D7** Cài đặt
- **D8** Chế độ chơi
- **D9** Gục vẫn giữ đồ
- **D10** Màn hình chính
- **D11** Thoát game

**UI/PauseMenu.gd**

- **D12** Bản đồ
- **D13** Title
- **D14** Đeo găng bảy huy hiệu
- **D15** B là bảng admin của thế giới Cheat. Túi đồ mở bằng Tab
- **D16** %d / %d huy hiệu
- **D17** %d / %d bí mật


## E. Phim và lời dẫn truyện

**Films/Intro.gd**

- **E1** Rất xa nơi này có hành tinh Mèo, nơi ai cũng mê câu cá.
- **E2** Ở đó có một tay câu lừng danh.
- **E3** Chưa con cá nào chú không câu được.
- **E4** Vậy mà trên tường vẫn còn một khung ảnh trống bà để lại.
- **E5** Thế là chú lái tàu lên đường, tìm con cá cho khung ảnh ấy.
- **E6** Giữa đường, vũ trụ bỗng há miệng.

**Films/Clips.gd**

- **E7** Space: bỏ qua
- **E8** Mặt nước rung lên…
- **E9** Có gì đó rất lớn đang trồi lên…
- **E10** Loài mới cho sổ tay

**Films/Snap.gd**

- **E11** Bảy huy hiệu, từ bảy thế giới.
- **E12** Mỗi huy hiệu có một chỗ trên chiếc găng sờn của bà.
- **E13** Chú mèo đeo găng vào, và đưa tay lên.
- **E14** Cảm ơn bạn đã chơi
- **E15** Space: bỏ qua
- **E16** F: búng tay   ·   Esc: để dành

**Films/Homecoming.gd**

- **E17** Đêm đó, chú mèo mơ thấy căn phòng cũ.
- **E18** Khung ảnh cuối cùng không còn trống nữa.
- **E19** Ngoài cửa sổ, hố đen vẫn mở. Bà để đèn, chú về lúc nào cũng được.

**Films/Film.gd**

- **E20** Space: bỏ qua

**UI/Finale.gd**

- **E21** Ngày xưa hệ sao này chỉ là một vốc bụi, và một con cá.
- **E22** Nó bơi vòng quanh, mỗi vòng rơi lại một hạt sáng. Bảy hạt lớn lên thành bảy thế giới.
- **E23** Rồi nó mệt, và đi tìm một cái hồ đủ yên để ngủ.
- **E24** Bạn đã đi hết những nơi nó từng bơi qua. Nó thức dậy chỉ để chào bạn một lần.
- **E25** MỘT ĐỐM SÁNG Ở RÌA HỆ SAO
- **E26** Hành tinh thứ Tám, Hush, vừa hiện ra. Lên tàu và chọn số 8
- **E27** Găng bảy huy hiệu nằm trong menu tạm dừng, muốn búng lúc nào cũng được
- **E28** Hố đen nhả bạn về đúng chỗ cũ. Hệ sao vẫn còn chuyện chưa kể
- **E29** BẢY HUY HIỆU ĐÃ VỀ TAY
- **E30** Bạn đã câu đủ mọi loài cá của cả bảy hành tinh.
- **E31** Ở rìa hệ sao vừa hiện ra Hush, hành tinh thứ Tám. Lastlight đang ngủ ở đó.
- **E32** Thích khám phá thêm thì vẫn còn %d bí mật trên những tấm bia đá cổ.
- **E33** Bạn thả nó về hồ và giữ lại Ngọc Thế Giới cùng Vương miện Biển Sao.
- **E34** cá đã câu
- **E35** loài
- **E36** khu khó
- **E37** bí mật
- **E38** chế độ
- **E39** Chơi tiếp
- **E40** Màn hình chính


## F. Hướng dẫn từng bước cho người mới

**UI/Lesson.gd**

- **F1** Nhìn quanh và đi lại
- **F2** WASD để đi   ·   rê chuột để nhìn   ·   Shift để chạy
- **F3** Bay bằng hai tên lửa
- **F4** Space để nhảy   ·   đang trên không thì giữ Space để bay lên
- **F5** Tới chỗ câu
- **F6** Bay theo chữ chỉ đường tới %s   ·   thả Space để đáp nhẹ
- **F7** Quăng câu
- **F8** Giữ F lấy đà   ·   thả F để quăng ra xa
- **F9** Chờ cá cắn
- **F10** Phao chìm hẳn là có thứ gì đó đã cắn câu
- **F11** Giằng co
- **F12** Bấm Q W E R đúng lúc vòng ngoài khép lại, theo nhịp nhạc   ·   cung vàng thì giữ
- **F13** Găng có bảy ổ, còn thiếu bảy huy hiệu
- **F14** Câu đủ các loài của một hành tinh là được huy hiệu   ·   G gọi tàu   ·   Giữ G lấy đồ trong nhẫn   ·   J sổ tay   ·   M bản đồ
- **F15** HƯỚNG DẪN  %d / %d   ·   Enter: bỏ qua
- **F16** chỗ câu


## G. Trang Hướng dẫn trong menu

**UI/Guide.gd**

- **G1** Di chuyển
- **G2** Chạy, hoặc bay nhanh hơn
- **G3** Nhảy. Bấm lần nữa trên không rồi giữ: bay lên
- **G4** Khi bay: rơi nhanh
- **G5** Câu cá, lên xuống tàu, vào cửa hàng, vuốt thú, mở rương
- **G6** Lúc giằng co với cá: bấm khi vòng ngoài khép lại
- **G7** Gọi tàu / cất tàu vào nhẫn
- **G8** Giữ G
- **G9** Vòng chọn: ghế nghỉ, đèn, túi đồ, sổ tay, thuốc
- **G10** 1 đến 8
- **G11** Trong tàu: chọn hành tinh
- **G12** Đổi góc nhìn: sau lưng, qua mắt mèo, trước mặt
- **G13** Giữ R
- **G14** Ống nhòm, ở góc nhìn qua mắt mèo
- **G15** Chụp ảnh, lưu vào thư mục Ảnh của máy
- **G16** Bản đồ lớn, đánh dấu và theo dõi một chỗ
- **G17** Giữ T
- **G18** Thời gian trôi nhanh
- **G19** Ẩn hiện bảng phím
- **G20** Toàn màn hình / cửa sổ
- **G21** Phím tắt: ghế nghỉ, ngồi rồi thì F để ăn vặt
- **G22** Phím tắt: đèn pin / đèn pha tàu
- **G23** Phím tắt: túi đồ, sổ tay
- **G24** Phím tắt: bình máu, thuốc điều nhiệt, thuốc che giấu
- **G25** Bảng admin (thế giới Cheat)
- **G26** Câu cá
- **G27** Tới chỗ câu theo chữ chỉ đường trên màn hình. Giữ F lấy đà, thả để quăng, chờ phao chìm hẳn. Vòng ngoài khép lại chạm vòng trong thì bấm phím ghi ở giữa. Có cung vàng thì giữ phím tới khi cung đầy. Vòng răng cưa thì bấm liên tục cho hết số. Đúng nhịp thì kéo cá về phía mình, trượt thì cá kéo lại. Lúc giằng co chân đứng yên. Đủ mọi loài của một hành tinh thì được huy hiệu, đủ bảy huy hiệu thì Hush hiện ra.
- **G28** Đi hành tinh khác
- **G29** G gọi tàu, F để lên. Chỗ bằng phẳng thì tàu đậu trên đất, chỗ khác thì lơ lửng trên đầu. Bay ra không gian, ngắm vào một hành tinh rồi bấm F. Tới nơi giữ Ctrl hạ xuống, F để xuống tàu.
- **G30** Bản đồ
- **G31** M mở bản đồ lớn. Kéo chuột để xoay, lăn chuột để phóng to. Bấm chỗ trống để đánh dấu, tối đa mười dấu ở mỗi hành tinh. Bấm một biểu tượng thì có mũi chỉ xanh dẫn tới đó. Hàng nút bên phải để hiện hoặc ẩn từng loại.
- **G32** Sổ tay
- **G33** J mở sổ tay. Trong đó có mọi loài cá, độ khó của từng hành tinh, cách giữ thân nhiệt, thú nào hiền thú nào dữ, mười thành tựu và những trang nhật ký giấu trong găng.
- **G34** Khu khó
- **G35** Mỗi hành tinh có một khu, là chấm đỏ trên bản đồ. Trong khu, đai tên lửa bị khoá. Thắp ba cột đèn theo thứ tự rồi bấm F mở rương ở giữa. Đèn xanh là đã thắp, đèn đỏ là chưa. Rơi thì mất máu và quay lại đèn vừa thắp. Rương đầy lại sau ba phút.
- **G36** Cưỡi thú lớn
- **G37** Ở Dunara và Frostholm có cây cọc gọi. Bấm F để gọi, thắng được thì nó kéo bạn đi một vòng. A D để lạng, Space để nhảy qua đá, phím nào hiện lên thì bấm để ghì dây. Hụt ba lần là ngã.
- **G38** Ổ của Granny Silk
- **G39** Trong rừng ở Mudgrave có ba cái kén. Bấm F nhiều lần để gỡ, bà ấy lắng tai thì dừng tay và đứng im. Bị dính tơ thì bấm Space thật nhanh. Gỡ xong cả ba thì thử lại gần chân bà ấy xem.
- **G40** Trang phục
- **G41** Tủ đồ có mái sọc tím trên các đảo mây ở Verdant. Bấm F để thử và thay áo, mũ, đèn, cần câu, sơn tàu. Mỗi bí mật tìm được mở thêm một món.
- **G42** Cửa hàng
- **G43** Ngôi nhà mái đỏ gần chỗ xuất phát ở Verdant. Bán ngọc lấy gemi, mua thuốc và nâng vòng điều nhiệt. Nhớ chừa lại vài viên ngọc để khảm.
- **G44** Bia đá cổ
- **G45** Gần chỗ xuất phát của mỗi hành tinh có một tấm bia khắc câu đố. Giải được thì có gemi và trang phục. Đây là phần thêm, không cần để đi tới cuối game.
- **G46** Thang trọng lực
- **G47** Cạnh nhiệt kế, kim chỉ sức hút ngay chỗ bạn, số 1 đến 7 là các hành tinh. Bên cạnh là độ cao, độ xa của một cú nhảy ở đây và kỷ lục của bạn. Hành tinh nhẹ thì nhảy xa, đai cũng đỡ tốn năng lượng.
- **G48** Sự kiện
- **G49** Ở một hành tinh quá ba phút sẽ có bão, lốc, tuyết lở và những thứ khác. Nấp sau đá cho đỡ gió, bay lên để tránh tuyết lở, đừng đứng trong vòng đỏ.
- **G50** HƯỚNG DẪN
- **G51** Phím bấm
- **G52** Làm lại hướng dẫn từng bước


## H. Màn hình lúc chơi: phím, vòng chọn, thanh máu, bản đồ, trọng lực

**UI/HUD.gd**

- **H1** Mặt đất
- **H2** Đảo mây
- **H3** Không gian
- **H4** Ranh giới hệ sao
- **H5** Trên tầng mây
- **H6** Trong tầng mây
- **H7** Đang bị kéo đi
- **H8** Trong luồng sáng
- **H9** Đang lái tàu
- **H10** Đang bay
- **H11** Đang rơi chậm
- **H12** Đang rơi
- **H13** Đang bơi

**UI/RingWheel.gd**

- **H14** Tàu
- **H15** Ghế nghỉ
- **H16** Đèn pin
- **H17** Túi đồ
- **H18** Chụp ảnh
- **H19** Sổ tay
- **H20** Thuốc che giấu
- **H21** Thuốc điều nhiệt
- **H22** Bình máu
- **H23** Cất tàu vào nhẫn
- **H24** Gọi tàu ra khỏi nhẫn
- **H25** Đứng dậy, cất ghế
- **H26** Ngồi nghỉ, đeo kính râm
- **H27** Phím tắt: P
- **H28** Tắt
- **H29** Bật
- **H30** Ngọc, vật phẩm, trang phục
- **H31** Cá, hành tinh, thành tựu, nhật ký
- **H32** Còn %d  ·  %s
- **H33** Rê chuột để chọn
- **H34** thả G để lấy ra

**UI/VitalsBar.gd**

- **H35** máu
- **H36** nhiệt
- **H37** ẩn
- **H38** TÀNG HÌNH  %d giây
- **H39** GIỮ THÂN NHIỆT  %d giây
- **H40** %.1f°C  ·  vòng %d

**UI/MiniMap.gd**

- **H41** Hệ sao  ·  M: bản đồ lớn
- **H42** %s  ·  %d m  ·  M: mở to

**UI/GravityBar.gd**

- **H43** 0 g · trôi
- **H44** Nhảy xa %.1f m, qua mốc của %s: +%d gemi
- **H45** Nơi tới

**UI/PhotoCam.gd**

- **H46** Đã lưu vào thư mục Ảnh / 
- **H47** Không lưu được ảnh, xem lại ổ đĩa còn chỗ không

**UI/BigMap.gd**

- **H48** Chỗ câu
- **H49** Khu khó
- **H50** Cưỡi thú, ổ nhện
- **H51** Bia đá và bí mật
- **H52** Cửa hàng, tàu, đồ rơi
- **H53** Dấu của bạn
- **H54** Bản đồ lớn
- **H55** BẢN ĐỒ  ·  %s
- **H56** Hệ sao
- **H57** Kéo chuột để xoay, lăn chuột để phóng to. Bấm vào chỗ trống để đánh dấu, bấm vào biểu tượng để theo dõi, chuột phải để xoá dấu
- **H58** Số là thứ tự các hành tinh. Vào tàu bấm số đó để chọn điểm đến
- **H59** Hành tinh
- **H60** Bấm để hiện hoặc ẩn
- **H61** Đang theo dõi: %s
- **H62** Thôi
- **H63** Dấu của bạn: %d / %d
- **H64** Dấu %d  ·  %d m
- **H65** Dấu %d
- **H66** Xoá dấu này
- **H67**   ·  bạn ở đây
- **H68**   ·  %d/%d loài
- **H69** %s gần nhất
- **H70** Đảo mây
- **H71** Khu khó: %s%s
- **H72** , đã vượt
- **H73** , rương đầy lại sau %d giây
- **H74** Cọc gọi %s
- **H75** Ổ của Granny Silk
- **H76** Bí mật
- **H77** Cửa hàng
- **H78** Rùa cổ đại
- **H79** Tàu của bạn
- **H80** Túi đồ bị rơi
- **H81** loài chưa biết
- **H82** Đã đủ %d dấu ở hành tinh này. Xoá bớt một dấu rồi thêm
- **H83** Dấu 

**UI/Chronicle.gd**

- **H84** THÀNH TỰU  ·  +%d gemi
- **H85** MỘT TRANG GIẤY RƠI RA TỪ LỚP LÓT GĂNG
- **H86** Bấm J, mở mục Nhật ký để đọc


## I. Câu cá: thông báo và vòng số

**Fishing/Fishing.gd**

- **I1** Đã thu dây
- **I2** Hãy đáp xuống trước khi câu
- **I3** Quanh đây không có chỗ câu
- **I4** %s chỉ cắn câu khi trời tối. Giữ T cho đêm tới nhanh
- **I5** Trượt rồi. Hãy quăng ra %s
- **I6** biển mây trước mặt
- **I7** giữa vùng nước
- **I8** chỗ sâu của 
- **I9** Ở đây không có cá. Cá của %s sống trên mây!
- **I10** Ở đây không có cá. %s gần nhất cách %d m
- **I11** Lúc này không có con nào cắn câu
- **I12** Cá sổng mất!

**UI/FishingHud.gd**

- **I13** CÁ CẮN CÂU!
- **I14** Nó lặn sâu hơn! Chặng %d / %d
- **I15** Giữ F rồi thả để quăng câu
- **I16** F: vào cửa hàng
- **I17** F: mở tủ đồ
- **I18** F: lên tàu   ·   G: cất tàu vào nhẫn
- **I19** Thả F để quăng
- **I20** Chờ phao chìm…   ·   F: thu dây
- **I21** Giật cần rồi! Đặt tay lên %s
- **I22** Space: giật cần   ·   Đặt tay lên %s
- **I23** F: câu tiếp
- **I24** Khu khó: 
- **I25** THREADBARE GAUNTLET
- **I26** Găng da của một người câu cá nào đó, trên mu có bảy ổ trống.
- **I27** Mỗi huy hiệu bạn nhận được sẽ nằm vào một ổ. Mở sổ tay (J) để ngắm găng.
- **I28**    MỚI!
- **I29**    KỶ LỤC!
- **I30** +1 %s   (đang có %d)
- **I31** %s đã nằm vào găng\nĐã câu đủ cá của %s  ·  %d / %d huy hiệu

**UI/NoteField.gd**

- **I32** Đúng nhịp
- **I33** Đúng nhịp ×%d
- **I34** BẤM LIÊN TỤC  %d
- **I35** GIỮ…
- **I36** GIỮ

**Fishing/CloudIsland.gd**

- **I37** TỦ ĐỒ

**Planets/PlanetBase.gd**

- **I38** Đảo mây
- **I39** The Rumble


## J. Sổ tay, thành tựu, nhật ký

**UI/Journal.gd**

- **J1** Cá
- **J2** Hành tinh
- **J3** Sinh tồn
- **J4** Động vật
- **J5** Thành tựu
- **J6** Nhật ký
- **J7** SỔ TAY
- **J8** %d / %d huy hiệu   ·   %d / %d loài. Đủ bảy huy hiệu thì Hush hiện ra.
- **J9** Câu trên các đảo mây
- **J10** Câu ở: %s   ·   vùng riêng: %s
- **J11** %s, %s   ·   %d / %d loài   ·   %s
- **J12** %s  ·  đã câu: %d\nNặng nhất: %s\n%s

**UI/Handbook.gd**

- **J13** Mưa phùn, mưa giông có sét
- **J14** Cỏ mềm, không có thú dữ. Cửa hàng và tủ đồ đều ở đây. Chỗ câu là các đảo mây.
- **J15** Bão cát, lốc xoáy, sâu cát trồi lên
- **J16** Trưa nóng tới 60 °C. Chạy lâu là gọi sâu cát. Có cọc gọi Old Grumble để cưỡi.
- **J17** Mưa giông, sóng lớn, The Rumble lúc nào cũng có sét
- **J18** Chỉ đứng được trên mai rùa và lá sen. Dưới nước có cá mập. Đi tới mép lá là tự bước sang lá bên cạnh.
- **J19** Mưa axit, sương mù đặc
- **J20** Cá sấu nằm im giữa bùn, nghe tiếng chân là lao tới. Trong rừng có ổ của Granny Silk.
- **J21** Bão tuyết, tuyết rơi, tuyết lở
- **J22** Đêm lạnh dưới -50 °C. Gấu trắng nhìn rất xa. Có cọc gọi Big Shiver để trượt tuyết.
- **J23** Bão điện từ làm đai tên lửa chập chờn
- **J24** Sức hút yếu, nhảy một cái là đi rất xa. Robot gác bắn tia từ xa, nấp sau vách tàu là an toàn.
- **J25** Núi lửa phun, bão lửa
- **J26** Vòng cấp 5 vẫn chưa đủ lúc trưa. Mang thuốc điều nhiệt, khảm thêm ngọc chịu nóng, hoặc đi ban đêm.
- **J27** Máu
- **J28** Tối đa 100, khảm ngọc của Mudgrave thì thêm tới 20. Máu không tự hồi, uống bình máu (Q) được 50. Hết máu thì tỉnh lại ở Verdant, đồ rơi ở chỗ ngã, quay lại nhặt được.
- **J29** Năng lượng đai
- **J30** Bay lên thì tốn, đứng dưới đất thì tự đầy. Sức hút càng yếu càng đỡ tốn. Hết năng lượng vẫn rơi chậm được.
- **J31** Thân nhiệt
- **J32** Bình thường là 38 °C. Trời nóng hoặc lạnh làm nó trôi dần. Trên 40 °C hoặc dưới 35 °C là mất máu, càng lệch càng nhanh. Vào tàu thì hồi lại.
- **J33** Vòng điều nhiệt
- **J34** Chặn một phần nóng và lạnh, hai chiều như nhau: 15, 30, 45, 60, 75% theo cấp. Khảm ngọc cũng không quá 80%, nên chỗ khắc nghiệt nhất vẫn phải cẩn thận.
- **J35** Thuốc điều nhiệt (E)
- **J36** Đưa thân nhiệt về 38 °C ngay và giữ nguyên trong 45 giây. Uống trước khi vào chỗ nóng là hợp nhất.
- **J37** Thuốc che giấu (X)
- **J38** Thú dữ không thấy bạn trong 45 giây. Đang bị đuổi mà uống thì chúng mất dấu ngay.
- **J39** Khảm ngọc
- **J40** Mở túi (Tab), bấm một ô ngọc để khảm vào vòng. Có một ổ, đủ 2 và 5 huy hiệu thì thêm ổ. Ngọc hiếm thì mạnh hơn và tốn ít viên hơn. Tháo ra được trả lại đủ.
- **J41** Con đầu đàn
- **J42** Con cá to gần mức lớn nhất của loài cho hai viên ngọc. Số sao cho biết độ khó: càng nhiều sao thì bấm trượt càng bị giật mạnh. Chỉ Lastlight có năm sao.
- **J43** Cừu mây
- **J44** Đứng cạnh bấm F để vuốt. Đến gần quá nhanh thì chúng chạy.
- **J45** Lạc đà
- **J46** Không sợ ai. Bấm F để vỗ cổ nó.
- **J47** Cánh cụt
- **J48** Đi theo đàn. Bấm F để đập tay.
- **J49** Quạ
- **J50** Nhát lắm. Ngồi ghế nghỉ (Z) một lúc chúng mới lại gần, bấm F cho ăn.
- **J51** Cá voi
- **J52** Bơi quanh ba con rùa. Không câu được đâu.
- **J53** Nhện khổng lồ, tai thính, tính hiền. Gỡ kén lúc bà ấy không nghe.
- **J54** Bọ cạp
- **J55** Chạy nhanh, chích xong còn ngấm độc bốn giây.
- **J56** Thằn lằn magma
- **J57** Khạc lửa từ xa. Nấp sau đá hoặc chạy ngang.
- **J58** Robot gác
- **J59** Bắn tia thẳng. Có vật chắn là nó mất dấu.
- **J60** Cá mập
- **J61** Chỉ ở dưới nước, nhưng nhảy lên đớp được người đứng sát mép.
- **J62** Gấu trắng
- **J63** Đánh đau nhất và nhìn xa. Thấy nó đứng dậy thì bay lên.
- **J64** Cá sấu
- **J65** Mắt kém, tai thính. Đi bộ thì qua được, chạy là nó lao ra.
- **J66** Sâu cát
- **J67** Bò theo tiếng chân chạy. Đứng trên đá thì nó không tới được.
- **J68** Hiền
- **J69** Cẩn thận
- **J70** Dữ
- **J71** Rất dữ
- **J72** Tránh xa
- **J73** %d đến %d °C   ·   %.2f g\n%s
- **J74** Vòng cấp %d là ở lâu được
- **J75** Chưa vòng nào ở lâu được
- **J76** %s\nThời tiết: %s
- **J77** Xong
- **J78** Chưa có trang nào. Câu lần đầu tiên đi đã.
- **J79** Trang %d, chưa tìm thấy

**Survival/Feats.gd**

- **J80** First Nibble
- **J81** Câu được con cá đầu tiên
- **J82** Not a Whisker Wrong
- **J83** Thắng một trận giằng co mà không trượt nốt nào
- **J84** Four-Star Supper
- **J85** Câu được một loài bốn sao
- **J86** Bigger Than the Boat
- **J87** Câu được một con nặng hơn 500 kg
- **J88** The Hundred-Fish Club
- **J89** Câu đủ 100 con cá
- **J90** Smile, Planet!
- **J91** Chụp ảnh ở cả tám hành tinh
- **J92** Mở rương ở cả bảy khu khó
- **J93** Curiosity Fed the Cat
- **J94** Khám phá cả bảy bí mật
- **J95** Seven for the Glove
- **J96** Có đủ bảy huy hiệu
- **J97** One Last Light
- **J98** Gặp Lastlight ở Hush

**Survival/Tales.gd**

- **J99** Viết trên lớp lót
- **J100** Không ghi ngày
- **J101** Ai câu được chiếc găng này thì đừng vứt nhé. Nó sờn vì tôi dùng nhiều, chứ chưa hỏng đâu. Ngón trỏ hơi chật.\n\nTrên mu bàn tay có bảy cái ổ. Để làm gì thì tôi mất nửa đời mới hiểu, nên thôi, cứ để bạn tự tìm cho vui.\n\nTôi có giấu mấy trang nhật ký trong này. Lấp được một ổ thì sẽ có một trang chịu chui ra.\n\nM.
- **J102** Rơi
- **J103** Ngày thứ nhất
- **J104** Tôi rơi xuống đây bằng mông. May mà cỏ mềm. Mây bay thấp tới mức thò tay ra là ướt.\n\nMấy con cừu nhìn tôi một cái rồi nhai tiếp, cứ như ngày nào cũng có người rơi.\n\nTối đến tôi ngồi câu trên mây, được một con Puffling. Chưa kịp cân thì gió thổi nó bay mất. Tôi cười một mình rất lâu, rồi chợt nhớ ở nhà giờ này chắc có đứa đang đòi ăn.
- **J105** Đứng trên lưng sâu
- **J106** Ngày thứ mười chín
- **J107** Nóng tới mức nghĩ cũng thấy mệt. Ở đây phải đi như đi ăn trộm. Cứ chạy một đoạn là có thứ gì dưới đất đi theo.\n\nTrốn mãi cũng chán, tôi móc luôn sợi dây vào nó. Cả buổi chiều hôm ấy tôi đứng trên lưng sâu cát, hai tay ghì dây, vừa phóng vừa la.\n\nBảy mươi tuổi mà la như thế thì hơi kỳ. Nhưng có ai ở đây đâu mà ngại.
- **J108** Khách của rùa
- **J109** Ngày thứ bốn mươi mốt
- **J110** Không có bờ nào cả. Chỉ có lá sen, và ba con rùa già tới mức quên cả tên mình.\n\nCon lớn nhất cho tôi ngủ nhờ trên mai. Nửa đêm nó lặn xuống tắm, quên béng là đang có khách.\n\nTôi phơi quyển nhật ký này mất hai ngày. Chữ nào nhòe là tại nó, không phải tại tôi khóc.
- **J111** Đọc tên
- **J112** Ngày thứ sáu mươi sáu
- **J113** Bia mộ nhiều vô kể mà không tấm nào có tên. Tôi đi dọc hết một dãy, đọc to những cái tên tôi còn nhớ, cho chúng đỡ trống.\n\nTrong rừng có một bà nhện to bằng cái nhà. Bà ấy lắng tai thì tôi đứng im, bà ấy quay đi thì tôi làm tiếp. Y như hồi canh cháu ngủ trưa.\n\nĐến lúc về, bà ấy chìa một cái chân ra. Chúng tôi bắt tay nhau.
- **J114** Ánh sáng có vảy
- **J115** Ngày thứ chín mươi
- **J116** Lạnh quá, tôi phải nhóm lửa bằng mấy trang viết dở. Vì vậy từ hôm bảy mươi tới hôm tám mươi chín, coi như tôi không làm gì cả.\n\nĐêm ở đây có một dải sáng vắt ngang trời. Ai cũng gọi là cực quang. Tôi nằm ngửa nhìn thật kỹ.\n\nNó có vảy. Một con cá rất lớn đã bơi qua chỗ này, lâu lắm rồi, mà ánh sáng của nó vẫn chưa tan hết.
- **J117** Ghế nóng
- **J118** Ngày thứ một trăm lẻ hai
- **J119** Tôi ngồi xuống một hòn đá nghỉ chân. Hòn đá đứng dậy đi mất. Từ hôm đó tôi mang theo ghế.\n\nDưới chân núi có con rồng ngủ, ngáy đều đều như ông nhà tôi ngày xưa.\n\nTôi định đi ngay, thế mà lại ngồi nghe tới gần sáng. Lâu lắm rồi tôi mới ngủ ngon như vậy.
- **J120** Họ mang theo lưới
- **J121** Ngày thứ một trăm hai mươi
- **J122** Một con tàu to bằng cả hành tinh, và không còn ai. Tôi tìm được bốn đoạn băng.\n\nHọ cũng đi tìm con cá ấy. Họ mang theo lưới, đèn pha, và một nghìn người.\n\nTôi chỉ có cái cần câu, với một lời hứa. Trước khi đi tôi treo lên tường một khung ảnh trống, dặn nó rằng bà đi chụp tấm ảnh này rồi bà về.
- **J123** Bảy hạt sáng
- **J124** Tôi thôi đếm ngày rồi
- **J125** Giờ thì tôi hiểu bảy cái ổ để làm gì. Ngày xưa nó bơi qua đây, đánh rơi bảy hạt sáng, và mỗi hạt lớn lên thành một thế giới. Ai gom đủ bảy thì nó biết là có người đã đi theo nó tới cùng.\n\nTay tôi run rồi, cầm cần không còn chắc. Tôi thả chiếc găng xuống nước đây. Thế nào cũng có đứa câu được.\n\nMà nếu đứa đó có cái đuôi cứ ngoe nguẩy mỗi khi cá cắn câu, thì này cháu, bà biết thế nào cháu cũng đi tìm mà.
- **J126** Trang cuối
- **J127** Kẹp dưới một chiếc vảy của Lastlight
- **J128** Bà gặp nó rồi. Nó già, nó mệt, và nó mừng lắm khi thấy có người tới.\n\nBà không câu. Bà ngồi với nó tới sáng, rồi nhờ nó một việc: hôm nào có đứa mèo nhà bà tới đây, cứ giả vờ thua nó một trận cho nó vui.\n\nTấm ảnh trong khung là để cháu chụp đấy. Bà về trước, nồi cá kho để trên bếp. Cửa không khóa.
- **J129** Cát ở đây biết nghe. Đi nhẹ thôi.
- **J130** Không có bờ. Chỉ có lá sen, ba con rùa, và rất nhiều trời.
- **J131** Bia mộ không tên. Cỏ rạp thành lối, như thể vừa có ai đi ngang.
- **J132** Rét tê cả ria. Đằng kia có ánh sáng gì, trông như vảy cá.
- **J133** Mặt đất đang thở. Hòn đá nào cũng nên hỏi trước khi ngồi.
- **J134** Từng có một nghìn người ở đây. Giờ chỉ còn mấy ngọn đèn chớp tắt.
- **J135** Yên quá. Dưới hồ có ai đó đang nằm mơ.


## K. Túi đồ, cửa hàng, trang phục

**UI/Bag.gd**

- **K1** TÚI ĐỒ
- **K2** %s  ×%d\n%s (phím %s)
- **K3** Vòng điều nhiệt cấp %d, đang chặn %d%% nóng lạnh
- **K4** Bấm một ô ngọc bên dưới để khảm vào vòng, bấm viên đang khảm để tháo
- **K5** Đã câu %d con cá
- **K6** Khu khó đã vượt: %d / %d
- **K7** Bí mật đã khám phá: %d / %d
- **K8** Ngọc cá: %d viên
- **K9** Trang phục   ·   tủ đồ trên đảo mây Verdant có thêm đồ để thay
- **K10** %s: bấm để mặc hoặc cởi
- **K11** Phần thưởng của một bí mật chưa khám phá
- **K12** Ổ trống
- **K13** Cần %d huy hiệu
- **K14** %s. Bấm để tháo, ngọc về lại túi
- **K15** Đang ở khu khó, ra ngoài rồi hãy đổi ngọc
- **K16** Đã khảm %s: %s
- **K17** Chưa câu được loài này
- **K18** %s, lấy từ %s. Bán được %d gemi\nKhảm %d viên vào vòng: %s

**Survival/Shop.gd**

- **K19** CỬA HÀNG

**UI/ShopPanel.gd**

- **K20** CỬA HÀNG
- **K21** %s  (có %d)
- **K22** %s. Phím %s
- **K23** Vòng điều nhiệt cấp %d
- **K24** %s (nay %s). Ở lâu được tại: %s
- **K25** Vòng điều nhiệt đã đạt cấp cao nhất (%s)
- **K26** BÁN NGỌC
- **K27** Chưa có ngọc để bán. Mỗi con cá câu được cho một viên.
- **K28** Bán tất cả   ·   +%d gemi
- **K29** Rời cửa hàng
- **K30** Thiếu %d
- **K31** %d gemi mỗi viên
- **K32** Bán %d

**UI/WardrobePanel.gd**

- **K33** Áo du hành
- **K34** Mũ lông vũ
- **K35** Không đeo
- **K36** Cần câu gỗ
- **K37** Sơn trắng cam
- **K38** TỦ ĐỒ
- **K39** Kéo chuột để xoay
- **K40** Đóng tủ đồ
- **K41** Câu con cá cuối cùng
- **K42** Bí mật ở %s

**Survival/Looks.gd**

- **K43** Áo
- **K44** Mũ
- **K45** Đèn đeo
- **K46** Cần câu
- **K47** Sơn tàu
- **K48** Áo Ánh Trăng
- **K49** Sơn tàu Hoàng Kim
- **K50** Mũ Noel
- **K51** Cần câu Kraken
- **K52** Đèn bí ngô
- **K53** Áo Vảy Rồng
- **K54** Sơn tàu Tín Hiệu
- **K55** Vương miện Biển Sao
- **K56** Áo Thuỷ Thủ
- **K57** Áo Kẹo Hồng
- **K58** Áo Kiểm Lâm
- **K59** Áo Bóng Đêm
- **K60** Mũ Rơm
- **K61** Mũ Len
- **K62** Không đội mũ

**Survival/Perks.gd**

- **K63** Năng lượng đai
- **K64** Đai tên lửa đỡ tốn %d%% năng lượng
- **K65** Tốc độ chạy
- **K66** Chạy bộ nhanh hơn %d%%
- **K67** Cá cắn nhanh
- **K68** Chờ cá cắn câu ít hơn %d%%
- **K69** Máu tối đa
- **K70** Máu tối đa thêm %d
- **K71** Cá nhiều sao
- **K72** Gặp cá nhiều sao thường hơn %d%%
- **K73** Chịu nóng lạnh
- **K74** Vòng chặn thêm %d%% nóng lạnh
- **K75** Kháng hiệu ứng
- **K76** Choáng, gió, độc nhẹ bớt %d%%
- **K77** Sức kéo
- **K78** Mỗi nốt đúng kéo mạnh hơn %d%%
- **K79** Viên này đang khảm rồi
- **K80** Cần %d viên %s, mới có %d
- **K81** Hết ổ trống. Bấm một viên đang khảm để tháo ra


## L. Chế độ chơi, vật phẩm

**Survival/Rules.gd**

- **L1** Dễ
- **L2** Sát thương nhẹ, nốt nhạc chậm, chết vẫn giữ đồ.
- **L3** Trung bình
- **L4** Cân bằng. Tự chọn chết có giữ đồ hay không.
- **L5** Khó
- **L6** Đau hơn, nốt nhạc nhanh hơn, chết thì rơi đồ. Bán ngọc được giá hơn.
- **L7** Cheat
- **L8** Bấm B mở bảng admin. Không đổi về chế độ thường được.
- **L9** Bình máu
- **L10** Hồi 50 máu
- **L11** Thuốc điều nhiệt
- **L12** Đưa thân nhiệt về 38 °C và giữ trong 45 giây
- **L13** Thuốc che giấu
- **L14** Thú dữ không thấy bạn trong 45 giây
- **L15** chặn %d%% nóng lạnh


## M. Máu, nhiệt độ, gục và hồi sinh, ghế, nhân vật

**Survival/Vitals.gd**

- **M1** Hết tàng hình, thú dữ lại thấy bạn
- **M2** Hết năng lượng. Thả Space, đai sẽ tự hồi
- **M3** %s! Thân nhiệt đang %s dần
- **M4** Nóng quá
- **M5** tăng
- **M6** Lạnh quá
- **M7** giảm
- **M8** QUÁ NÓNG
- **M9** QUÁ LẠNH
- **M10** Đang mất máu. Bấm E dùng thuốc điều nhiệt, hoặc lên tàu tránh
- **M11** quá nóng
- **M12** quá lạnh
- **M13** Hết %s. Mua ở cửa hàng trên Verdant
- **M14** Máu đang đầy
- **M15** Thuốc vẫn còn tác dụng
- **M16** Bạn đang tàng hình
- **M17** Đã dùng %s
- **M18** BẠN ĐÃ GỤC
- **M19** Vì %s. Đang đưa về Verdant…
- **M20** BẠN TỈNH LẠI Ở VERDANT
- **M21** Đồ rơi ở %s, đánh dấu trên bản đồ nhỏ khi tới đó
- **M22** Đồ đạc vẫn còn đủ
- **M23** Nhặt lại được %d viên ngọc và %d gemi

**Player/Player.gd**

- **M24** Đi bộ
- **M25** Đai tên lửa không bật được ở đây, chỉ nhảy thôi
- **M26** Tạm thời chưa xuống %s được. Bay qua nhé (giữ Space)
- **M27** lỗ băng
- **M28** Trời tối rồi. Bấm V, hoặc giữ G, để bật đèn pin

**Player/Chair.gd**

- **M29** Đang trong thử thách, chưa ngồi nghỉ được
- **M30** Hãy đáp xuống đất rồi mới lấy ghế ra
- **M31** Chỗ này dốc quá, ghế đứng không vững


## N. Tàu và hệ sao

**UI/ShipHud.gd**

- **N1** Tốc độ  %d m/s
- **N2** đang ở đây
- **N3** F: lên tàu   ·   G: cất tàu
- **N4** W: bay tới   ·   Giữ Shift: nhanh hơn   ·   G: gọi tàu
- **N5** F: xuống tàu   ·   W: bay tới   ·   Space / Ctrl: lên / xuống
- **N6** Ngắm vào một hành tinh hoặc bấm 1-%d để chọn   ·   G: ra khỏi tàu
- **N7** F: bay tới %s, %d giây
- **N8** Đang bay tới %s   ·   còn %d giây   ·   S: dừng lại
- **N9** Đang tới chỗ xuống…

**Ship/Ship.gd**

- **N10** Chỗ này chật quá, tàu không ra được. Thử tìm nơi thoáng hơn
- **N11** Ngắm vào một hành tinh, hoặc bấm phím số để chọn
- **N12** Dưới này không có chỗ đứng, thử bay qua chỗ khác
- **N13** Đã dừng chuyến bay
- **N14** Đã tới %s. Giữ Ctrl để hạ xuống, bấm F để xuống tàu

**SolarSystem/SolarSystem.gd**

- **N15** Nóng quá, không lại gần mặt trời thêm được

**Planets/PlanetData.gd**

- **N16** Emberfall
- **N17** Dunara
- **N18** hố cát lún
- **N19** Mudgrave
- **N20** bùn lầy
- **N21** Verdant
- **N22** nước
- **N23** The Driftwreck
- **N24** nước đen
- **N25** Lilymere
- **N26** nước sâu
- **N27** Frostholm
- **N28** băng
- **N29** Hush
- **N30** hồ sao


## O. Động vật, cưỡi thú, ổ nhện

**Animals/Fauna.gd**

- **O1** Cừu mây
- **O2** Bướm
- **O3** Lạc đà
- **O4** Cánh cụt
- **O5** Quạ
- **O6** Bọ cạp
- **O7** bị bọ cạp chích
- **O8** Gấu trắng
- **O9** bị gấu trắng vồ
- **O10** Cá mập
- **O11** bị cá mập đớp
- **O12** Cá sấu
- **O13** bị cá sấu đớp
- **O14** Thằn lằn magma
- **O15** bị thằn lằn magma khạc lửa
- **O16** Robot gác
- **O17** bị robot gác bắn
- **O18** Trúng nọc, chân bạn nặng trĩu
- **O19** Đai tên lửa bị nhiễu điện
- **O20** Không đánh lại được. Chạy khỏi vòng đỏ, bay lên hoặc bấm X để tàng hình
- **O21** Nó nhảy lên từ dưới nước. Rời khỏi vòng đỏ, đứng xa mép nước
- **O22** Nó khạc lửa vào vòng đỏ. Chạy ngang để né, hoặc bấm X để tàng hình
- **O23** Nó ngắm rồi mới bắn. Nấp sau tấm vỏ tàu, hoặc bấm X để tàng hình

**Player/Touch.gd**

- **O24** cừu mây
- **O25** lạc đà
- **O26** cánh cụt
- **O27** ăn bánh mì kẹp cá
- **O28** Vỏ bánh giòn rụm. Vụn rơi đầy ria
- **O29** uống nước chanh đá
- **O30** Mát tới tận chóp đuôi
- **O31** ăn cơm nắm rong biển
- **O32** Mặn vừa đủ. Chắc do gió biển
- **O33** húp súp bí đỏ
- **O34** Ngọt và ấm. Ngồi giữa nghĩa địa mà thấy như ở nhà
- **O35** uống sô cô la nóng
- **O36** Khói bay lên mờ cả kính râm
- **O37** nướng kẹo dẻo
- **O38** Giơ ra một giây là chín. Hơi cháy, nhưng ngon
- **O39** ăn đồ hộp phi hành đoàn
- **O40** Hạn dùng in trên nắp đã mờ. Thôi, kệ
- **O41** pha ấm trà cuối cùng
- **O42** Rót hai chén. Một chén để bên cạnh
- **O43** Con rùa già thở dài một cái, cả mặt đất nhấp nhô theo
- **O44** Hình như bà rùa đang cười. Lá trên mai rung hết cả lên
- **O45** Rùa già ngủ gật mất rồi. Gãi khẽ thôi
- **O46** Từ dưới sâu vọng lên một tiếng ừm rất dài
- **O47** F: mở rương
- **O48** Rương đầy lại sau %d:%02d
- **O49** Rương đã đầy lại, ra khỏi khu rồi quay vào để thử thách lần nữa
- **O50** F: vuốt ve %s
- **O51** F: rải vụn bánh cho quạ
- **O52** F: gãi mai cho rùa già
- **O53** %s   ·   +%d máu
- **O54** %s quý bạn rồi, nó sẽ đi theo một lúc
- **O55** Đàn quạ sà xuống. Một con nhả ra viên gemi sáng bóng: +%d
- **O56** Đàn quạ sà xuống quanh chân bạn

**Fishing/Ride.gd**

- **O57** F: đóng chày xuống cát, gọi Old Grumble
- **O58** Old Grumble còn mệt, quay lại sau %d:%02d
- **O59** GIỮ CHẶT!
- **O60** Old Grumble giật đứt dây rồi lặn mất
- **O61** Old Grumble chịu thua, thả bạn xuống rồi lặn êm
- **O62** F: thả mồi lớn, gọi Big Shiver
- **O63** Big Shiver đang ngủ lại, quay lại sau %d:%02d
- **O64** BÁM VÀO DÂY!
- **O65** Big Shiver giật đứt dây rồi lặn mất
- **O66** Big Shiver buông dây, vẫy đuôi chào bạn
- **O67** Nó cắn câu rồi! Thắng kéo co để không bị giật đứt dây
- **O68** A D: né đá, nhặt gemi   ·   Space: nhảy   ·   Hiện phím nào bấm phím đó để ghì
- **O69** Va đá rồi!
- **O70** %s Còn chịu được %d lần nữa
- **O71** %s Lần nữa là ngã đấy
- **O72** Tuột tay!
- **O73** Nhầm phím!
- **O74** CƯỠI TRỌN QUÃNG ĐƯỜNG!
- **O75** NGÃ RỒI!
- **O76** Phủi bụi đứng dậy thôi

**UI/RideHud.gd**

- **O77** GHÌ LẠI

**Animals/SpiderNest.gd**

- **O78** Granny Silk sắp nghe đấy, đứng im!
- **O79** bị Granny Silk trói
- **O80** DÍNH TƠ RỒI!
- **O81** Bấm Space liên tục để giãy ra
- **O82** Thoát rồi! Nhớ đứng im lúc mắt bà ấy đỏ
- **O83** F: chạm chân Granny Silk
- **O84** F: gỡ kén tơ, còn %d lần
- **O85** Granny Silk tặng bạn 1 thuốc che giấu, bà bảo để dành mà trốn cá sấu
- **O86** Granny Silk khẽ gõ chân vào tay bạn. Tay bà lông lá mà ấm
- **O87** GỠ XONG BA KÉN!
- **O88** +%d gemi   ·   Granny Silk thả mình xuống, có vẻ bà ấy thích bạn


## P. Sự kiện thời tiết

**Events/EventDirector.gd**

- **P1** BÃO CÁT
- **P2** Gió cản bước và đẩy bạn đi. Nấp sau tảng đá cho đỡ gió
- **P3** LỐC XOÁY KHẮP NƠI
- **P4** Tránh xa chân lốc, nó hút người lên trời
- **P5** CÁT ĐANG LÚN…
- **P6** Có gì đó dưới chân bạn
- **P7** BÃO TUYẾT
- **P8** Rất khó đi. Nấp sau đá hoặc cây cho đỡ gió
- **P9** TUYẾT RƠI
- **P10** Tuyết dày làm bước chân chậm lại
- **P11** TUYẾT LỞ!
- **P12** Giữ Space bay lên cao để tránh. Có thể còn đợt nữa
- **P13** LỐC LỬA KHẮP NƠI
- **P14** Tránh xa các cột lửa đang di chuyển
- **P15** NÚI LỬA PHUN TRÀO
- **P16** Mặt đất rung chuyển. Tránh các vòng đỏ dưới đất
- **P17** BÃO SƯƠNG MÙ
- **P18** Mắt mờ đi, bản đồ nhỏ mất tín hiệu
- **P19** BÃO ĐIỆN TỪ
- **P20** Đai tên lửa chập chờn, màn hình bị nhiễu
- **P21** MƯA GIÔNG
- **P22** Nước bắn đầy mặt kính, bước chân trơn trượt
- **P23** MƯA NHẸ
- **P24** Mưa tạnh là có cầu vồng

**Events/Antlion.gd**

- **P25** KIẾN SƯ TỬ!
- **P26** Bấm Space liên tục để thoát ra
- **P27** Nó vồ hụt. May là bạn đang ở trên không
- **P28** CÒN CON NỮA!
- **P29** Cát lại rung. Bay lên thì nó vồ hụt
- **P30** kiến sư tử kẹp
- **P31** Thoát rồi!

**Events/Avalanche.gd**

- **P32** ĐỢT THỨ %s!
- **P33** HAI
- **P34** Tuyết đổ xuống từ phía khác
- **P35** tuyết lở vùi lấp
- **P36** Bị tuyết vùi!
- **P37** Chờ một chút để rũ tuyết ra
- **P38** Tránh được rồi!

**Events/Eruption.gd**

- **P39** đá núi lửa rơi trúng

**Events/Magnetic.gd**

- **P40** sét đánh
- **P41** Tê liệt!
- **P42** Sét đánh sát bên

**Events/Twister.gd**

- **P43** lốc lửa
- **P44** lốc xoáy
- **P45** Thoát ra rồi!
- **P46** Chạy xa cột lốc trước khi nó quay lại

**Events/WeatherEvent.gd**

- **P47** bão cát
- **P48** bão tuyết
- **P49** CẦU VỒNG
- **P50** Nhìn về phía đối diện mặt trời


## Q. Khu thử thách

**Zones/HardZone.gd**

- **Q1** Stormcloud Isle
- **Q2** Mây tan dưới chân, sét đánh vào vòng đỏ, gió đẩy khi đang nhảy
- **Q3** Worm Gulch
- **Q4** Chạy nhảy trên cát là gọi sâu cát. Đi bộ thôi, đứng trên đá thì an toàn
- **Q5** Snoozing Croc Marsh
- **Q6** Tai chúng rất thính. Đi thật khẽ, đừng chạy nhảy hay giẫm cành khô
- **Q7** Engine Heart
- **Q8** Nhảy qua tia đỏ dưới chân, đừng để tia tím trên cao quét trúng
- **Q9** Eye of the Storm
- **Q10** Lá sen chìm khi đứng lâu, lá vàng chìm nhanh hơn. Dưới nước có đàn cá mập
- **Q11** Crackle Lake
- **Q12** Tảng băng nào giẫm lên cũng vỡ, tảng sẫm màu vỡ ngay
- **Q13** Dung nham dâng lên từng đợt. Chỉ các trụ có đèn là đủ cao
- **Q14** . Thắp đủ ba cột đèn thì rương ở giữa mở khoá
- **Q15** Đèn %d / %d
- **Q16** Rương đã mở khoá, tới giữa khu rồi bấm F
- **Q17** Rơi thì quay lại cột đèn này
- **Q18** ĐÃ VƯỢT QUA %s!
- **Q19** +%d gemi%s   ·   %d / %d khu khó
- **Q20** , 1 bình máu, 1 thuốc che giấu

**Zones/Site.gd**

- **Q21** Tiếng động

**Zones/StormIsle.gd**

- **Q22** rơi khỏi đảo mây bão
- **Q23** Rơi xuyên mây rồi! Quay lại chỗ an toàn
- **Q24** Gió đang nổi lên
- **Q25** trúng sét

**Zones/AntlionValley.gd**

- **Q26** kiến sư tử kẹp
- **Q27** Cát bắt đầu rung… leo lên đá hoặc đứng yên
- **Q28** Sâu cát đang nghe! Đứng yên
- **Q29** SÂU CÁT!
- **Q30** Chạy khỏi vòng đỏ ngay
- **Q31** Tiếng chạy trên cát đã gọi nó tới. Ra khỏi vòng đỏ, rồi đi bộ thôi
- **Q32** bị sâu cát nuốt hụt

**Zones/CrocMarsh.gd**

- **Q33** Rắc! Bạn giẫm gãy cành khô
- **Q34** Cá sấu đã thức giấc!

**Zones/EngineCore.gd**

- **Q35** trúng tia lõi động cơ

**Zones/StormEye.gd**

- **Q36** rơi xuống mắt bão
- **Q37** Rơi xuống nước rồi! Quay lại chỗ an toàn

**Zones/CrackedLake.gd**

- **Q38** rơi xuống hồ băng
- **Q39** Nước lạnh buốt! Quay lại chỗ an toàn

**Zones/Crater.gd**

- **Q40** rơi xuống dung nham
- **Q41** Nóng quá! Quay lại chỗ an toàn
- **Q42** Dung nham sắp dâng!
- **Q43** Dung nham đang dâng, đứng yên trên trụ có đèn
- **Q44** trúng bom lửa


## R. Bí mật và bia đá

**Secrets/Secret.gd**

- **R1** The First Tree
- **R2** Nửa đêm, cây già nhất mơ thấy mặt trăng.\nAi mang một viên ngọc trăng tới gốc, nó sẽ kể lại giấc mơ.
- **R3** Mirror Tomb
- **R4** Chỉ bão cát mới cởi được tấm áo của nhà vua.\nBên trong, ba tấm gương chờ nắng.
- **R5** Five-Tree Christmas
- **R6** Đêm dài nhất cần năm ngọn cây cùng sáng.\nGió ghen tị sẽ thổi tắt từng cây một.
- **R7** Hãy câu trên lưng cả ba con rùa già.\nKẻ dưới đáy sẽ lên đòi phần của nó, cùng với giông bão.
- **R8** Pumpkin Maze
- **R9** Bốn khuôn mặt cười chờ được thắp theo đúng thứ tự.\nNgười chết chỉ đứng im khi có ánh đèn chiếu vào.
- **R10** Khi nó ngáy, hãy bước. Khi nó nín thở, hãy đứng im.\nBa chiếc vảy là đủ.
- **R11** Last Signal
- **R12** …bốn đoạn ghi âm… rơi quanh đây… vẫn đang phát…\nai nghe được… hãy ghép lại…
- **R13** BÍ MẬT: 
- **R14** +%d gemi   ·   nhận %s, mặc trong túi đồ (Tab)   ·   %d / %d bí mật
- **R15** Bạn lại làm được lần nữa
- **R16** BIA ĐÁ CỔ

**Secrets/FirstTree.gd**

- **R17** Bát đá trống
- **R18** Lòng bát khắc hình mặt trăng khuyết. Hình như thiếu một viên ngọc
- **R19** Viên ngọc trăng sáng lên yếu ớt
- **R20** Chưa phải lúc. Trở lại khi mặt trăng lên cao nhất (giữ T cho nhanh tới nửa đêm)
- **R21** F: đặt Ngọc Trăng vào bát đá
- **R22** CÂY ĐANG MƠ
- **R23** Chạy theo và chạm vào bảy hạt ánh trăng trước khi chúng tan
- **R24** Còn %d giây
- **R25** Giấc mơ tan mất rồi
- **R26** Viên ngọc vẫn còn trong túi. Thử lại nhé

**Secrets/PharaohTomb.gd**

- **R27** Gương xoay một nấc
- **R28** LĂNG PHARAOH
- **R29** Đứng cạnh gương bấm F để xoay, dẫn tia nắng tới viên ngọc trên quan tài
- **R30** F: xoay gương
- **R31** LĂNG ĐANG SẬP!
- **R32** Chạy ra ngoài ngay, tránh các vòng đỏ
- **R33** Gió cuốn cát đi
- **R34** Đâu đó, một cánh cửa đá vừa lộ ra
- **R35** Lăng sập sau %d giây
- **R36**  sập
- **R37** bị lăng mộ vùi
- **R38** Bạn được cát đẩy ra ngoài
- **R39** Tấm gương đầu tiên đã lệch đi. Thử lại nhé
- **R40** bị đá rơi trúng

**Secrets/Christmas.gd**

- **R41** Sáu cây thông tắt đèn
- **R42** Chúng chờ đêm xuống (giữ T cho đêm tới nhanh)
- **R43** ĐÊM GIÁNG SINH
- **R44** Đứng cạnh từng cây thông nhỏ để thắp đèn. Cả năm cây phải cùng sáng, mà gió thì cứ thổi tắt
- **R45** Hộp quà nằm cạnh cây thông lớn
- **R46** Trời sáng mất rồi
- **R47** Các cây thông lại tối đi
- **R48** Quay lại vào ban đêm nhé
- **R49** HÔ HÔ HÔ!
- **R50** Nghe thấy tiếng chuông không? Nhìn lên trời đi
- **R51** Gió đang thổi vào một cây! Chạy tới che
- **R52** Bạn che được gió cho cây này
- **R53** Gió thổi tắt mất một cây rồi

**Secrets/Kraken.gd**

- **R54** Kraken
- **R55** Con rùa già mở một mắt
- **R56** Nó nhìn bạn, rồi nhìn xuống đáy biển thật lâu. Hai con kia cũng đang đợi
- **R57** Nước biển sẫm lại. Còn một con rùa nữa
- **R58** Kẻ dưới đáy đã lên đòi phần của nó. Né những xúc tu quật xuống vòng đỏ
- **R59** Né xúc tu
- **R60** Sức rùa
- **R61** Nó đang siết con rùa!
- **R62** Chạy tới từng xúc tu quấn trên mai và bấm F liên tục để gỡ ra
- **R63** bị Kraken dìm
- **R64** Sóng đánh bạn trở lại lưng rùa
- **R65** Kraken lặn xuống
- **R66** Câu lại trên lưng con rùa này nếu muốn gọi nó lên
- **R67** Gỡ xúc tu khỏi mai rùa
- **R68** F: gỡ xúc tu
- **R69** Kraken ngoạm lấy dây câu!
- **R70** Đứng vững trên mai rùa. Hai mươi lăm giây nữa là nó kiệt sức
- **R71** Giữ chặt cần câu
- **R72** Con rùa thở ra một hơi dài
- **R73** bị Kraken lôi
- **R74** Nó giật tung dây câu!
- **R75** Đứng dậy, nó sắp ngoạm lần nữa
- **R76** bị xúc tu Kraken quật

**Secrets/PumpkinMaze.gd**

- **R77** Lục
- **R78** Tím
- **R79** Đỏ
- **R80** MÊ CUNG HALLOWEEN
- **R81** Thắp bốn đèn bí ngô ở bốn góc theo thứ tự: %s. Bật đèn pin (V) chiếu vào ma thì chúng đứng im
- **R82** Đèn %s sáng lên (%d / 4)
- **R83** Sai thứ tự rồi!
- **R84** Các đèn tắt hết, lũ ma nổi giận. Thứ tự đúng: 
- **R85** Lũ ma đang nổi giận!
- **R86** bị ma bắt

**Secrets/SleepingDragon.gd**

- **R87** Tỉnh giấc
- **R88** RỒNG NGỦ
- **R89** Lấy ba chiếc vảy sáng. Nó ngáy thì đi khẽ, nó nín thở thì đứng im
- **R90** Sắp nín thở…
- **R91** Khò… khò…
- **R92** NÓ NÍN THỞ, ĐỨNG IM!
- **R93** Vảy rồng %d / 3
- **R94** NÓ TỈNH RỒI!
- **R95** Chạy ra khỏi tổ thật xa, tránh những cầu lửa
- **R96** Ồn quá! Bỏ của chạy lấy người, khi nó ngủ lại thì thử tiếp
- **R97** Chạy xa thêm %d m
- **R98** Thoát rồi!
- **R99** Con rồng càu nhàu rồi lại cuộn mình ngủ tiếp
- **R100** bị rồng thiêu

**Secrets/LastSignal.gd**

- **R101** vàng
- **R102** đỏ
- **R103** lục
- **R104** “…rời bến lúc bình minh. Bảy trăm người, và một bể cá nhỏ trong phòng sinh hoạt. Nhìn từ đây, nhà mình xanh quá…”
- **R105** “…năm thứ ba. Bọn trẻ đặt tên cho từng con cá. Đứa nào cũng hỏi bao giờ thì thấy biển thật…”
- **R106** “…động cơ chính vừa hỏng. Xuồng cứu sinh không đủ chỗ cho bể cá. Không ai chịu bỏ chúng lại…”
- **R107** “…đã thả cá xuống bảy hành tinh quanh đây. Nếu có ai nghe được, xin hãy chăm chúng giúp chúng tôi…”
- **R108** LÕI TÀU CHẠY LẠI
- **R109** Một bản đồ sao hiện ra: con tàu đi từ hành tinh xanh thứ ba, quanh một ngôi sao vàng rất xa
- **R110** …còn một điều nữa…
- **R111** “Con cá cuối cùng không chịu rời thuyền trưởng. Chúng tôi để nó ở nơi thứ tám, nơi không ai tìm thấy…”
- **R112** Tín hiệu
- **R113** ĐOẠN GHI ÂM MÀU %s (%d / 4)
- **R114** \nĐã đủ bốn đoạn. Mang về lõi tàu, chỗ chấm tím trên bản đồ
- **R115** Rất gần!
- **R116** Phát các đoạn theo đúng thứ tự câu chuyện
- **R117** F: phát đoạn màu 
- **R118** Đoạn màu 
- **R119** Lõi tàu rung lên (%d / 4)
- **R120** bị lõi tàu phóng điện
- **R121** Tiếng rè chói tai
- **R122** Sai thứ tự rồi. Nghe lại xem chuyện nào xảy ra trước


## S. Bảng admin (thế giới Cheat)

**UI/AdminPanel.gd**

- **S1** BẢNG ADMIN
- **S2** %d gemi   ·   vòng cấp %d   ·   máu %d
- **S3** Sức mạnh
- **S4** Bất tử
- **S5** Năng lượng và thân nhiệt giữ nguyên
- **S6** Miễn mọi hiệu ứng
- **S7** Thú dữ để yên
- **S8** Hồi đầy
- **S9** Thử gục
- **S10** bảng admin
- **S11** Đồ đạc
- **S12** +5 mỗi vật phẩm
- **S13** +5 mỗi loại ngọc
- **S14** Vòng +1 cấp
- **S15** Dịch chuyển tới
- **S16** Đặt lại
- **S17** Người mới khoẻ
- **S18** Đặt lại từ đầu
- **S19** Bấm lần nữa để xoá hết tiến độ
- **S20** Khu khó, bí mật, huy hiệu
- **S21** Khu khó ở đây
- **S22** Cưỡi %s
- **S23** Tới ổ Granny Silk
- **S24** Tới bia đá ở đây
- **S25** %s: chơi lại
- **S26** Xong bảy bí mật
- **S27** Đủ bảy huy hiệu
- **S28** Đã đủ bảy huy hiệu. Hush là hành tinh số 8.
- **S29**  Xuống tàu thì phim búng tay chiếu.
- **S30**  Chơi tiếp thì phim búng tay chiếu.
- **S31** Xem phim
- **S32** Mở đầu
- **S33** Búng tay
- **S34** Treo ảnh cuối
- **S35** Người mới, chưa có găng
- **S36** Giờ tại chỗ đang đứng
- **S37** Sáng
- **S38** Trưa
- **S39** Chiều
- **S40** Đêm
- **S41** Sự kiện
- **S42** Dừng sự kiện
- **S43** Cá cắn câu tiếp theo
- **S44** Câu chắc chắn được
- **S45** Ngẫu nhiên
- **S46** Chơi tiếp
- **S47** Xong: %s


## T. Hành tinh, huy hiệu, chỗ câu

| Mã | Tên | Tên cũ | Huy hiệu | Chỗ câu | Vùng riêng |
|---|---|---|---|---|---|
| T1 | Verdant | Verdant | Huy hiệu Mây | Đảo mây | không có |
| T2 | Dunara | Hành tinh Cát | Huy hiệu Cát | Hố cát lún đỏ | Starwell Oasis |
| T3 | Frostholm | Hành tinh Băng | Huy hiệu Băng | Lỗ băng | Aurora Mere |
| T4 | Lilymere | Hành tinh Nước | Huy hiệu Nước | Biển sen | Parasol Deep |
| T5 | Mudgrave | Nghĩa địa Bùn | Huy hiệu Bùn | Kênh bùn | Snaggletooth Bog |
| T6 | Emberfall | Hành tinh Lửa | Huy hiệu Lửa | Hồ dung nham | Wyrm Cauldron |
| T7 | The Driftwreck | Xác Tàu Trôi | Huy hiệu Hư Không | Hồ nước đen | Cradle Tank |
| T8 | Hush | Hành tinh thứ Tám | không có | Hushwater | Hushwater |

## U. Cá và ngọc

### Verdant

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U1 | Puffling | Cá Bông | ★ | 0,06 kg đến 0,39 kg | Ngọc Bông | Có mặt ở khắp các đảo mây. | Nhẹ như cục bông, gió to là bay mất. |
| U2 | Kitefin | Cá Diều | ★ | 0,64 kg đến 6,1 kg | Ngọc Diều | Hay lượn trên mặt mây. | Dang vây ra là lượn được cả ngày. |
| U3 | Drizzler | Cá Mưa | ★★ | 0,27 kg đến 2,4 kg | Ngọc Mưa | Bơi rất nhanh, quẫy cũng khoẻ. | Cả đàn quẫy đuôi thì bên dưới có mưa. |
| U4 | Moonmellow | Cá Trăng | ★★★ | 1,7 kg đến 17 kg | Ngọc Trăng | Chỉ cắn câu khi trời tối. Giữ T để đêm tới nhanh. | Ban ngày nó ngủ sâu trong mây. |

### Dunara

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U5 | Dunefin | Cá Cồn | ★ | 0,08 kg đến 0,74 kg | Ngọc Cồn | Bơi dưới mọi hố cát lún. | Lưng nó gợn sóng y như cồn cát. |
| U6 | Sinkwinder | Lươn Lún | ★★ | 2,2 kg đến 22 kg | Ngọc Xoáy | Chui lên từ đáy hố lún. | Cát lún là do cả nhà nó cùng ngọ nguậy. |
| U7 | Grit Shrimp | Tôm Sa Thạch | ★★ | 0,02 kg đến 0,22 kg | Ngọc Đồng Hồ | Hay bám vào vách đá ven hố. | Vỏ cứng như đá, luộc cả ngày chưa chín. |
| U8 | Starsnooze | Cá Sao Sa Mạc | ★★★ | 0,16 kg đến 1,7 kg | Ngọc Sao | Một mình ở Starwell Oasis, chỉ ra khi trời tối. | Ban ngày vùi mình trong cát, đêm ra ngắm họ hàng trên trời. |

### Frostholm

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U9 | Frostbeard | Cá Tuyết | ★ | 0,27 kg đến 4,2 kg | Ngọc Tuyết | Có ở mọi lỗ băng cắm cờ cam. | Râu cằm của nó đóng băng quanh năm. |
| U10 | Snowcap Crab | Cua Tuyết | ★★ | 0,03 kg đến 0,64 kg | Ngọc Khối Băng | Bò dưới mép lỗ băng. | Đội cả đống tuyết trên lưng để trốn gấu. |
| U11 | Icepick | Cá Kim Băng | ★★★ | 0,64 kg đến 8,6 kg | Ngọc Băng Nhọn | Lao rất nhanh, giữ phím cho chắc tay. | Mũi nhọn tới mức tự khoan thủng băng. |
| U12 | Borealis | Cá Cực Quang | ★★★ | 2,2 kg đến 27 kg | Ngọc Cực Quang | Một mình ở Aurora Mere, chỉ lên khi trời tối. | Vây nó phát sáng, người ta tưởng là cực quang. |

### Lilymere

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U13 | Lotus Nipper | Tôm Sen | ★ | 0,01 kg đến 0,11 kg | Ngọc Sen | Sống dưới các lá sen. | Ngủ trong nụ sen, sáng ra thơm phức. |
| U14 | Mossback | Cua Rêu | ★ | 0,03 kg đến 0,47 kg | Ngọc Vỏ Sò | Hay ở ven mai rùa cổ đại. | Rêu trên lưng là khu vườn nó tự trồng. |
| U15 | Skyskipper | Cá Chuồn | ★★ | 0,11 kg đến 0,91 kg | Ngọc Cánh | Thấy con nào bay khỏi mặt nước là nó. | Bay được nửa vòng hành tinh nếu thuận gió. |
| U16 | Lullaby Jelly | Sứa Trăng | ★★★ | 0,08 kg đến 2,2 kg | Ngọc Chuông | Nổi lên khi trời tối. | Nó sáng lên mỗi khi có người hát. |
| U17 | Parasol Ray | Cá Đuối | ★★★ | 5,1 kg đến 93 kg | Ngọc Vòng | Một mình ở Parasol Deep, giữa vòng lá sen lớn. | Hai con chồng lên nhau là thành cái ô. |
| U18 | Thunderbill | Cá Kiếm Bão | ★★★★ | 34 kg đến 393 kg | Ngọc Sét | Chỉ sống ở The Rumble, chỗ biển lúc nào cũng có sét. | Mỗi cú quất đuôi là một tiếng sấm. |

### Mudgrave

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U19 | Gravewhisker | Cá Trê Mộ | ★ | 0,27 kg đến 5,1 kg | Ngọc Bia Mộ | Có ở mọi kênh bùn. | Thích nằm dưới bia mộ vì ở đó mát. |
| U20 | Rootwriggle | Lươn Rễ Đước | ★★ | 3,4 kg đến 41 kg | Ngọc Rễ | Quấn quanh rễ đước ven kênh. | Nhổ nhầm một cái rễ là gặp nó. |
| U21 | Barebones | Cá Xương | ★★★ | 0,43 kg đến 7,3 kg | Ngọc Xương | Chỉ bơi khi trời tối. | Ăn hết sạch rồi mà nó vẫn bơi. |
| U22 | Old Snaggletooth | Cá Sấu Cổ | ★★★★ | 69 kg đến 973 kg | Ngọc Nanh | Một mình chiếm cả vũng bùn riêng, chấm xanh rêu trên bản đồ. | Nằm im cả ngàn năm, chỉ chờ có người thả câu. |

### Emberfall

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U23 | Cindergill | Cá Than | ★★ | 0,06 kg đến 0,64 kg | Ngọc Than Hồng | Nổi lềnh bềnh trên dung nham. | Đừng thổi, nó cháy to hơn đấy. |
| U24 | Sizzler | Tôm Magma | ★★ | 0,03 kg đến 0,43 kg | Ngọc Lửa | Búng tanh tách ven hồ dung nham. | Lúc nào câu lên cũng chín sẵn. |
| U25 | Hotseat Crab | Cua Đá Nóng | ★★★ | 0,16 kg đến 2,7 kg | Ngọc Hốc Đá | Trông như hòn đá có chân. | Ngồi nhầm lên nó là nhớ cả đời. |
| U26 | Wyrmling | Lươn Rồng | ★★★★ | 41 kg đến 549 kg | Ngọc Mắt Rồng | Một mình ở Wyrm Cauldron, giữa vòng xương rồng. | Cháu nhiều đời của con rồng ngủ dưới núi lửa. |

### The Driftwreck

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U27 | Splitling | Tế Bào Trôi | ★★ | 0,01 kg đến 0,27 kg | Ngọc Tế Bào | Trôi khắp các hồ nước đen. | Chia đôi mỗi khi bạn quay lưng. |
| U28 | Livewire | Cá Dây Điện | ★★★ | 0,43 kg đến 7,3 kg | Ngọc Lò Xo | Hay ở khe giữa hai tấm vỏ tàu. | Cắm đuôi vào ổ là sáng cả khoang. |
| U29 | Nullborn | Phôi Hư Không | ★★★ | 2,2 kg đến 58 kg | Ngọc Hư Không | Một mình ở Cradle Tank, giữa các bình ấp vỡ. | Chưa ai biết nó sẽ lớn thành con gì. |

### Hush

| Mã | Tên | Tên cũ | Số sao | Cân nặng | Ngọc | Gợi ý khi chưa câu | Lời ghi khi đã câu |
|---|---|---|---|---|---|---|---|
| U30 | Lastlight | Cá Cuối Cùng | ★★★★★ | 1288 kg đến 1288 kg | Ngọc Thế Giới | Bảy huy hiệu chỉ đường tới nó. | Chỉ có một con. Nó già hơn cả những hành tinh nó mang trên mình. |

Thứ đầu tiên câu được là chiếc găng: Threadbare Gauntlet (tên cũ: Găng Tay Cũ).
