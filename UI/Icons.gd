class_name Icons
extends RefCounted
## Mọi biểu tượng của giao diện, vẽ bằng SVG ngay trong mã nên không cần file ảnh:
## biểu tượng trên nút, logo gemi, huy hiệu các hành tinh, nền nút bấm.

const GEMI := """<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" width="64" height="64">
<defs>
<linearGradient id="a" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#e6fff4"/><stop offset="1" stop-color="#7df2cd"/></linearGradient>
<linearGradient id="b" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#5ff0c4"/><stop offset="1" stop-color="#19b795"/></linearGradient>
<linearGradient id="c" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#22c8a2"/><stop offset="1" stop-color="#0b7d74"/></linearGradient>
<linearGradient id="d" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#12a28b"/><stop offset="1" stop-color="#075a5c"/></linearGradient>
<linearGradient id="r" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#fff3c0"/><stop offset="0.5" stop-color="#ffc84a"/><stop offset="1" stop-color="#e8902a"/></linearGradient>
</defs>
<path d="M60.5 24.5 C62 18 48 17.5 33 23 C16 29 3 38.5 4 44.5" fill="none" stroke="#7a4a12" stroke-width="6" stroke-linecap="round"/>
<path d="M60.5 24.5 C62 18 48 17.5 33 23 C16 29 3 38.5 4 44.5" fill="none" stroke="url(#r)" stroke-width="3.4" stroke-linecap="round"/>
<path d="M20 9 L44 9 L55 25 L32 57 L9 25 Z" fill="#064a4c" stroke="#043538" stroke-width="5" stroke-linejoin="round"/>
<path d="M20 9 L44 9 L39 24 L25 24 Z" fill="url(#a)"/>
<path d="M20 9 L25 24 L9 25 Z" fill="url(#b)"/>
<path d="M44 9 L55 25 L39 24 Z" fill="#35d9b0"/>
<path d="M9 25 L25 24 L32 57 Z" fill="url(#c)"/>
<path d="M25 24 L39 24 L32 57 Z" fill="url(#b)"/>
<path d="M39 24 L55 25 L32 57 Z" fill="url(#d)"/>
<path d="M22.5 11.5 L33 11.5 L30 16 L23.8 16 Z" fill="#ffffff" opacity="0.85"/>
<path d="M27.5 27 L31.5 27 L31.8 45 Z" fill="#ffffff" opacity="0.35"/>
<path d="M4 44.5 C5 50 17 48.5 31 43 C47 36.5 59.5 29.5 60.5 24.5" fill="none" stroke="#7a4a12" stroke-width="6" stroke-linecap="round"/>
<path d="M4 44.5 C5 50 17 48.5 31 43 C47 36.5 59.5 29.5 60.5 24.5" fill="none" stroke="url(#r)" stroke-width="3.4" stroke-linecap="round"/>
<path d="M52 5 L53.8 10.2 L59 12 L53.8 13.8 L52 19 L50.2 13.8 L45 12 L50.2 10.2 Z" fill="#ffffff"/>
</svg>"""

