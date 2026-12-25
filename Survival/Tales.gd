class_name Tales
extends RefCounted
## Cốt truyện: những trang nhật ký giấu trong lớp lót chiếc găng cũ, và câu dẫn khi lần đầu đặt chân tới một hành tinh.
## Mỗi huy hiệu mở một trang. Đủ bảy huy hiệu mở trang thứ chín, gặp Lastlight thì có trang cuối.
## Trang công thức thì khác: bà để lại mỗi làng một dòng, thành người nhà ở làng nào mới được đọc dòng của làng đó.

const PAGES: Array[Dictionary] = [
	{id = "gang", title = "Viết trên lớp lót", when = "Không ghi ngày",
		text = "Ai câu được chiếc găng này thì đừng vứt nhé. Nó sờn vì tôi dùng nhiều, chứ chưa hỏng đâu. Ngón trỏ hơi chật.\n\nTrên mu bàn tay có bảy cái ổ. Để làm gì thì tôi mất nửa đời mới hiểu, nên thôi, cứ để bạn tự tìm cho vui.\n\nTôi có giấu mấy trang nhật ký trong này. Lấp được một ổ thì sẽ có một trang chịu chui ra.\n\nM."},
	{id = "goc", title = "Rơi", when = "Ngày thứ nhất",
		text = "Tôi rơi xuống đây bằng mông. May mà cỏ mềm. Mây bay thấp tới mức thò tay ra là ướt.\n\nMấy con cừu nhìn tôi một cái rồi nhai tiếp, cứ như ngày nào cũng có người rơi.\n\nTối đến tôi ngồi câu trên mây, được một con Puffling. Chưa kịp cân thì gió thổi nó bay mất. Tôi cười một mình rất lâu, rồi chợt nhớ ở nhà giờ này chắc có đứa đang đòi ăn."},
	{id = "cat", title = "Đứng trên lưng sâu", when = "Ngày thứ mười chín",
		text = "Nóng tới mức nghĩ cũng thấy mệt. Ở đây phải đi như đi ăn trộm. Cứ chạy một đoạn là có thứ gì dưới đất đi theo.\n\nTrốn mãi cũng chán, tôi móc luôn sợi dây vào nó. Cả buổi chiều hôm ấy tôi đứng trên lưng sâu cát, hai tay ghì dây, vừa phóng vừa la.\n\nBảy mươi tuổi mà la như thế thì hơi kỳ. Nhưng có ai ở đây đâu mà ngại."},
	{id = "nuoc", title = "Khách của rùa", when = "Ngày thứ bốn mươi mốt",
		text = "Không có bờ nào cả. Chỉ có lá sen, và ba con rùa già tới mức quên cả tên mình.\n\nCon lớn nhất cho tôi ngủ nhờ trên mai. Nửa đêm nó lặn xuống tắm, quên béng là đang có khách.\n\nTôi phơi quyển nhật ký này mất hai ngày. Chữ nào nhòe là tại nó, không phải tại tôi khóc."},
	{id = "bun", title = "Đọc tên", when = "Ngày thứ sáu mươi sáu",
		text = "Bia mộ nhiều vô kể mà không tấm nào có tên. Tôi đi dọc hết một dãy, đọc to những cái tên tôi còn nhớ, cho chúng đỡ trống.\n\nTrong rừng có một bà nhện to bằng cái nhà. Bà ấy lắng tai thì tôi đứng im, bà ấy quay đi thì tôi làm tiếp. Y như hồi canh cháu ngủ trưa.\n\nĐến lúc về, bà ấy chìa một cái chân ra. Chúng tôi bắt tay nhau."},
	{id = "bang", title = "Ánh sáng có vảy", when = "Ngày thứ chín mươi",
		text = "Lạnh quá, tôi phải nhóm lửa bằng mấy trang viết dở. Vì vậy từ hôm bảy mươi tới hôm tám mươi chín, coi như tôi không làm gì cả.\n\nĐêm ở đây có một dải sáng vắt ngang trời. Ai cũng gọi là cực quang. Tôi nằm ngửa nhìn thật kỹ.\n\nNó có vảy. Một con cá rất lớn đã bơi qua chỗ này, lâu lắm rồi, mà ánh sáng của nó vẫn chưa tan hết."},
	{id = "lua", title = "Ghế nóng", when = "Ngày thứ một trăm lẻ hai",
		text = "Tôi ngồi xuống một hòn đá nghỉ chân. Hòn đá đứng dậy đi mất. Từ hôm đó tôi mang theo ghế.\n\nDưới chân núi có con rồng ngủ, ngáy đều đều như ông nhà tôi ngày xưa.\n\nTôi định đi ngay, thế mà lại ngồi nghe tới gần sáng. Lâu lắm rồi tôi mới ngủ ngon như vậy."},
	{id = "tau", title = "Họ mang theo lưới", when = "Ngày thứ một trăm hai mươi",
		text = "Một con tàu to bằng cả hành tinh, và không còn ai. Tôi tìm được bốn đoạn băng.\n\nHọ cũng đi tìm con cá ấy. Họ mang theo lưới, đèn pha, và một nghìn người.\n\nTôi chỉ có cái cần câu, với một lời hứa. Trước khi đi tôi treo lên tường một khung ảnh trống, dặn nó rằng bà đi chụp tấm ảnh này rồi bà về."},
	{id = "du", title = "Bảy hạt sáng", when = "Tôi thôi đếm ngày rồi",
		text = "Giờ thì tôi hiểu bảy cái ổ để làm gì. Ngày xưa nó bơi qua đây, đánh rơi bảy hạt sáng, và mỗi hạt lớn lên thành một thế giới. Ai gom đủ bảy thì nó biết là có người đã đi theo nó tới cùng.\n\nTay tôi run rồi, cầm cần không còn chắc. Tôi thả chiếc găng xuống nước đây. Thế nào cũng có đứa câu được.\n\nMà nếu đứa đó có cái đuôi cứ ngoe nguẩy mỗi khi cá cắn câu, thì này cháu, bà biết thế nào cháu cũng đi tìm mà."},
	{id = "cuoi", title = "Trang cuối", when = "Kẹp dưới một chiếc vảy của Lastlight",
		text = "Bà gặp nó rồi. Nó già, nó mệt, và nó mừng lắm khi thấy có người tới.\n\nBà không câu. Bà ngồi với nó tới sáng, rồi nhờ nó một việc: hôm nào có đứa mèo nhà bà tới đây, cứ giả vờ thua nó một trận cho nó vui.\n\nTấm ảnh trong khung là để cháu chụp đấy. Bà về trước, nồi cá kho để trên bếp. Cửa không khóa."},
	{id = "kho", title = "Nồi cá kho", when = "Bảy mảnh giấy, bảy ngôi làng", text = ""},
]
const RECIPE: Array[String] = ["goc", "bang", "cat", "lua", "bun", "tau", "nuoc"]  ## thứ tự nấu
const WHOLE := "Bà biết cháu sẽ gom đủ mà. Công thức này một người nấu thì cũng xong, có điều chẳng bao giờ ngon. Nên bà chia làm bảy, gửi mỗi nơi một câu, để cháu phải ngồi ăn với đủ mặt người ta đã."

