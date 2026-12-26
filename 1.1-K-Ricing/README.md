# K-Ricing 1.1

ثيم Hyprland أبيض وأسود (monochrome) متعمول على مقاس **Toshiba Satellite C50-A** (Celeron 1005M + Intel HD 2500، شاشة 1366x768) على **CachyOS**، بنفس تصميم صور المرجع.

| Control center | Settings |
|---|---|
| ![control center](previews/control-center.jpg) | ![settings](previews/settings.jpg) |
| **Notifications** | **Popups + OSD** |
| ![notifications](previews/notifications.jpg) | ![popups and osd](previews/popups-and-osd.jpg) |
| **Wallpaper picker** | **ألوان من الخلفية** |
| ![wallpaper picker](previews/wallpaper-picker.jpg) | ![colours](previews/colours-from-wallpaper.jpg) |

> الصور دي متاخدة من تشغيل كود الـ shell في بيئة اختبار ببيانات تجريبية، مش من جهاز Hyprland حقيقي.

## التثبيت

محتاج CachyOS أو Arch و **Hyprland 0.57 أو أحدث** (الإعدادات مكتوبة بـ Lua، ومتراجعة على 0.57).

```bash
git clone https://github.com/ywsfhjazy756-droid/Hyprland-Ricing.git
cd Hyprland-Ricing/1.1-K-Ricing
./install.sh
```

> لو لسه ما اتعملش merge لـ `main`، استخدم `git clone -b arena/7a77e040-hyprland-ricing` بدل `git clone` بس.

بعدها اعمل log out واختار Hyprland من شاشة الدخول.

- إعداداتك القديمة بتتنقل (مش بتتمسح) لـ `~/.config-backup/kricing-<التاريخ>/`.
- `./install.sh --no-packages` يثبّت الإعدادات بس.
- `./install.sh --link` يعمل symlinks بدل النسخ، فأي `git pull` يتطبق على طول.

## فيه إيه

- **Bar** جزر عايمة: الإشعارات، الساعة، الـ workspaces، الـ Wi-Fi و Bluetooth والبطارية والصوت، و CPU/RAM.
- **Control center**: أزرار Wi-Fi و Bluetooth و Do Not Disturb و Night Light، وشرايط الصوت والسطوع، والبطارية، وقفل/نوم/restart/إطفاء (الاتنين الأخيرين محتاجين ضغطتين).
- **الإشعارات**: popups ولوحة سجل (مش محتاج dunst ولا mako).
- **OSD** للصوت والسطوع وتغيير اللغة.
- **System Settings**: الشبكات، Bluetooth، الشاشة، الصوت، البطارية، المظهر، الاختصارات، التخزين، برامج البدء، ومعلومات الجهاز.
- **Launcher** بـ rofi: تابات وكروت 3×4 بنفس ترتيب الصورة (بيعرض المتسطّب عندك بس).
- **الخلفيات**: اختيار بـ `SUPER + W` مع transition، والألوان بتتأخد من الخلفية لـ kitty و rofi وشاشة القفل والـ borders.
- **شاشة القفل** (hyprlock) بالساعة الـ blocky، و hypridle للخمول، و hyprsunset للـ night light.
- **kitty** و **yazi** و **fastfetch** وأمر `momoi-dance` (اكتبه في kitty).
- **Terminal widgets على الـ desktop** (على workspace 1 بس): موموي بترقص وبتقول «Youssef Hegazy» مالية النص اليمين، والنص الشمال متقسم تلاتات: fastfetch فوق، الساعة في النص، ومطر الرموز (matrix) تحت. دي شبابيك عادية: حرّكها وكبّرها واصغرها واقفلها زي أي شباك (`SUPER + Shift + W` بيخفيها ويظهرها كلها مرة واحدة)، وبتتخفي لوحدها لما تنقل على أي workspace تاني. من الإعدادات (`Appearance`) تقدر تقفلها خالص.
- **قائمة الباور بـ SUPER**: دوسة واحدة على زرار الـ Super بتفتح قائمة مملية الشاشة (Lock / Shutdown / Suspend / Reboot / Logout / Hibernate) بالأسهم أو حروف `L/S/U/R/O/H` أو بالماوس. الـ Hibernate محتاج swap على الديسك (مش zram)؛ لو مش متظبط هتطلعلك رسالة تقول كده بدل ما تفشل في صمت.
- **الكرسر أسود** (ثيم `KRicing-Black` بحد أبيض رفيع عشان يبان على أي خلفية).
- **Zen Browser و Vesktop**: شفافين وبياخدوا ألوان الخلفية تلقائيًا (مرة واحدة بس لكل بروفايل — لو قفلت الشفافية جوه البرنامج هتفضل مقفولة).
- **kitty**: الكرسر بيجرى وراه أثر خفيف وانت بتكتب.
- **fastfetch** بنفس ستايل الصورة: بوكسات `┌──┐` حوالين المجموعات وأيقونة قبل كل سطر، وشعار حرف **K** (ملف `fastfetch/logos/k.txt`).
- **Running apps**: من قائمة الباور دوسة على SUPER زرار «Running apps» (أو حرف `A`) بيوريك البرامج الشغالة باستهلاك الـ CPU والرام بتاعها، وعلامة × بتقفل أي برنامج.
- **ساعة شاشة القفل** ليها ٣ أشكال من `Settings > Appearance > Lock screen`: Blocky (الحالية)، Minimal، و Mono.