## Nét vẽ trong khung 24 × 24. Chữ "!" ở đầu: hình đặc, không phải nét.
const LINES := {
	"play": "!M7 4.5 L19.5 12 L7 19.5 Z",
	"book": "M4 5.5 C7 4 10 4.3 12 6 C14 4.3 17 4 20 5.5 L20 19 C17 17.6 14 17.8 12 19.5 C10 17.8 7 17.6 4 19 Z M12 6 L12 19.5",
	"bag": "M5 9 C5 7 6 6 8 6 L16 6 C18 6 19 7 19 9 L19 18 C19 19.5 18 20.5 16.5 20.5 L7.5 20.5 C6 20.5 5 19.5 5 18 Z M9 6 L9 4.5 C9 3.6 9.7 3 10.5 3 L13.5 3 C14.3 3 15 3.6 15 4.5 L15 6 M8.5 13 L15.5 13 M8.5 13 L8.5 16.5 L15.5 16.5 L15.5 13",
	"help": "M12 21 A9 9 0 1 0 12 3 A9 9 0 1 0 12 21 Z M9.3 9.4 C9.5 7.7 10.7 7 12 7 C13.6 7 14.8 8 14.8 9.5 C14.8 11.6 12 11.7 12 13.8 M12 16.8 L12 17",
	"home": "M4 11 L12 4 L20 11 M6 9.5 L6 20 L18 20 L18 9.5 M10 20 L10 14.5 L14 14.5 L14 20",
	"exit": "M14 4 L6 4 L6 20 L14 20 M10.5 12 L20.5 12 M17 8.5 L20.5 12 L17 15.5",
	"back": "M10 6 L4 12 L10 18 M4.5 12 L20 12",
	"planet": "M12 18.5 A6.5 6.5 0 1 0 12 5.5 A6.5 6.5 0 1 0 12 18.5 Z M6.2 9.3 C2.5 12.5 1.5 15.8 3 17 C5.2 18.7 11.5 16 15.8 12.3 C20 8.7 22.3 5.8 21 4.4 C20.2 3.6 18 4 15.6 5",
	"plus": "M12 5 L12 19 M5 12 L19 12",
	"list": "M9 6 L20 6 M9 12 L20 12 M9 18 L20 18 M4.5 6 L4.6 6 M4.5 12 L4.6 12 M4.5 18 L4.6 18",
	"full": "M4 9 L4 4 L9 4 M15 4 L20 4 L20 9 M20 15 L20 20 L15 20 M9 20 L4 20 L4 15",
	"window": "M4 5 L20 5 L20 19 L4 19 Z M4 9 L20 9",
	"heart": "!M12 20.5 C5 15.5 3 12 3 8.8 C3 6 5 4 7.6 4 C9.5 4 11.1 5 12 6.6 C12.9 5 14.5 4 16.4 4 C19 4 21 6 21 8.8 C21 12 19 15.5 12 20.5 Z",
	"drop": "!M12 2.5 C16 8 18.5 11.3 18.5 14.8 C18.5 18.6 15.6 21.5 12 21.5 C8.4 21.5 5.5 18.6 5.5 14.8 C5.5 11.3 8 8 12 2.5 Z",
	"ghost": "!M5 20.5 L5 11 C5 6.5 8 3.5 12 3.5 C16 3.5 19 6.5 19 11 L19 20.5 L16.7 18.5 L14.3 20.5 L12 18.5 L9.7 20.5 L7.3 18.5 Z",
	"ring": "M12 19 A7 7 0 1 0 12 5 A7 7 0 1 0 12 19 Z M12 1.8 L12 5 M10 2 L14 2",
	"rod": "M4 20.5 C9 16 15 9 18.5 3.5 M18.5 3.5 C20 8 19.8 11 19.8 13.5 C19.8 15.8 16.8 15.8 16.8 13.6 M6 18.8 L8.3 20.5",
	"flag": "M6 21 L6 4 M6 4.5 C10 2.5 13 7 18.5 4.5 L18.5 13 C13 15.5 10 11 6 13",
	"chair": "M7 3.5 L8.5 13 L17.5 13 M8.5 13 L6 20.5 M17.5 13 L18.5 20.5 M8 9.5 L18 9.5 L17.5 13 M7.3 16.8 L18 16.8",
	"camera": "M4 8 L8 8 L9.5 5.5 L14.5 5.5 L16 8 L20 8 L20 18.5 L4 18.5 Z M12 16.3 A3.3 3.3 0 1 0 12 9.7 A3.3 3.3 0 1 0 12 16.3 Z",
	"trash": "M5 7 L19 7 M9.5 7 L9.5 4.5 L14.5 4.5 L14.5 7 M6.8 7 L7.8 20 L16.2 20 L17.2 7 M10.3 10.5 L10.6 16.5 M13.7 10.5 L13.4 16.5",
	"map": "M3.5 6 L9 4 L15 6 L20.5 4 L20.5 18 L15 20 L9 18 L3.5 20 Z M9 4 L9 18 M15 6 L15 20",
	"pin": "M12 21 C8 15.5 6 12.6 6 9.4 C6 6 8.6 3.5 12 3.5 C15.4 3.5 18 6 18 9.4 C18 12.6 16 15.5 12 21 Z M12 11.5 A2.2 2.2 0 1 0 12 7.1 A2.2 2.2 0 1 0 12 11.5 Z",
	"gem": "!M7 4 L17 4 L21.5 9.5 L12 21 L2.5 9.5 Z",
	"tick": "M4.5 12.5 L10 18 L19.5 6.5",
	"gear": "M12 15.2 A3.2 3.2 0 1 0 12 8.8 A3.2 3.2 0 1 0 12 15.2 Z M12 3 L12 6 M12 18 L12 21 M3 12 L6 12 M18 12 L21 12 M5.6 5.6 L7.8 7.8 M16.2 16.2 L18.4 18.4 M5.6 18.4 L7.8 16.2 M16.2 7.8 L18.4 5.6 M12 18 A6 6 0 1 0 12 6 A6 6 0 1 0 12 18 Z",
	"eye": "M2.5 12 C5.5 7 8.5 5.5 12 5.5 C15.5 5.5 18.5 7 21.5 12 C18.5 17 15.5 18.5 12 18.5 C8.5 18.5 5.5 17 2.5 12 Z M12 14.8 A2.8 2.8 0 1 0 12 9.2 A2.8 2.8 0 1 0 12 14.8 Z",
	"suit": "!M8 3.5 C9.5 5.5 14.5 5.5 16 3.5 L21.5 7 L19 11.5 L17 10.6 L17 20.5 L7 20.5 L7 10.6 L5 11.5 L2.5 7 Z",
	"hat": "!M3 18.5 C3 17 4 16.3 5.5 16.3 C6 9 9.5 4.5 14.5 5 C18 5.4 20.5 8.5 20.8 12 L18.6 12.2 C18.3 11 17.7 10.2 16.8 9.8 C17.4 12 17.7 14 17.8 16.3 C19.3 16.3 20.3 17 20.3 18.5 C20.3 20 19.3 20.7 17.8 20.7 L5.5 20.7 C4 20.7 3 20 3 18.5 Z",
	"lamp": "M9 5.5 C9 3.5 10.3 2.8 12 2.8 C13.7 2.8 15 3.5 15 5.5 M7 6 L17 6 M8 6 C6.4 9 6.4 15 8 18 L16 18 C17.6 15 17.6 9 16 6 M7 18 L17 18 L17 20.8 L7 20.8 Z M12 14.8 C10.3 13 10.8 11.5 12 9.5 C13.2 11.5 13.7 13 12 14.8 Z",
	"ship": "!M12 2.5 C15 6 16 9 16 13 L20.5 17.5 L20.5 20 L14.5 18.3 L13.5 21 L10.5 21 L9.5 18.3 L3.5 20 L3.5 17.5 L8 13 C8 9 9 6 12 2.5 Z",
	"tent": "M3 20 L12 4.5 L21 20 Z M12 11 L8.5 20 M12 11 L15.5 20",
	"parcel": "!M4 8 L12 4 L20 8 L20 17 L12 21 L4 17 Z",
	"village": "M3 20.5 L3 12 L8.5 7.5 L14 12 L14 20.5 Z M14 20.5 L21 20.5 L21 9 L16.5 4.5 L11.5 9.5 M7 20.5 L7 15.5 L10 15.5 L10 20.5",
	"lock": "M6 11 L18 11 L18 20 L6 20 Z M8.5 11 L8.5 7.5 C8.5 5.3 10 4 12 4 C14 4 15.5 5.3 15.5 7.5 L15.5 11 M12 14.5 L12 16.5",
	"up": "M12 20 L12 4.5 M6.5 10 L12 4.5 L17.5 10",
	"far": "M3 19 C6 5 17 4 20.5 16.5 M20.8 10.5 L20.5 16.8 L14.8 15",
	"best": "!M12 2.5 L14.9 8.8 L21.7 9.6 L16.6 14.2 L18 21 L12 17.6 L6 21 L7.4 14.2 L2.3 9.6 L9.1 8.8 Z",
}

