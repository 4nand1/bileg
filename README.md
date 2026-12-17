# Bileg (Билэг)

<img src="icon.png" width="96" alt="Bileg icon">

Монгол билгийн тоолол Mac-ийн menu bar дээр. Дээр нь өнөөдрийн билгийн өдөр, дарахад сарын хуанли.

*Mongolian lunisolar calendar in the macOS menu bar. Offline.*

![Bileg](screenshot.png)

- Mac асахад автоматаар нээх сонголттой
- Өнөөдрийн билгийн сар, өдөр, жилийн нэр
- Сарын хуанли дээр өдөр бүрийн билгийн тоо
- Нийтээр амрах баярууд, Цагаан сар хүртэл үлдсэн хоног
- Интернэтгүй, нэмэлт зөвшөөрөл шаардахгүй, macOS 13+

## Суулгах

Apple silicon болон Intel-д зориулж build хийсэн. Intel Mac дээр туршаагүй.

1. [Releases](../../releases)-ээс `Bileg.zip` татаад задалж, `Bileg.app`-ыг Applications руу зөө.
2. App notarize хийгдээгүй тул эхний удаа **System Settings → Privacy & Security → Open Anyway** дарна.

Өөрөө build хийх: `./build.sh`

## Тооцоолол хэр зөв бэ

Төгсбуянт тооллын дүрмийг Svante Janson-ы [Tibetan calendar mathematics](https://arxiv.org/abs/1401.6285) судалгааны дагуу хэрэгжүүлсэн. `Bileg --selftest` дараахыг шалгана:

- 2000–2030 оны Цагаан сарын эхний өдөр (31/31)
- 2000–2019 оны илүү сарууд
- 2012 оны тасарсан, давхардсан өдөр бүр
- 2026–2036 оны Цагаан сарын эхний өдөр, өөр эх сурвалжийн ([qppstudio.net](https://www.qppstudio.net/global-holidays-observances/tsagaan-sar-mongolian-new-year.htm)) жагсаалттай (11/11)
- 2026 оны Засгийн газрын амралтын өдрүүд (Цагаан сар, Их дүйчэн, Чингис хааны өдөр)

Эхний гурав нь нэг эх сурвалжаас (тэр судалгаа) авсан өгөгдөл. Уг зохиогч монголд хэвлэгдсэн хуанлитай тулгаагүй, зарим жагсаалт зөрдөг гэж тэмдэглэсэн. Зөрүү олбол issue нээнэ үү.

Үс засуулах өдөр, суудал мэнгэ зэрэг зурхайн мэдээлэл ороогүй: найдвартай эх сурвалж хараахан алга.

## More small Mac tools

- [Mixi](https://github.com/4nand1/mixi): per-app volume
- [TextCrop](https://github.com/4nand1/textcrop): copy text from anywhere on screen
- [Shahagch](https://github.com/4nand1/shahagch): shrink files to fit an upload limit
- [Usgeer](https://github.com/4nand1/usgeer): Mongolian amount in words

MIT