## الاختصارات

| الاختصار | بيعمل إيه |
|---|---|
| `SUPER + Enter` | terminal |
| `SUPER + C` | terminal عايمة في نص الشاشة |
| `SUPER + Shift + W` | إخفاء/إظهار الـ desktop widgets كلها |
| `SUPER` (دوسة واحدة) | قائمة الباور (Lock / إطفاء / نوم / ريستارت / خروج / Hibernate) |
| `SUPER + D` أو `SUPER + Space` | launcher |
| `SUPER + E` / `SUPER + Shift + E` | yazi / Thunar |
| `SUPER + B` | المتصفح |
| `SUPER + V` | سجل الـ clipboard |
| `SUPER + W` | الخلفيات |
| `SUPER + A` / `SUPER + N` / `SUPER + I` | control center / الإشعارات / الإعدادات |
| `SUPER + /` | كل الاختصارات |
| `SUPER + L` | قفل الشاشة |
| `SUPER + G` | game mode (من غير blur ولا animations، للألعاب) |
| `SUPER + Q` / `T` / `F` / `M` | قفل الشباك / floating / fullscreen / maximize |
| `SUPER + الأسهم` (مع `Shift` للتحريك) | التنقل بين الشبابيك |
| `SUPER + 1…0` (مع `Shift` لنقل الشباك) | الـ workspaces |
| `Print` / `Shift + Print` | screenshot للشاشة / لجزء |
| `Alt + Shift` | عربي / إنجليزي |
| `SUPER + Shift + M` | الخروج من Hyprland |

## التعديل

- **المظهر** (blur، animations، المسافات، الحواف، شفافية الـ terminal، و terminal الـ widgets): من `Settings > Hyprland & Appearance`.
- **Hibernate**: محتاج swap على الديسك أكبر من الرام (`sudo systemctl mask sleep.target` مش مطلوب؛ شوف ويكي Arch على `swap file` + `resume`).
- **اختصارات وقواعد خاصة بيك**: اكتبها في `~/.config/hypr/modules/custom.lua` (الـ installer مش بيلمسه).
- **خلفيات**: حطها في `~/Pictures/Wallpapers` (jpg / png / webp / gif).
- **ترتيب وأسماء البرامج في الـ launcher**: `~/.config/kricing/apps.json`.
- **رسالة البنت اللي بترقص**: `momoi-dance "أي كلام"` أو `export MOMOI_MSG=...`.

## لو حاجة مش شغالة

```bash
hyprctl configerrors      # أخطاء في إعدادات Hyprland
qs log -c kricing         # log الـ bar واللوحات
qs -c kricing             # تشغيل الـ shell من الـ terminal
```

- **ولا اختصار شغال:** Hyprland بيدخل وضع الطوارئ، و `SUPER + Q` بيفتح terminal و `SUPER + M` بيخرج.
- **رجعك لشاشة الدخول:** دوس `Ctrl + Alt + F3` (في Toshiba ممكن تحتاج `Fn` معاهم)، ادخل بحسابك، اكتب `start-hyprland` وصوّر الأخطاء.

## الملفات

```
hypr/         hyprland.lua + modules/ + hyprlock + hypridle + scripts/
quickshell/   shell.qml، services/، components/، modules/
rofi/         launcher.rasi، clipboard.rasi، apps.json
kitty/ yazi/ fastfetch/ zsh/ desktop/
assets/       الخلفيات، الأيقونات، خط الساعة، رقصة momoi
tools/        سكريبتات توليد الأيقونات والخط والرقصة (مش محتاجها للتثبيت)
```

## Credits

الأيقونات مولّدة من رموز Material Design Icons (Apache-2.0) و Font Logos الموجودين في Nerd Fonts. الخلفيات ورسمة momoi مولّدين بالذكاء الاصطناعي للمشروع ده.