## Hình trên huy hiệu, khung 64 × 64, tâm ở (32, 32).
const EMBLEMS := {
	"goc": "<path d='M20 42 C13 42 12 33 19 31.5 C19 24 28 21 32.5 26 C38 22 46 26 45 32 C51 33 50 42 44 42 Z'/>",
	"cat": "<circle cx='41' cy='25' r='5.5'/><path d='M13 42 C20 41 23 30 29 29 C34 31 36 39 51 42 Z'/><path d='M29 29 C27 34 30 38 35 42 L26 42 C29 38 28 33 29 29 Z' opacity='0.35' fill='#000000'/>",
	"bang": "<g fill='none' stroke='#ffffff' stroke-width='3.4' stroke-linecap='round'><path d='M32 17 L32 47 M19 24.5 L45 39.5 M45 24.5 L19 39.5 M28 20 L32 24 L36 20 M28 44 L32 40 L36 44 M19.5 30 L24.5 27.7 L24 22 M44.5 34 L39.5 36.3 L40 42 M44.5 30 L39.5 27.7 L40 22 M19.5 34 L24.5 36.3 L24 42'/></g>",
	"nuoc": "<g fill='none' stroke='#ffffff' stroke-width='4' stroke-linecap='round'><path d='M16 27 C20 22 24 22 28 27 C32 32 36 32 40 27 C43 23.5 46 23.5 48 25.5 M16 38 C20 33 24 33 28 38 C32 43 36 43 40 38 C43 34.5 46 34.5 48 36.5'/></g>",
	"bun": "<path d='M22 45 L22 28 C22 21 26 17.5 32 17.5 C38 17.5 42 21 42 28 L42 45 Z'/><path d='M32 23 L32 36 M27.5 27.5 L36.5 27.5' stroke='#000000' stroke-opacity='0.45' stroke-width='3.2' fill='none' stroke-linecap='round'/><path d='M17 46.5 L47 46.5' stroke='#ffffff' stroke-width='4' stroke-linecap='round'/>",
	"lua": "<path d='M33 15 C36 23 45 26 44 36 C43.3 43 38 47 32 47 C25.5 47 20 42.5 20 36 C20 30.5 24 28 25 23 C28 25 29 27 29 30 C32 27 33.5 21 33 15 Z'/><path d='M32.5 32 C35 35 37.5 37 37 40.5 C36.5 43.5 34.5 45 32 45 C29 45 27 43 27 40 C27 37 31 36 32.5 32 Z' fill='#000000' opacity='0.3'/>",
	"tau": "<path d='M28.5 16 L35.5 16 L36.5 21 L41 23 L45.5 20.5 L48 26.5 L44.5 30 L44.5 34 L48 37.5 L45.5 43.5 L41 41 L36.5 43 L35.5 48 L28.5 48 L27.5 43 L23 41 L18.5 43.5 L16 37.5 L19.5 34 L19.5 30 L16 26.5 L18.5 20.5 L23 23 L27.5 21 Z'/><circle cx='32' cy='32' r='6' fill='#000000' opacity='0.45'/>",
	"cuoi": "<path d='M32 15 L36.6 26.6 L49 27.4 L39.4 35.3 L42.5 47.4 L32 40.7 L21.5 47.4 L24.6 35.3 L15 27.4 L27.4 26.6 Z'/>",
}