## Lần đầu đặt chân xuống: [dòng to, dòng nhỏ].
const ARRIVALS := {
	"cat": ["DUNARA", "Cát ở đây biết nghe. Đi nhẹ thôi."],
	"nuoc": ["LILYMERE", "Không có bờ. Chỉ có lá sen, ba con rùa, và rất nhiều trời."],
	"bun": ["MUDGRAVE", "Bia mộ không tên. Cỏ rạp thành lối, như thể vừa có ai đi ngang."],
	"bang": ["FROSTHOLM", "Rét tê cả ria. Đằng kia có ánh sáng gì, trông như vảy cá."],
	"lua": ["EMBERFALL", "Mặt đất đang thở. Hòn đá nào cũng nên hỏi trước khi ngồi."],
	"tau": ["THE DRIFTWRECK", "Từng có một nghìn người ở đây. Giờ chỉ còn mấy ngọn đèn chớp tắt."],
	"cuoi": ["HUSH", "Yên quá. Dưới hồ có ai đó đang nằm mơ."],
}


static func has(id: String) -> bool:
	match id:
		"gang":
			return Progress.glove
		"du":
			return Progress.badges.size() >= FishCatalog.PLANETS.size()
		"cuoi":
			return Progress.catches.has(FishCatalog.LAST.id)
		"kho":
			return VillageData.families() > 0
	return id in Progress.badges


## Chữ trên một trang. Công thức nấu cá thì mỗi làng một dòng, làng nào chưa thân thì để trống.
static func words(page: Dictionary) -> String:
	if page.id != "kho":
		return page.text
	var lines: Array[String] = []
	for id in RECIPE:
		var known := VillageData.level(id) == VillageData.LEVELS.size() - 1
		lines.append("%s:  %s" % [VillageData.PLACES[id].name, VillageData.PLACES[id].note if known else "…"])
	if VillageData.families() == RECIPE.size():
		lines.append("\n" + WHOLE)
	return "\n".join(lines)


static func count() -> int:
	return PAGES.filter(func(p: Dictionary) -> bool: return has(p.id)).size()
