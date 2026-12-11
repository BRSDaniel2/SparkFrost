pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell

// Interface text in Romanian, English and Japanese, plus date formats.
// Bindings that call t() update the moment the language changes.
Singleton {
    id: root

    readonly property string lang: Settings.o.language
    readonly property var locale: Qt.locale(root.lang === "ja" ? "ja_JP" : (root.lang === "en" ? "en_US" : "ro_RO"))

    function t(key) {
        const entry = root.strings[key];
        if (!entry)
            return key;
        return entry[root.lang] ?? entry["en"] ?? key;
    }

    function cap(s) {
        return s.length > 0 ? s[0].toUpperCase() + s.slice(1) : s;
    }

    function time(date, seconds) {
        if (!date)
            return "";
        const fmt = Settings.o.clock24 ? (seconds ? "HH:mm:ss" : "HH:mm") : (seconds ? "h:mm:ss AP" : "h:mm AP");
        return date.toLocaleTimeString(root.locale, fmt);
    }
    function shortDate(date) {
        if (!date)
            return "";
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "M月d日(ddd)");
        if (root.lang === "en")
            return date.toLocaleDateString(root.locale, "ddd, MMM d");
        return date.toLocaleDateString(root.locale, "ddd, d MMM");
    }
    function longDate(date) {
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "yyyy年M月d日");
        if (root.lang === "en")
            return date.toLocaleDateString(root.locale, "MMMM d, yyyy");
        return date.toLocaleDateString(root.locale, "d MMMM yyyy");
    }
    function weekday(date) {
        return root.cap(date.toLocaleDateString(root.locale, "dddd"));
    }
    function monthYear(date) {
        if (root.lang === "ja")
            return date.toLocaleDateString(root.locale, "yyyy年M月");
        return root.cap(date.toLocaleDateString(root.locale, "MMMM yyyy"));
    }
    function weekdays() {
        if (root.lang === "ja")
            return ["月", "火", "水", "木", "金", "土", "日"];
        if (root.lang === "en")
            return ["Mo", "Tu", "We", "Th", "Fr", "Sa", "Su"];
        return ["Lu", "Ma", "Mi", "Jo", "Vi", "Sâ", "Du"];
    }
    function hour(date) {
        if (!date)
            return "";
        if (root.lang === "ja")
            return date.getHours() + "時";
        return Settings.o.clock24 ? date.toLocaleTimeString(root.locale, "HH:mm") : date.toLocaleTimeString(root.locale, "h AP");
    }

    readonly property var strings: ({
            // Bar and common
            "workspace": {
                ro: "Spațiul de lucru",
                en: "Workspace",
                ja: "ワークスペース"
            },
            "calendar": {
                ro: "Calendar și vreme",
                en: "Calendar and weather",
                ja: "カレンダーと天気"
            },
            "cpu": {
                ro: "CPU",
                en: "CPU",
                ja: "CPU"
            },
            "gpu": {
                ro: "GPU",
                en: "GPU",
                ja: "GPU"
            },
            "ram": {
                ro: "RAM",
                en: "RAM",
                ja: "メモリ"
            },
            "temp": {
                ro: "Temperatură",
                en: "Temperature",
                ja: "温度"
            },
            "net": {
                ro: "Rețea",
                en: "Network",
                ja: "ネットワーク"
            },
            "temperature": {
                ro: "Temperatură",
                en: "Temperature",
                ja: "温度"
            },
            "memory": {
                ro: "Memorie",
                en: "Memory",
                ja: "メモリ"
            },
            "network": {
                ro: "Rețea",
                en: "Network",
                ja: "ネットワーク"
            },
            "volume": {
                ro: "Volum",
                en: "Volume",
                ja: "音量"
            },
            "mute": {
                ro: "Fără sunet",
                en: "Mute",
                ja: "ミュート"
            },
            "brightness": {
                ro: "Luminozitate",
                en: "Brightness",
                ja: "明るさ"
            },
            "notifications": {
                ro: "Notificări",
                en: "Notifications",
                ja: "通知"
            },
            "notification": {
                ro: "Notificare",
                en: "Notification",
                ja: "通知"
            },
            "controlCenter": {
                ro: "Centru de control",
                en: "Control center",
                ja: "コントロールセンター"
            },
            "close": {
                ro: "Închide",
                en: "Close",
                ja: "閉じる"
            },
            "dismiss": {
                ro: "Închide",
                en: "Dismiss",
                ja: "閉じる"
            },
            "now": {
                ro: "acum",
                en: "now",
                ja: "今"
            },
            "urgent": {
                ro: "Urgent",
                en: "Urgent",
                ja: "緊急"
            },
            "on": {
                ro: "Pornit",
                en: "On",
                ja: "オン"
            },
            "off": {
                ro: "Oprit",
                en: "Off",
                ja: "オフ"
            },
            "confirm": {
                ro: "Sigur?",
                en: "Sure?",
                ja: "実行する？"
            },
            "apply": {
                ro: "Aplică",
                en: "Apply",
                ja: "適用"
            },
            "cancel": {
                ro: "Renunță",
                en: "Cancel",
                ja: "キャンセル"
            },
            "arrange": {
                ro: "Aranjează",
                en: "Arrange",
                ja: "配置"
            },
            "arrangeAvatar": {
                ro: "Aranjează avatarul",
                en: "Arrange the avatar",
                ja: "アバターを配置"
            },
            "arrangeBanner": {
                ro: "Aranjează bannerul",
                en: "Arrange the banner",
                ja: "バナーを配置"
            },
            "arrangeHint": {
                ro: "Trage poza ca s-o muți; rotița sau glisorul o măresc. Ce iese din chenar se vede estompat.",
                en: "Drag the picture to move it; the wheel or the slider enlarges it. What falls outside the frame shows dimmed.",
                ja: "ドラッグで移動、ホイールかスライダーで拡大。枠の外は暗く表示されます。"
            },
            "zoom": {
                ro: "Mărire",
                en: "Zoom",
                ja: "拡大"
            },
            "start": {
                ro: "Pornește",
                en: "Start",
                ja: "開始"
            },
            "loading": {
                ro: "Se încarcă",
                en: "Loading",
                ja: "読み込み中"
            },
            "warm": {
                ro: "Cald",
                en: "Warm",
                ja: "高温"
            },
            "critical": {
                ro: "Critic",
                en: "Critical",
                ja: "危険"
            },
            "limit": {
                ro: "limită",
                en: "limit",
                ja: "上限"
            },

            // Control center
            "upFor": {
                ro: "activ de",
                en: "up",
                ja: "稼働"
            },
            "settings": {
                ro: "Setări",
                en: "Settings",
                ja: "設定"
            },
            "lock": {
                ro: "Blochează",
                en: "Lock",
                ja: "ロック"
            },
            "power": {
                ro: "Alimentare",
                en: "Power",
                ja: "電源"
            },
            "shutdown": {
                ro: "Oprire",
                en: "Shut down",
                ja: "シャットダウン"
            },
            "reboot": {
                ro: "Repornire",
                en: "Restart",
                ja: "再起動"
            },
            "logout": {
                ro: "Deconectare",
                en: "Log out",
                ja: "ログアウト"
            },
            "nothingPlaying": {
                ro: "Nu rulează nimic",
                en: "Nothing playing",
                ja: "再生していません"
            },
            "previous": {
                ro: "Piesa anterioară",
                en: "Previous track",
                ja: "前の曲"
            },
            "next": {
                ro: "Piesa următoare",
                en: "Next track",
                ja: "次の曲"
            },
            "play": {
                ro: "Redă",
                en: "Play",
                ja: "再生"
            },
            "pause": {
                ro: "Pauză",
                en: "Pause",
                ja: "一時停止"
            },
            "wifi": {
                ro: "Wi-Fi",
                en: "Wi-Fi",
                ja: "Wi-Fi"
            },
            "bluetooth": {
                ro: "Bluetooth",
                en: "Bluetooth",
                ja: "Bluetooth"
            },
            "dnd": {
                ro: "Nu deranja",
                en: "Do not disturb",
                ja: "おやすみモード"
            },
            "nightLight": {
                ro: "Lumină caldă",
                en: "Night light",
                ja: "夜間モード"
            },
            "gameMode": {
                ro: "Mod joc",
                en: "Game mode",
                ja: "ゲームモード"
            },
            "microphone": {
                ro: "Microfon",
                en: "Microphone",
                ja: "マイク"
            },
            "clearAll": {
                ro: "Șterge tot",
                en: "Clear all",
                ja: "すべて消去"
            },

            // Media and equalizer
            "nowPlaying": {
                ro: "Redare",
                en: "Now playing",
                ja: "再生中"
            },
            "equalizer": {
                ro: "Egalizator",
                en: "Equalizer",
                ja: "イコライザー"
            },
            "band": {
                ro: "Banda",
                en: "Band",
                ja: "バンド"
            },
            "eqFailed": {
                ro: "Egalizatorul nu a pornit. E nevoie de PipeWire cu modulul filter-chain și de pactl.",
                en: "The equalizer could not start. It needs PipeWire's filter-chain module and pactl.",
                ja: "イコライザーを起動できませんでした。PipeWire の filter-chain と pactl が必要です。"
            },
            "eq_flat": {
                ro: "Plat",
                en: "Flat",
                ja: "フラット"
            },
            "eq_bass": {
                ro: "Bas",
                en: "Bass",
                ja: "低音"
            },
            "eq_treble": {
                ro: "Înalte",
                en: "Treble",
                ja: "高音"
            },
            "eq_vocal": {
                ro: "Voce",
                en: "Vocal",
                ja: "ボーカル"
            },
            "eq_pop": {
                ro: "Pop",
                en: "Pop",
                ja: "ポップ"
            },
            "eq_rock": {
                ro: "Rock",
                en: "Rock",
                ja: "ロック"
            },
            "eq_jazz": {
                ro: "Jazz",
                en: "Jazz",
                ja: "ジャズ"
            },
            "eq_classic": {
                ro: "Clasic",
                en: "Classical",
                ja: "クラシック"
            },

            // Network
            "connected": {
                ro: "Conectat",
                en: "Connected",
                ja: "接続済み"
            },
            "disconnected": {
                ro: "Deconectat",
                en: "Disconnected",
                ja: "未接続"
            },
            "type": {
                ro: "Tip",
                en: "Type",
                ja: "種類"
            },
            "interface": {
                ro: "Interfață",
                en: "Interface",
                ja: "インターフェース"
            },
            "address": {
                ro: "Adresă IP",
                en: "IP address",
                ja: "IP アドレス"
            },
            "linkSpeed": {
                ro: "Viteza legăturii",
                en: "Link speed",
                ja: "リンク速度"
            },
            "signal": {
                ro: "Semnal",
                en: "Signal",
                ja: "信号強度"
            },
            "traffic": {
                ro: "Trafic acum",
                en: "Traffic now",
                ja: "現在の通信量"
            },
            "speedTest": {
                ro: "Test de viteză",
                en: "Speed test",
                ja: "速度テスト"
            },
            "test_ping": {
                ro: "Ping",
                en: "Ping",
                ja: "Ping"
            },
            "test_down": {
                ro: "Descărcare",
                en: "Download",
                ja: "ダウンロード"
            },
            "test_up": {
                ro: "Încărcare",
                en: "Upload",
                ja: "アップロード"
            },
            "test_done": {
                ro: "Gata",
                en: "Done",
                ja: "完了"
            },
            "test_error": {
                ro: "Eroare",
                en: "Error",
                ja: "エラー"
            },
            "ping": {
                ro: "Ping",
                en: "Ping",
                ja: "Ping"
            },
            "download": {
                ro: "Descărcare",
                en: "Download",
                ja: "ダウンロード"
            },
            "upload": {
                ro: "Încărcare",
                en: "Upload",
                ja: "アップロード"
            },
            "testFailed": {
                ro: "Testul nu a reușit. Verifică conexiunea.",
                en: "The test failed. Check the connection.",
                ja: "テストに失敗しました。接続を確認してください。"
            },
            "dns": {
                ro: "Server DNS",
                en: "DNS server",
                ja: "DNS サーバー"
            },
            "custom": {
                ro: "Altul",
                en: "Custom",
                ja: "カスタム"
            },
            "fromRouter": {
                ro: "De la router (DHCP)",
                en: "From the router (DHCP)",
                ja: "ルーターから (DHCP)"
            },
            "networkSettings": {
                ro: "Setări de rețea",
                en: "Network settings",
                ja: "ネットワーク設定"
            },

            // Thermals, storage, GPU
            "thermals": {
                ro: "Temperaturi",
                en: "Temperatures",
                ja: "温度"
            },
            "cpuLoad": {
                ro: "Încărcare procesor",
                en: "Processor load",
                ja: "CPU 使用率"
            },
            "noSensors": {
                ro: "Nu găsesc senzori. Instalează lm_sensors și rulează sensors-detect.",
                en: "No sensors found. Install lm_sensors and run sensors-detect.",
                ja: "センサーが見つかりません。lm_sensors をインストールして sensors-detect を実行してください。"
            },
            "barSensor": {
                ro: "Senzor în bară",
                en: "Sensor in the bar",
                ja: "バーに表示するセンサー"
            },
            "storage": {
                ro: "Stocare",
                en: "Storage",
                ja: "ストレージ"
            },
            "drives": {
                ro: "unități",
                en: "drives",
                ja: "台"
            },
            "swap": {
                ro: "Swap",
                en: "Swap",
                ja: "スワップ"
            },
            "systemDrive": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "used": {
                ro: "Folosit",
                en: "Used",
                ja: "使用"
            },
            "free": {
                ro: "Liber",
                en: "Free",
                ja: "空き"
            },
            "total": {
                ro: "Total",
                en: "Total",
                ja: "合計"
            },
            "notMounted": {
                ro: "Nemontat",
                en: "Not mounted",
                ja: "未マウント"
            },
            "gpuTitle": {
                ro: "Placă video",
                en: "Graphics card",
                ja: "グラフィックス"
            },
            "noGpu": {
                ro: "Nu am găsit o placă video NVIDIA sau AMD",
                en: "No NVIDIA or AMD graphics card found",
                ja: "NVIDIA / AMD の GPU が見つかりません"
            },
            "load": {
                ro: "Încărcare",
                en: "Load",
                ja: "使用率"
            },
            "vram": {
                ro: "Memorie video",
                en: "Video memory",
                ja: "ビデオメモリ"
            },
            "clock": {
                ro: "Frecvență",
                en: "Clock",
                ja: "クロック"
            },
            "fanState": {
                ro: "Ventilator · stare",
                en: "Fan · state",
                ja: "ファン · 状態"
            },
            "driver": {
                ro: "Driver",
                en: "Driver",
                ja: "ドライバー"
            },
            "openBtop": {
                ro: "Deschide btop",
                en: "Open btop",
                ja: "btop を開く"
            },

            // Calendar and weather
            "previousMonth": {
                ro: "Luna trecută",
                en: "Previous month",
                ja: "前の月"
            },
            "nextMonth": {
                ro: "Luna viitoare",
                en: "Next month",
                ja: "次の月"
            },
            "today": {
                ro: "Azi",
                en: "Today",
                ja: "今日"
            },
            "wind": {
                ro: "Vânt",
                en: "Wind",
                ja: "風"
            },
            "humidity": {
                ro: "Umiditate",
                en: "Humidity",
                ja: "湿度"
            },
            "rain": {
                ro: "Ploaie",
                en: "Rain",
                ja: "降水確率"
            },
            "feels": {
                ro: "Resimțit",
                en: "Feels like",
                ja: "体感"
            },
            "nextHours": {
                ro: "Următoarele ore",
                en: "Next hours",
                ja: "今後の天気"
            },
            "weatherOffline": {
                ro: "Vremea nu e disponibilă acum",
                en: "Weather is unavailable right now",
                ja: "現在天気を取得できません"
            },
            "w_clear": {
                ro: "Senin",
                en: "Clear",
                ja: "晴れ"
            },
            "w_partly": {
                ro: "Parțial noros",
                en: "Partly cloudy",
                ja: "晴れ時々曇り"
            },
            "w_cloudy": {
                ro: "Înnorat",
                en: "Cloudy",
                ja: "曇り"
            },
            "w_fog": {
                ro: "Ceață",
                en: "Fog",
                ja: "霧"
            },
            "w_drizzle": {
                ro: "Burniță",
                en: "Drizzle",
                ja: "霧雨"
            },
            "w_rain": {
                ro: "Ploaie",
                en: "Rain",
                ja: "雨"
            },
            "w_snow": {
                ro: "Ninsoare",
                en: "Snow",
                ja: "雪"
            },
            "w_storm": {
                ro: "Furtună",
                en: "Storm",
                ja: "雷雨"
            },

            // Settings window
            "appliesNow": {
                ro: "Modificările se aplică imediat",
                en: "Changes apply right away",
                ja: "変更はすぐに反映されます"
            },
            "done": {
                ro: "Gata",
                en: "Done",
                ja: "完了"
            },
            "tab_appearance": {
                ro: "Aspect",
                en: "Appearance",
                ja: "外観"
            },
            "tab_bar": {
                ro: "Bară",
                en: "Bar",
                ja: "バー"
            },
            "tab_sound": {
                ro: "Sunet",
                en: "Sound",
                ja: "サウンド"
            },
            "tab_language": {
                ro: "Limbă",
                en: "Language",
                ja: "言語"
            },
            "tab_motion": {
                ro: "Animații",
                en: "Motion",
                ja: "アニメーション"
            },
            "tab_weather": {
                ro: "Vreme",
                en: "Weather",
                ja: "天気"
            },
            "tab_system": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "appearanceDesc": {
                ro: "Cât de mult se vede wallpaper-ul prin sticlă și cât de mată e gheața",
                en: "How much of the wallpaper shows through the glass, and how frosted it is",
                ja: "ガラス越しの壁紙の見え方と、すりガラスの強さ"
            },
            "transparency": {
                ro: "Transparență",
                en: "Transparency",
                ja: "透明度"
            },
            "transparencyDesc": {
                ro: "0% e opac, 100% e sticlă clară",
                en: "0% is solid, 100% is clear glass",
                ja: "0% は不透明、100% は透明なガラス"
            },
            "blur": {
                ro: "Blur",
                en: "Blur",
                ja: "ぼかし"
            },
            "blurDesc": {
                ro: "Cât de tare se estompează ce e în spate",
                en: "How soft everything behind the glass gets",
                ja: "背後のぼかしの強さ"
            },
            "frost": {
                ro: "Frost",
                en: "Frost",
                ja: "フロスト"
            },
            "frostDesc": {
                ro: "Granulație fină, ca gheața mată",
                en: "Fine grain, like frosted ice",
                ja: "すりガラスのような細かい粒子"
            },
            "accent": {
                ro: "Accent",
                en: "Accent",
                ja: "アクセント"
            },
            "accentDesc": {
                ro: "Culoarea selecției și a undei",
                en: "Color of the selection and the wave",
                ja: "選択と波形の色"
            },
            "acc_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "acc_wallpaper": {
                ro: "Din wallpaper",
                en: "From wallpaper",
                ja: "壁紙から"
            },
            "acc_aurora": {
                ro: "Aurora",
                en: "Aurora",
                ja: "オーロラ"
            },
            "acc_amethyst": {
                ro: "Ametist",
                en: "Amethyst",
                ja: "アメジスト"
            },
            "acc_ember": {
                ro: "Jar",
                en: "Ember",
                ja: "残り火"
            },
            "acc_custom": {
                ro: "Personalizat",
                en: "Custom",
                ja: "カスタム"
            },
            "accentCustom": {
                ro: "Culoarea ta",
                en: "Your colour",
                ja: "あなたの色"
            },
            "accentCustomDesc": {
                ro: "Alege nuanța pe bandă sau scrie un cod hex",
                en: "Pick a hue on the strip or type a hex code",
                ja: "帯で色相を選ぶか16進コードを入力"
            },
            "hyprBlur": {
                ro: "Reglează blur-ul în Hyprland",
                en: "Set Hyprland's blur",
                ja: "Hyprland のぼかしを調整"
            },
            "blurRyokuDesc": {
                ro: "Blur-ul din spatele sticlei îl setează Ryoku, la Window Manager",
                en: "Ryoku sets the blur behind the glass, under Window Manager",
                ja: "ガラスの背後のぼかしは Ryoku の Window Manager で設定します"
            },
            "openInRyoku": {
                ro: "Deschide în Ryoku",
                en: "Open in Ryoku",
                ja: "Ryoku で開く"
            },
            "hyprBlurDesc": {
                ro: "Slider-ul de blur schimbă și blur-ul ferestrelor până la următorul reload",
                en: "The blur slider also changes window blur until the next reload",
                ja: "ぼかしのスライダーで、次のリロードまでウィンドウのぼかしも変わります"
            },
            "wallpaper": {
                ro: "Wallpaper",
                en: "Wallpaper",
                ja: "壁紙"
            },
            "wallpaperDesc": {
                ro: "Opțional: imaginea din care se ia accentul. Gol înseamnă detectare automată",
                en: "Optional: the image the accent comes from. Empty means detect it",
                ja: "任意: アクセントの元になる画像。空欄なら自動検出"
            },
            "barDesc": {
                ro: "Forma barei de sus și ce cifre arată",
                en: "The top bar's shape and which figures it shows",
                ja: "上部バーの形と表示する数値"
            },
            "barStyle": {
                ro: "Stil",
                en: "Style",
                ja: "スタイル"
            },
            "barStyleDesc": {
                ro: "O linie de rezonanță, banda Terminal sau cioburi de cristal",
                en: "A resonance line, the Terminal band or crystal shards",
                ja: "共鳴の線、ターミナル帯、または氷晶の欠片"
            },
            "styleLine": {
                ro: "Linie",
                en: "Line",
                ja: "線"
            },
            "styleBand": {
                ro: "Bandă",
                en: "Band",
                ja: "帯"
            },
            "styleShards": {
                ro: "Cioburi",
                en: "Shards",
                ja: "欠片"
            },
            "terminal": {
                ro: "Terminal",
                en: "Terminal",
                ja: "ターミナル"
            },
            "shortcuts": {
                ro: "Scurtături",
                en: "Shortcuts",
                ja: "ショートカット"
            },
            "uptime": {
                ro: "Activ de",
                en: "Up for",
                ja: "稼働時間"
            },
            "kernel": {
                ro: "Kernel",
                en: "Kernel",
                ja: "カーネル"
            },
            "system": {
                ro: "Sistem",
                en: "System",
                ja: "システム"
            },
            "host": {
                ro: "Calculator",
                en: "Host",
                ja: "ホスト"
            },
            "noBio": {
                ro: "Încă nu ai scris nimic despre tine",
                en: "No signature yet",
                ja: "まだ署名がありません"
            },
            "files": {
                ro: "Fișiere",
                en: "Files",
                ja: "ファイル"
            },
            "music": {
                ro: "Muzică",
                en: "Music",
                ja: "音楽"
            },
            "defaultTag": {
                ro: "Rezonator",
                en: "Resonator",
                ja: "共鳴者"
            },
            "defaultRibbon": {
                ro: "Gheață",
                en: "Frost",
                ja: "霜"
            },
            "idLabel": {
                ro: "ID",
                en: "ID",
                ja: "ID"
            },
            "tab_identity": {
                ro: "Identitate",
                en: "Identity",
                ja: "プロフィール"
            },
            "identityDesc": {
                ro: "Cine apare în meniul Terminal: portret, banner, nume și etichete",
                en: "Who the Terminal menu shows: portrait, banner, name and tags",
                ja: "ターミナルに表示される肖像、バナー、名前、タグ"
            },
            "secSurface": {
                ro: "Suprafață",
                en: "Surface",
                ja: "表面"
            },
            "secColor": {
                ro: "Culoare",
                en: "Colour",
                ja: "色"
            },
            "secType": {
                ro: "Text",
                en: "Type",
                ja: "文字"
            },
            "secForm": {
                ro: "Formă",
                en: "Form",
                ja: "形"
            },
            "secFigures": {
                ro: "Cifre",
                en: "Figures",
                ja: "数値"
            },
            "secClock": {
                ro: "Ceas și spații",
                en: "Clock and workspaces",
                ja: "時計とワークスペース"
            },
            "secReaction": {
                ro: "Reacție la sunet",
                en: "Sound reaction",
                ja: "音への反応"
            },
            "secEq": {
                ro: "Egalizator",
                en: "Equalizer",
                ja: "イコライザー"
            },
            "secMotion": {
                ro: "Mișcare",
                en: "Motion",
                ja: "動き"
            },
            "secSmooth": {
                ro: "Fluiditate",
                en: "Smoothness",
                ja: "滑らかさ"
            },
            "secPlace": {
                ro: "Locație",
                en: "Place",
                ja: "場所"
            },
            "secNotifs": {
                ro: "Notificări",
                en: "Notifications",
                ja: "通知"
            },
            "secPresets": {
                ro: "Preseturi",
                en: "Presets",
                ja: "プリセット"
            },
            "secProfile": {
                ro: "Profil",
                en: "Profile",
                ja: "プロフィール"
            },
            "secTags": {
                ro: "Etichete",
                en: "Tags",
                ja: "タグ"
            },
            "secAbout": {
                ro: "Despre",
                en: "About",
                ja: "紹介"
            },
            "styleLineDesc": {
                ro: "O linie fină cu stele, ceasul ca emblemă",
                en: "A hairline with stars, the clock as an emblem",
                ja: "星の並ぶ細い線、時計は紋章"
            },
            "styleBandDesc": {
                ro: "Banda din Terminal, cu taburi și capsule",
                en: "The Terminal band, with tabs and pills",
                ja: "タブとカプセルのターミナル帯"
            },
            "styleShardsDesc": {
                ro: "Cioburi de gheață cu fațete și sclipiri",
                en: "Ice shards with facets and glints",
                ja: "面と煌めきのある氷の欠片"
            },
            "ambientFps": {
                ro: "Cadre ambientale",
                en: "Ambient frames",
                ja: "アンビエントのフレーム"
            },
            "ambientFpsDesc": {
                ro: "Câte cadre pe secundă desenează praful de stele; mai puține cruță procesorul",
                en: "How many frames per second the stardust draws; fewer spare the CPU",
                ja: "星屑の毎秒フレーム数。少ないほど軽い"
            },
            "profileName": {
                ro: "Nume",
                en: "Name",
                ja: "名前"
            },
            "profileNameDesc": {
                ro: "Gol înseamnă numele contului",
                en: "Empty means the account name",
                ja: "空欄ならアカウント名"
            },
            "avatar": {
                ro: "Avatar",
                en: "Avatar",
                ja: "アバター"
            },
            "avatarDesc": {
                ro: "O imagine pătrată, și GIF; gol înseamnă ~/.face",
                en: "A square image, a GIF too; empty means ~/.face",
                ja: "正方形の画像（GIF可）。空欄なら ~/.face"
            },
            "banner": {
                ro: "Banner",
                en: "Banner",
                ja: "バナー"
            },
            "bannerDesc": {
                ro: "Imaginea din arcul portretului, și GIF; gol înseamnă un cer de stele",
                en: "The picture in the portrait arch, a GIF too; empty means a starry sky",
                ja: "肖像のアーチの画像（GIF可）。空欄なら星空"
            },
            "generated": {
                ro: "cer de stele",
                en: "starry sky",
                ja: "星空"
            },
            "profileId": {
                ro: "ID",
                en: "ID",
                ja: "ID"
            },
            "profileIdDesc": {
                ro: "Orice text; gol înseamnă un număr derivat din calculator",
                en: "Any text; empty means a number derived from this computer",
                ja: "任意の文字列。空欄ならこのPCから生成"
            },
            "titleTag": {
                ro: "Eticheta de titlu",
                en: "Title tag",
                ja: "称号タグ"
            },
            "titleTagDesc": {
                ro: "Capsula colorată de lângă nume; alege-i și tonul mai jos",
                en: "The coloured capsule by the name; pick its tone below",
                ja: "名前の横のカプセル。色は下で選択"
            },
            "ribbon": {
                ro: "Panglică",
                en: "Ribbon",
                ja: "リボン"
            },
            "ribbonDesc": {
                ro: "Textul de pe panglica de sub portret",
                en: "The text on the ribbon under the portrait",
                ja: "肖像の下のリボンの文字"
            },
            "bio": {
                ro: "Bio",
                en: "Bio",
                ja: "署名"
            },
            "bioDesc": {
                ro: "Un rând despre tine, de exemplu Discord-ul",
                en: "A line about you, your Discord for example",
                ja: "自己紹介の一行（例: Discord）"
            },
            "profileRows": {
                ro: "Rânduri de profil",
                en: "Profile rows",
                ja: "プロフィールの行"
            },
            "rowLabel": {
                ro: "Etichetă",
                en: "Label",
                ja: "ラベル"
            },
            "icon": {
                ro: "Iconiță",
                en: "Icon",
                ja: "アイコン"
            },
            "choose": {
                ro: "Alege…",
                en: "Choose…",
                ja: "選択…"
            },
            "tone_ice": {
                ro: "Gheață",
                en: "Ice",
                ja: "氷"
            },
            "tone_amethyst": {
                ro: "Ametist",
                en: "Amethyst",
                ja: "紫晶"
            },
            "tone_gold": {
                ro: "Aur",
                en: "Gold",
                ja: "金"
            },
            "tone_ember": {
                ro: "Jar",
                en: "Ember",
                ja: "熾火"
            },
            "tone_storm": {
                ro: "Furtună",
                en: "Storm",
                ja: "嵐"
            },
            "tone_jade": {
                ro: "Jad",
                en: "Jade",
                ja: "翡翠"
            },
            "inBar": {
                ro: "În bară",
                en: "In the bar",
                ja: "バーの表示"
            },
            "inBarDesc": {
                ro: "Cifrele de utilizare de lângă ceas",
                en: "The usage figures next to the clock",
                ja: "時計の横の使用状況"
            },
            "tempSensor": {
                ro: "Senzor de temperatură",
                en: "Temperature sensor",
                ja: "温度センサー"
            },
            "tempSensorDesc": {
                ro: "Ce temperatură apare în bară",
                en: "Which temperature the bar shows",
                ja: "バーに表示する温度"
            },
            "clockFormat": {
                ro: "Ceas",
                en: "Clock",
                ja: "時計"
            },
            "clockFormatDesc": {
                ro: "Format de 24 sau de 12 ore",
                en: "24 or 12 hour format",
                ja: "24 時間制または 12 時間制"
            },
            "seconds": {
                ro: "Secunde",
                en: "Seconds",
                ja: "秒"
            },
            "secondsDesc": {
                ro: "Arată secundele în ceasul din bară",
                en: "Show seconds in the bar's clock",
                ja: "バーの時計に秒を表示"
            },
            "soundDesc": {
                ro: "Ce se mișcă pe bară când cântă muzica și cum sună ea",
                en: "What moves on the bar while music plays, and how it sounds",
                ja: "音楽に合わせてバーで動くものと、音の調整"
            },
            "reaction": {
                ro: "Reacție la muzică",
                en: "Music reaction",
                ja: "音楽への反応"
            },
            "reactionDesc": {
                ro: "Unda-semnătură, praf de stele sau nimic",
                en: "Signature wave, stardust or nothing",
                ja: "シグネチャー波形、星屑、またはなし"
            },
            "noCava": {
                ro: "Instalează cava ca să reacționeze la sunet",
                en: "Install cava to react to sound",
                ja: "音に反応させるには cava をインストールしてください"
            },
            "wave": {
                ro: "Undă",
                en: "Wave",
                ja: "波形"
            },
            "dust": {
                ro: "Praf de stele",
                en: "Stardust",
                ja: "星屑"
            },
            "sensitivity": {
                ro: "Sensibilitate",
                en: "Sensitivity",
                ja: "感度"
            },
            "sensitivityDesc": {
                ro: "Cât de tare răspunde la volum",
                en: "How strongly it follows the volume",
                ja: "音量への反応の強さ"
            },
            "smoothing": {
                ro: "Netezire",
                en: "Smoothing",
                ja: "スムージング"
            },
            "smoothingDesc": {
                ro: "Mai mare înseamnă coborâre mai lentă",
                en: "Higher means a slower fall",
                ja: "高いほどゆっくり下がる"
            },
            "equalizerDesc": {
                ro: "10 benzi, prin PipeWire. Reglajele sunt în panoul Sunet, la Egalizator",
                en: "10 bands through PipeWire. The sliders are in the Sound panel, under Equalizer",
                ja: "PipeWire による 10 バンド。調整はサウンドパネルのイコライザーで"
            },
            "languageDesc": {
                ro: "Limba interfeței și formatele de dată",
                en: "Interface language and date formats",
                ja: "表示言語と日付の形式"
            },
            "interfaceLanguage": {
                ro: "Limba interfeței",
                en: "Interface language",
                ja: "表示言語"
            },
            "interfaceLanguageDesc": {
                ro: "Se schimbă imediat, peste tot",
                en: "Changes everywhere right away",
                ja: "すぐに全体へ反映"
            },
            "motionDesc": {
                ro: "Viteza animațiilor și intrarea panourilor",
                en: "Animation speed and how panels enter",
                ja: "アニメーションの速度とパネルの登場"
            },
            "speed": {
                ro: "Viteză",
                en: "Speed",
                ja: "速度"
            },
            "speedDesc": {
                ro: "100% e ritmul implicit",
                en: "100% is the default pace",
                ja: "100% が標準"
            },
            "openingStar": {
                ro: "Steaua de deschidere",
                en: "Opening star",
                ja: "開くときの星"
            },
            "openingStarDesc": {
                ro: "O stea înflorește înainte să apară setările",
                en: "A star blooms before the settings appear",
                ja: "設定が表示される前に星が咲く"
            },
            "animations": {
                ro: "Animații",
                en: "Animations",
                ja: "アニメーション"
            },
            "animationsDesc": {
                ro: "Oprit înseamnă fără nicio mișcare",
                en: "Off means no motion at all",
                ja: "オフにするとすべての動きを止めます"
            },
            "weatherDesc": {
                ro: "Locul pentru vreme și unitățile de măsură",
                en: "Where the weather is for, and its units",
                ja: "天気の地域と単位"
            },
            "city": {
                ro: "Oraș",
                en: "City",
                ja: "都市"
            },
            "search": {
                ro: "Caută",
                en: "Search",
                ja: "検索"
            },
            "units": {
                ro: "Unități",
                en: "Units",
                ja: "単位"
            },
            "unitsDesc": {
                ro: "Celsius sau Fahrenheit",
                en: "Celsius or Fahrenheit",
                ja: "摂氏または華氏"
            },
            "systemDesc": {
                ro: "Notificări și preseturi salvate ca fișiere",
                en: "Notifications and presets saved as files",
                ja: "通知とファイルとして保存するプリセット"
            },
            "notifDaemon": {
                ro: "Primește notificările",
                en: "Receive notifications",
                ja: "通知を受け取る"
            },
            "notifDaemonDesc": {
                ro: "Oprește dacă alt program (mako, dunst, alt shell) le primește deja",
                en: "Turn off if another program (mako, dunst, another shell) already does",
                ja: "mako や dunst など別のプログラムが受け取る場合はオフに"
            },
            "dndDesc": {
                ro: "Fără popup-uri, doar cele urgente",
                en: "No popups except urgent ones",
                ja: "緊急のもの以外はポップアップしません"
            },
            "exportPreset": {
                ro: "Exportă presetul",
                en: "Export preset",
                ja: "プリセットを書き出す"
            },
            "export": {
                ro: "Exportă",
                en: "Export",
                ja: "書き出す"
            },
            "importPreset": {
                ro: "Importă un preset",
                en: "Import a preset",
                ja: "プリセットを読み込む"
            },
            "importPresetDesc": {
                ro: "Un fișier .json exportat înainte",
                en: "A .json file exported earlier",
                ja: "以前に書き出した .json ファイル"
            },
            "import": {
                ro: "Importă",
                en: "Import",
                ja: "読み込む"
            },
            "resetAll": {
                ro: "Resetează tot",
                en: "Reset everything",
                ja: "すべてリセット"
            },
            "resetAllDesc": {
                ro: "Revine la valorile implicite",
                en: "Back to the defaults",
                ja: "初期値に戻す"
            },
            "mode_stardust": {
                ro: "Praf de stele",
                en: "Stardust",
                ja: "星屑"
            },
            "mode_wave": {
                ro: "Undă-semnătură",
                en: "Signature wave",
                ja: "シグネチャー波形"
            },
            "mode_constellation": {
                ro: "Constelație",
                en: "Constellation",
                ja: "星座"
            },
            "mode_rings": {
                ro: "Inele",
                en: "Rings",
                ja: "波紋"
            },
            "mode_rays": {
                ro: "Raze de lumină",
                en: "Light rays",
                ja: "光の筋"
            },
            "mode_crystals": {
                ro: "Cristale",
                en: "Crystals",
                ja: "結晶"
            },
            "mode_spectrum": {
                ro: "Spectru",
                en: "Spectrum",
                ja: "スペクトラム"
            },
            "mode_off": {
                ro: "Oprit",
                en: "Off",
                ja: "オフ"
            },
            "ambience": {
                ro: "Viață în repaus",
                en: "Life at rest",
                ja: "静止時の動き"
            },
            "ambienceDesc": {
                ro: "Cât se mișcă stelele și praful când nu cântă nimic",
                en: "How much the stars and dust move when nothing plays",
                ja: "音楽がないときの星と星屑の動き"
            },
            "lightSweep": {
                ro: "Rază prin sticlă",
                en: "Light through the glass",
                ja: "ガラスを横切る光"
            },
            "lightSweepDesc": {
                ro: "Din când în când o rază de lumină trece prin cristale",
                en: "Now and then a ray of light crosses the crystals",
                ja: "ときどき光が結晶を横切ります"
            },
            "font": {
                ro: "Font",
                en: "Font",
                ja: "フォント"
            },
            "fontDesc": {
                ro: "Orice font instalat. Gol înseamnă Noto Sans",
                en: "Any installed font. Empty means Noto Sans",
                ja: "インストール済みの任意のフォント。空欄なら Noto Sans"
            },
            "wsNumbers": {
                ro: "Numere sub stele",
                en: "Numbers under the stars",
                ja: "星の下に番号"
            },
            "wsNumbersDesc": {
                ro: "Numărul fiecărui spațiu de lucru sub steaua lui",
                en: "Each workspace number under its star",
                ja: "各ワークスペース番号を星の下に表示"
            },
            "reset": {
                ro: "Resetează",
                en: "Reset",
                ja: "リセット"
            },
            "position": {
                ro: "Poziția în melodie",
                en: "Position in the song",
                ja: "曲の再生位置"
            },
            "program": {
                ro: "Program",
                en: "Program",
                ja: "プログラム"
            },
            "programs": {
                ro: "Programe",
                en: "Programs",
                ja: "プログラム"
            },
            "output": {
                ro: "Ieșire",
                en: "Output",
                ja: "出力"
            },
            "input": {
                ro: "Intrare",
                en: "Input",
                ja: "入力"
            },
            "followDefault": {
                ro: "Implicit",
                en: "Default",
                ja: "既定"
            },
            "defaultDevice": {
                ro: "implicit",
                en: "default",
                ja: "既定"
            },
            "playsOn": {
                ro: "Cântă pe",
                en: "Plays on",
                ja: "出力先"
            },
            "noPrograms": {
                ro: "Niciun program nu redă sunet acum",
                en: "No program is playing sound right now",
                ja: "音を再生中のプログラムはありません"
            },
            "shuffle": {
                ro: "Amestecă",
                en: "Shuffle",
                ja: "シャッフル"
            },
            "repeat": {
                ro: "Repetă",
                en: "Repeat",
                ja: "リピート"
            },
            "sound": {
                ro: "Sunet",
                en: "Sound",
                ja: "サウンド"
            },
            "playback": {
                ro: "Redare",
                en: "Playback",
                ja: "再生"
            },
            "mixer": {
                ro: "Mixaj",
                en: "Mixer",
                ja: "ミキサー"
            },
            "toggles": {
                ro: "Comutatoare",
                en: "Toggles",
                ja: "切り替え"
            },
            "eqOnSystem": {
                ro: "Se aplică pe tot sistemul; din Mixaj poți scoate un program de sub el",
                en: "Applies to the whole system; take a program out of it from the Mixer",
                ja: "システム全体に適用。ミキサーで個別のプログラムを外せます"
            },
            "eqOffNote": {
                ro: "Oprit: sunetul trece neschimbat",
                en: "Off: sound passes through unchanged",
                ja: "オフ：音はそのまま出力されます"
            },
            "presets": {
                ro: "Presetări",
                en: "Presets",
                ja: "プリセット"
            },
            "players": {
                ro: "Playere",
                en: "Players",
                ja: "プレーヤー"
            },
            "nothingPlayingHint": {
                ro: "Pornește muzica într-un player și apare aici",
                en: "Start music in any player and it shows up here",
                ja: "プレーヤーで音楽を再生するとここに表示されます"
            },
            "mixerDesc": {
                ro: "Volumul fiecărui program și dispozitivul pe care cântă",
                en: "Each program's volume and the device it plays on",
                ja: "プログラムごとの音量と出力先"
            },
            "open": {
                ro: "Deschide",
                en: "Open",
                ja: "開く"
            },
            "bringToFront": {
                ro: "Adu fereastra în față",
                en: "Bring the window to the front",
                ja: "ウィンドウを前面に表示"
            },
            "pickArt": {
                ro: "Alege o imagine sau un GIF pentru program (click dreapta o șterge)",
                en: "Pick a picture or GIF for this program (right click removes it)",
                ja: "このプログラムの画像やGIFを選ぶ（右クリックで削除）"
            },
            "programArt": {
                ro: "Imaginile programelor",
                en: "Programs' pictures",
                ja: "プログラムの画像"
            },
            "programArtDesc": {
                ro: "În Mixaj, un click pe miniatura unui program fără poză îi alege o imagine sau un GIF",
                en: "In the Mixer, click the thumbnail of a program with no picture to give it a picture or GIF",
                ja: "ミキサーで画像のないプログラムのサムネイルをクリックすると画像やGIFを設定できます"
            },
            "clearAllArt": {
                ro: "Șterge-le",
                en: "Remove them",
                ja: "すべて削除"
            },
            "eq_shooter": {
                ro: "Shootere",
                en: "Shooters",
                ja: "シューター"
            },
            "eq_moba": {
                ro: "MOBA",
                en: "MOBA",
                ja: "MOBA"
            },
            "eq_rpg": {
                ro: "RPG / lume deschisă",
                en: "RPG / open world",
                ja: "RPG・オープンワールド"
            },
            "eq_racing": {
                ro: "Curse",
                en: "Racing",
                ja: "レース"
            },
            "eq_horror": {
                ro: "Horror",
                en: "Horror",
                ja: "ホラー"
            },
            "eq_fighting": {
                ro: "Luptă",
                en: "Fighting",
                ja: "格闘"
            },
            "eq_rhythm": {
                ro: "Ritm",
                en: "Rhythm",
                ja: "リズム"
            },
            "eq_mmo": {
                ro: "MMO",
                en: "MMO",
                ja: "MMO"
            },
            "eq_strategy": {
                ro: "Strategie",
                en: "Strategy",
                ja: "ストラテジー"
            },
            "eq_survival": {
                ro: "Supraviețuire",
                en: "Survival",
                ja: "サバイバル"
            },
            "eq_voice": {
                ro: "Voce / chat",
                en: "Voice / chat",
                ja: "ボイス・チャット"
            },
            "eq_custom": {
                ro: "Personalizat",
                en: "Custom",
                ja: "カスタム"
            },
            "presetsMusic": {
                ro: "Muzică",
                en: "Music",
                ja: "音楽"
            },
            "presetsGames": {
                ro: "Jocuri",
                en: "Games",
                ja: "ゲーム"
            },
            "resetCustom": {
                ro: "Resetează",
                en: "Reset",
                ja: "リセット"
            },
            "customHint": {
                ro: "Mută o bară și curba devine a ta",
                en: "Move a band and the curve becomes yours",
                ja: "バンドを動かすと自分のカーブになります"
            },
            "game": {
                ro: "Joc",
                en: "Game",
                ja: "ゲーム"
            },
            "nothingRunning": {
                ro: "Nimic nu rulează",
                en: "Nothing running",
                ja: "何も実行されていません"
            },
            "nothingRunningHint": {
                ro: "Pornește un joc sau muzica și apare aici",
                en: "Start a game or music and it shows here",
                ja: "ゲームか音楽を始めるとここに表示されます"
            },
            "unknownKind": {
                ro: "Tip necunoscut: alege-l mai jos",
                en: "Unknown kind: pick it below",
                ja: "種類不明：下で選んでください"
            },
            "gameKind": {
                ro: "Tip",
                en: "Kind",
                ja: "種類"
            },
            "recommended": {
                ro: "Recomandat",
                en: "Recommended",
                ja: "おすすめ"
            },
            "headroom": {
                ro: "Rezervă",
                en: "Headroom",
                ja: "ヘッドルーム"
            },
            "equalLoud": {
                ro: "tărie egală",
                en: "equal loudness",
                ja: "音量そろえ"
            },
            "eqSubBass": {
                ro: "sub-bas",
                en: "sub-bass",
                ja: "サブベース"
            },
            "eqAir": {
                ro: "aer",
                en: "air",
                ja: "エア"
            },
            "eqHarsh": {
                ro: "Peste +4 dB la 2–5 kHz, unde urechea e cea mai sensibilă: ai grijă la volum",
                en: "Over +4 dB at 2–5 kHz, where the ear is most sensitive: mind the volume",
                ja: "2–5 kHz が +4 dB を超えています。耳が最も敏感な帯域なので音量に注意"
            }
        })
}