static var _made := {}


## Biểu tượng nét, màu trắng để nút tự nhuộm; hoặc màu cho sẵn.
static func line(name: String, color := "ffffff", size := 24) -> Texture2D:
	var path: String = LINES[name]
	var paint := "fill='#%s' stroke='#%s' stroke-width='1'" % [color, color] if path.begins_with("!") else "fill='none' stroke='#%s' stroke-width='2.1'" % color
	return _svg("%s|%s|%d" % [name, color, size], "<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 24 24' width='24' height='24'><path d='%s' %s stroke-linecap='round' stroke-linejoin='round'/></svg>" % [path.trim_prefix("!"), paint], size / 24.0 * 2.0)


## Logo gemi: viên ngọc lục bảo có vành đai vàng như một hành tinh nhỏ.
static func gemi() -> Texture2D:
	return _svg("gemi", GEMI, 2.0)


## Bình thuốc đầy nước màu, trên thân có hình cho biết công dụng.
static func flask(sign: String, color: String) -> Texture2D:
	var low := Color(color).darkened(0.45).to_html(false)
	return _svg("flask|%s|%s" % [sign, color], """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64' width='64' height='64'>
<defs><linearGradient id='w' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#%s'/><stop offset='1' stop-color='#%s'/></linearGradient></defs>
<path d='M25 12 L39 12 L39 23 C50 27 55 35 55 43 C55 54 46 60 32 60 C18 60 9 54 9 43 C9 35 14 27 25 23 Z' fill='#e8f4ff' fill-opacity='0.35' stroke='#f4faff' stroke-width='3'/>
<path d='M13 38 C20 34 26 42 34 38 C41 35 46 37 51 39 C53 50 45 56.5 32 56.5 C19 56.5 11 50 13 38 Z' fill='url(#w)'/>
<path d='M24 4 L40 4 L40 13 L24 13 Z' fill='#b07a48' stroke='#7a4f2a' stroke-width='2'/>
<g transform='translate(20.5 33) scale(0.96)'><path d='%s' fill='#ffffff'/></g>
<path d='M17 33 C15 36 14.5 39 15 43' fill='none' stroke='#ffffff' stroke-width='3' stroke-linecap='round' opacity='0.8'/></svg>""" % [color, low, String(LINES[sign]).trim_prefix("!")], 2.0)


## Huy hiệu của một hành tinh; chưa có thì xám và mờ.
static func medal(id: String, owned: bool) -> Texture2D:
	var tone := Color(FishCatalog.planet(id).color)
	if not owned:
		tone = tone.lerp(Color("4a5670"), 0.6).darkened(0.15)
	var rim := ["#fff2c4", "#f0b24a", "#9c5f1c"] if owned else ["#8a96ac", "#5c6880", "#2c3548"]
	var notches := ""
	for i in 16:
		var a := TAU * i / 16.0
		notches += "<circle cx='%.2f' cy='%.2f' r='5.2'/>" % [32.0 + cos(a) * 25.0, 32.0 + sin(a) * 25.0]
	var text := """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64' width='64' height='64'><defs>
<linearGradient id='r' x1='0' y1='0' x2='1' y2='1'><stop offset='0' stop-color='%s'/><stop offset='0.5' stop-color='%s'/><stop offset='1' stop-color='%s'/></linearGradient>
<linearGradient id='f' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#%s'/><stop offset='1' stop-color='#%s'/></linearGradient></defs>
<g fill='%s'>%s<circle cx='32' cy='32' r='27.5'/></g><g fill='url(#r)'><circle cx='32' cy='32' r='26.6'/></g>
<circle cx='32' cy='32' r='22.6' fill='%s'/><circle cx='32' cy='32' r='21.4' fill='url(#f)'/>
<g fill='#ffffff' opacity='%s'>%s</g>
<path d='M14.5 25 A19 19 0 0 1 41 15.3 A24 24 0 0 0 14.5 25 Z' fill='#ffffff' opacity='%s'/></svg>""" % [
		rim[0], rim[1], rim[2], tone.lightened(0.12).to_html(false), tone.darkened(0.42).to_html(false), rim[2], notches, rim[2],
		"1" if owned else "0.5", EMBLEMS[id], "0.45" if owned else "0.12"]
	return _svg("medal|%s|%s" % [id, owned], text, 3.0)


## Dấu TT của người làm game: chữ T trắng, chữ T đỏ, giữa là sợi cước thả lưỡi câu, trên nền đen.
static func maker() -> Texture2D:
	return _svg("maker", """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 120 120' width='120' height='120'>
<circle cx='60' cy='60' r='58' fill='#ffffff'/><circle cx='60' cy='60' r='54.5' fill='#0d0d10'/>
<circle cx='60' cy='60' r='49.5' fill='none' stroke='#e01f2d' stroke-width='3'/>
<path d='M20 38 H57 V50 H44.5 V88 H32.5 V50 H20 Z' fill='#ffffff'/>
<path d='M62 38 H99 V50 H86.5 V88 H74.5 V50 H62 Z' fill='#e01f2d'/>
<path d='M59.5 38 V84 A7 7 0 0 1 45.8 86' transform='translate(0 8)' fill='none' stroke='#ffffff' stroke-width='2.6' stroke-linecap='round'/>
<path d='M44 96 L45 88 L51 93.5 Z' fill='#ffffff'/></svg>""", 3.0)


## Nền nút như một phím nổi: mặt chuyển màu từ trên xuống, cạnh dưới dày. sink: mặt nút lún xuống bao nhiêu.
static func key(top: String, low: String, edge: String, shine := 0.22, sink := 0.0, rim := "", clear := 1.0) -> Texture2D:
	var ring := "<rect x='1.2' y='%.1f' width='61.6' height='%.1f' rx='14.5' fill='none' stroke='#%s' stroke-width='2.4'/>" % [1.2 + sink, 61.6 - sink, rim] if rim != "" else ""
	return _svg("key|%s|%s|%s|%.2f|%.1f|%s|%.2f" % [top, low, edge, shine, sink, rim, clear], """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 64 64' width='64' height='64'><defs>
<linearGradient id='g' x1='0' y1='0' x2='0' y2='1'><stop offset='0' stop-color='#%s'/><stop offset='1' stop-color='#%s'/></linearGradient></defs>
<g opacity='%.2f'><rect x='2' y='%.1f' width='60' height='%.1f' rx='14' fill='#%s'/>
<rect x='2' y='%.1f' width='60' height='56' rx='14' fill='url(#g)'/>
<rect x='3.4' y='%.1f' width='57.2' height='53.2' rx='12.8' fill='none' stroke='#ffffff' stroke-opacity='%.2f' stroke-width='1.6'/></g>%s</svg>""" % [
		top, low, clear, 2.0 + sink, 60.0 - sink, edge, 2.0 + sink, 3.4 + sink, shine, ring], 1.0)


## Công tắc bật tắt.
static func toggle(on: bool, dim := false) -> Texture2D:
	return _svg("toggle|%s|%s" % [on, dim], """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 52 28' width='52' height='28'><g opacity='%s'>
<rect x='1' y='2' width='50' height='24' rx='12' fill='%s' stroke='%s' stroke-width='2'/><circle cx='%d' cy='15' r='9' fill='#000000' opacity='0.35'/>
<circle cx='%d' cy='14' r='9' fill='%s'/></g></svg>""" % ["0.4" if dim else "1", "#2fae8c" if on else "#1a2740", "#8ff0cf" if on else "#4c5f80", 38 if on else 14, 38 if on else 14, "#ffffff" if on else "#aab8ce"], 1.0)


## Núm tròn của thanh trượt.
static func knob(bright: bool) -> Texture2D:
	return _svg("knob|%s" % bright, """<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 26 26' width='26' height='26'><circle cx='13' cy='14' r='10.5' fill='#000000' opacity='0.35'/>
<circle cx='13' cy='13' r='10.5' fill='%s'/><circle cx='13' cy='13' r='4.2' fill='%s'/></svg>""" % ["#fff0cc" if bright else "#f3f7ff", "#e89a3a" if bright else "#4f86c0"], 1.0)


static func _svg(id: String, text: String, scale: float) -> Texture2D:
	if not _made.has(id):
		var image := Image.new()
		if image.load_svg_from_string(text, scale) != OK:
			push_warning("Không vẽ được biểu tượng " + id)
			image = Image.create_empty(8, 8, false, Image.FORMAT_RGBA8)
		image.generate_mipmaps()
		_made[id] = ImageTexture.create_from_image(image)
	return _made[id]
