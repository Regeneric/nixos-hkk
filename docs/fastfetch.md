# Fastfetch 2.71.0

## 1. Plik konfiguracyjny

Plik: `~/.config/fastfetch/config.jsonc`

Home Manager: `programs.fastfetch.settings`

| Pole | Typ | Znaczenie |
|---|---|---|
| `$schema` | URI (string) | Schemat dla walidatora i autouzupełniania edytora. |
| `logo` | obiekt, string lub `null` | Logo i jego układ; string jest skrótem nazwy/ścieżki, `null` wyłącza logo. |
| `general` | obiekt | Ustawienia działania i detekcji. |
| `display` | obiekt | Sposób prezentacji danych. |
| `modules` | lista stringów i obiektów | Moduły wykonywane w podanej kolejności. |

Przykład JSONC:

```jsonc
{
  "$schema": "https://raw.githubusercontent.com/fastfetch-cli/fastfetch/2.71.0/doc/json_schema.json",
  "logo": { "type": "builtin", "source": "nixos" },
  "modules": ["title", "separator", "os", "kernel", "cpu", "memory"]
}
```

`bool`: `true` / `false`; `int`: liczba całkowita; `string`: tekst; `—`: brak wartości domyślnej w schemacie.

## 2. Logo

### 2.1. `logo.type`

| Wartość | Opis |
|---|---|
| `auto` | Automatyczny wybór; przy podanym źródle próbuje rozpoznać wbudowane logo, następnie plik. |
| `builtin` | Wbudowany logotyp ASCII. |
| `small` | Mniejsza wersja logotypu ASCII, jeśli istnieje. |
| `file` | Tekst z pliku z interpretacją oznaczeń kolorów. |
| `file-raw` | Tekst z pliku bez interpretacji kolorów Fastfetch. |
| `data` | Tekst bezpośrednio w `source`, z interpretacją kolorów. |
| `data-raw` | Tekst z `source` bez interpretacji kolorów. |
| `command-raw` | Wyświetla tekst uzyskany z polecenia. |
| `sixel` | Renderowanie obrazu protokołem Sixel. |
| `kitty` | Przesyła grafikę w protokole Kitty. |
| `kitty-direct` | Terminal sam odczytuje wskazany plik graficzny. |
| `kitty-icat` | Używa zewnętrznego `kitten icat`; potrzebny program `kitten`. |
| `iterm` | Renderowanie protokołem obrazów iTerm. |
| `chafa` | Zamienia obraz na kolorowe znaki terminalowe. |
| `raw` | Wysyła surowe dane graficzne. |
| `spin` | Obracany logotyp tekstowy; animacja przy `--watch`. |
| `none` | Nie wyświetla logo. |

Domyślnie: `auto`. Dostępność protokołów zależy od kompilacji i emulatora terminala.

### 2.2. `logo` — rozmiar i układ

| Opcja (w `logo`) | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `source` | string | automatycznie | Nazwa logo, ścieżka do pliku, tekst lub polecenie, zależnie od typu. |
| `width` | int ≥ 1 lub `null` | `null` | Szerokość w kolumnach terminala. |
| `height` | int ≥ 1 lub `null` | `null` | Wysokość w wierszach terminala. |
| `position` | `auto`, `left`, `right`, `top` | `left` | Położenie logo; `auto` może przenieść logo na górę w wąskim terminalu. |
| `padding.top` | int ≥ 0 | — | Odstęp nad logo. |
| `padding.bottom` | int ≥ 0 | — | Odstęp pod logo; działa przy `position = "top"`. |
| `padding.left` | int ≥ 0 | — | Odstęp z lewej. |
| `padding.right` | int ≥ 0 | — | Odstęp z prawej. |
| `printRemaining` | bool | `true` | Dorysowuje resztę logo, gdy jest wyższe od listy modułów. |
| `preserveAspectRatio` | bool | `false` | Zachowanie proporcji, opcja obsługiwana wyłącznie przez protokół iTerm. |
| `cache` | `true`, `false`, `"regen"` | `true` | Używa cache, omija cache lub wymusza ponowne renderowanie. |
| `animationFrame` | int | `1` | Numer klatki od 1; liczby ujemne od końca, `0` odtwarza animację w protokole Kitty. |
| `color."1"` … `color."9"` | kolor lub `null` | — | Nadpisuje dziewięć indeksów kolorów logo tekstowego. |

Proporcje obrazu 16:9 przy komórkach terminala o proporcjach 1:2: `width = 64`, `height = 18`.

### 2.3. Animacja `spin`

| Opcja | Wartości | Działanie |
|---|---|---|
| `spin.speed.perFrame` | liczba od −360 do 360 | Obrót w stopniach na klatkę; znak określa kierunek, 0 oznacza brak jawnej wartości. |
| `spin.speed.perRound` | liczba od −3600 do 3600 | Czas pełnego obrotu w sekundach; znak zmienia kierunek. |
| `spin.tilt` | liczba od −80 do 80 | Pochylenie wirtualnej kamery. |
| `spin.angle` | liczba od 0 do 360 | Początkowa faza obrotu; bez `--watch` widoczna jest ta klatka. |

### 2.4. `chafa`

| Opcja | Wartości | Działanie |
|---|---|---|
| `chafa.fgOnly` | bool | Używa jedynie kolorów pierwszego planu; domyślnie `false`. |
| `chafa.symbols` | string | Wybiera zestaw znaków użytych do aproksymacji obrazu. |
| `chafa.colorSpace` | `RGB`, `DIN99D` | Szybka przestrzeń RGB albo dokładniejsza percepcyjnie DIN99D. |
| `chafa.ditherMode` | `NONE`, `ORDERED`, `DIFFUSION` | Brak ditheringu, wzorzec uporządkowany lub dyfuzja błędu; istotne przy ograniczonych paletach. |
| `chafa.canvasMode` | patrz poniżej | Określa paletę renderowania. |

| `canvasMode` | Paleta |
|---|---|
| `TRUECOLOR` | 24-bit RGB. |
| `INDEXED_256` | 256 kolorów. |
| `INDEXED_240` | 240 kolorów, bez pierwszych 16 zależnych od terminala. |
| `INDEXED_16` | 16 kolorów ANSI. |
| `INDEXED_8` | 8 kolorów ANSI. |
| `INDEXED_16_8` | 16 kolorów tekstu i 8 kolorów tła. |
| `FGBG` | Domyślny kolor tekstu oraz tła. |
| `FGBG_BGFG` | Kolory domyślne oraz ich odwrócenie. |

## 3. General

| Opcja (w `general`) | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `thread` | bool | `true` | Osobne wątki dla zapytań HTTP. |
| `escapeBedrock` | bool | `true` | Wyjście z ograniczeń środowiska Bedrock Linux. |
| `playerName` | string | — | Wybiera odtwarzacz używany przez `media` i `player` (Linux). |
| `dsForceDrm` | `false`, `true`, `"sysfs-only"` | `false` | `false`: kolejno Wayland, X11 i DRM; `true`: libdrm, potem sysfs; `sysfs-only`: tylko `/sys/class/drm`. |
| `processingTimeout` | int w ms; `-1` bez limitu | `5000` | Maksymalny czas oczekiwania na procesy potomne. |
| `detectVersion` | bool | `true` | Włącza odczyt wersji programów; wyłączenie może przyspieszyć działanie. |
| `preload.lua` | string | — | Kod Lua wykonywany podczas wczytywania konfiguracji przed modułami. |

## 4. Display

### 4.1. Format globalny

| Opcja (w `display`) | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `stat` | bool lub int ≥ 1 (ms) | `false` | Pokazuje czas działania modułów; liczba filtruje krótkie pomiary. |
| `pipe` | bool | automatycznie | Wyłącza sekwencje sterujące dla wyjścia tekstowego. |
| `showErrors` | bool | `false` | Wyświetla błędy zamiast pomijać nieudane moduły. |
| `disableLinewrap` | bool | `true` | Wyłącza zawijanie wierszy na czas wykonywania. |
| `hideCursor` | bool | `true` według schematu | Chowa kursor podczas renderowania. |
| `separator` | string | `": "` | Znak/tekst między etykietą a wartością. |
| `brightColor` | bool | `true` | Wyróżnia jasnym kolorem etykiety, tytuł i ASCII. |
| `noBuffer` | bool | `false` | Wyłącza buforowanie stdout. |
| `constants` | lista stringów | — | Stałe do wykorzystania w formatach modułów. |
| `color` | kolor lub obiekt | — | Jeden kolor dla etykiet i tytułu albo indywidualne kolory. |
| `color.keys` | kolor | — | Kolor etykiet. |
| `color.title` | kolor | — | Kolor tytułu. |
| `color.output` | kolor | — | Kolor wartości. |
| `color.separator` | kolor | — | Kolor separatora. |

### 4.2. `display.key`

| Opcja | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `width` | int ≥ 0 | `0` | Wyrównanie etykiet do zadanej szerokości; 0 wyłącza wyrównanie. |
| `paddingLeft` | int ≥ 0 | `0` | Lewy margines etykiet. |
| `type` | patrz tabela | `string` | Tekst i/lub ikona. |
| `language` | `null`, `en`, `ar`, `cs`, `de`, `es`, `fi`, `fr`, `gl`, `he`, `id`, `it`, `ja`, `ko`, `pl`, `pt`, `ru`, `tr`, `uk`, `vi`, `zh_CN`, `zh_TW` | `en` | Język wbudowanych etykiet; `null` oznacza detekcję locale. |

| `type` | Przykład |
|---|---|
| `none` | `NixOS` |
| `string` | `OS: NixOS` |
| `icon` | `❄: NixOS` |
| `both` / `both-1` | `❄ OS: NixOS` |
| `both-0` | `❄OS: NixOS` |
| `both-2` | `❄  OS: NixOS` |
| `both-3` | `❄   OS: NixOS` |
| `both-4` | `❄    OS: NixOS` |

Ikony przykładowe; rzeczywiste glify wymagają kompatybilnego Nerd Font.

### 4.3. `display.size`

| Opcja | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `binaryPrefix` | `iec`, `si`, `jedec` | `iec` | IEC: 1024 B = 1 KiB; SI: 1000 B = 1 kB; JEDEC: 1024 B = 1 KB. |
| `maxPrefix` | `B`, `kB`, `MB`, `GB`, `TB`, `PB`, `EB`, `ZB`, `YB` | `YB` | Największy dozwolony prefiks. |
| `ndigits` | int 0–9 | `2` | Miejsca po przecinku. |
| `spaceBeforeUnit` | `default`, `always`, `never` | — | Odstęp przed jednostką, np. `32 GiB` / `32GiB`. |

### 4.4. `display.temp`

| Opcja | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `unit` | `C`, `F`, `K`, `D` | `D` | Celsjusz, Fahrenheit, Kelvin, domyślnie Celsjusz. |
| `ndigits` | int 0–9 | `1` | Dokładność temperatury. |
| `spaceBeforeUnit` | `default`, `always`, `never` | — | Odstęp przed jednostką. |
| `color.green` | kolor | `green` | Stan chłodny. |
| `color.yellow` | kolor | `light_yellow` | Stan podwyższonej temperatury. |
| `color.red` | kolor | `light_red` | Stan gorący. |

Progi temperatury są konfigurowane w poszczególnych modułach poprzez `temp.green` i `temp.yellow` (w °C), nie w globalnym `display.temp`.

### 4.5. `display.percent`

| Opcja | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `type` | maska 0–255 lub lista flag | `9` | Styl wartości procentowych. |
| `ndigits` | liczba 0–9 | `0` | Dokładność procentu. |
| `width` | int ≥ 0 | `0` | Szerokość pola liczbowego. |
| `spaceBeforeUnit` | `default`, `always`, `never` | — | Odstęp przed `%`. |
| `color.green` | kolor | `green` | Kolor stanu korzystnego. |
| `color.yellow` | kolor | `light_yellow` | Kolor stanu pośredniego. |
| `color.red` | kolor | `light_red` | Kolor stanu niekorzystnego. |

| Flaga | Bit | Działanie |
|---|---:|---|
| `num` | 1 | Pokazuje liczbę procentową. |
| `bar` | 2 | Pokazuje pasek. |
| `hide-others` | 4 | Ukrywa dodatkowe wartości, np. użyte/całkowite GiB. |
| `num-color` | 8 | Koloruje liczbę według progów. |
| `bar-monochrome` | 16 | Rysuje jednokolorowy pasek. |

Maski: `3` = liczba i pasek; `6` = sam pasek; `9` = kolorowana liczba; `18` = pasek jednokolorowy.

Przykład Nix: `percent.type = [ "bar" "num" "num-color" ];`.

### 4.6. `display.bar`

| Opcja | Wartości | Domyślnie | Działanie |
|---|---|---|---|
| `width` | int ≥ 1 | `10` | Liczba segmentów paska. |
| `char.elapsed` | string | `■` | Symbol wykorzystanej części. |
| `char.total` | string | `-` | Symbol pozostałej części. |
| `border` | obiekt lub `null` | — | Ramka; `null` usuwa ją. |
| `border.left` | string | `[ ` | Lewa ramka. |
| `border.right` | string | ` ]` | Prawa ramka. |
| `border.leftElapsed` | string | pusty | Lewy segment aktywny; używany z `rightElapsed`. |
| `border.rightElapsed` | string | pusty | Prawy segment aktywny. |
| `color` | obiekt lub `null` | — | Kolory paska; `null` wyłącza dedykowane kolorowanie. |
| `color.elapsed` | kolor, `auto` | `auto` | Kolor wypełnienia; `auto` wybiera go na podstawie progów. |
| `color.total` | kolor | `light_white` | Kolor pustej części. |
| `color.border` | kolor | `light_white` | Kolor ramki. |

### 4.7. Pozostałe grupy

| Opcja (w `display`) | Wartości | Działanie |
|---|---|---|
| `freq.ndigits` | 0–9 lub `null` | Dokładność częstotliwości; `null` wymusza całkowite MHz. |
| `freq.spaceBeforeUnit` | `default`, `always`, `never` | Odstęp przed MHz/GHz. |
| `duration.abbreviation` | bool | Krótkie jednostki czasu zamiast pełnych słów; domyślnie `false`. |
| `duration.spaceBeforeUnit` | `default`, `always`, `never` | Odstęp przed jednostkami czasu. |
| `fraction.ndigits` | 0–9 lub `null` | Dokładność ułamków; `null` dobiera ją automatycznie; domyślnie 2. |
| `fraction.trailingZeros` | `default`, `always`, `never`, `null` | Zachowanie zer końcowych; domyślnie `null`. |
| `common.ndigits` | int 0–9 | Wspólna dokładność dla grup formatujących. |
| `common.spaceBeforeUnit` | `default`, `always`, `never` | Wspólne ustawienie odstępu. |

`common`: ustawienia wspólne; późniejsze pola w JSONC mogą je nadpisać. Kolejność atrybutów Nix nie jest gwarantowana przy serializacji.

## 5. Kolory

| Format | Przykłady | Zastosowanie |
|---|---|---|
| ANSI nazwane | `black`, `red`, `green`, `yellow`, `blue`, `magenta`, `cyan`, `white`, `default` | Paleta terminala. |
| Jasne | `light_black`, `light_red`, `light_green`, `light_yellow`, `light_blue`, `light_magenta`, `light_cyan`, `light_white` | Jasna paleta ANSI. |
| RGB | `#89b4fa`, `#ffffff`, `#f00` | Dokładny kolor RGB. |
| Indeksowane | `@0` … `@255` | Paleta 256 kolorów. |
| Kod ANSI SGR | `35`, `38;5;220`, `38;2;255;0;0` | Bezpośrednie parametry SGR. |
| Odwołania | `keys`, `title`, `output`, `separator` | Kolory z globalnych ustawień. |
| `null` | `null` | Wyłącza domyślne kolorowanie w opcjach, które dopuszczają null. |

Modyfikatory można łączyć z kolorem, np. `bold_underline_cyan`.

| Prefiks | Efekt |
|---|---|
| `reset_` | Reset atrybutów. |
| `bold_` / `bright_` | Pogrubienie/intensywność. |
| `dim_` | Przyciemnienie. |
| `italic_` | Kursywa. |
| `underline_` | Podkreślenie. |
| `blink_` | Miganie (zależne od terminala). |
| `inverse_` | Odwrócenie tekstu i tła. |
| `hidden_` | Ukryty tekst. |
| `strike_` | Przekreślenie. |

## 6. Moduły

| Moduł | Dane |
|---|---|
| `battery` | Stan, pojemność i informacje o baterii. |
| `bios` | Firmware, producent, wersja, data. |
| `bluetooth` | Urządzenia Bluetooth. |
| `bluetoothradio` | Kontrolery i adaptery Bluetooth. |
| `board` | Płyta główna. |
| `bootmgr` | Bootloader, stan Secure Boot. |
| `break` | Pusty wiersz. |
| `brightness` | Jasność ekranów. |
| `btrfs` | Informacje o wolumenach Btrfs. |
| `camera` | Kamery. |
| `chassis` | Obudowa komputera. |
| `cpu` | Procesor, rdzenie, częstotliwość, temperatura. |
| `cpucache` | Pamięci podręczne procesora. |
| `cpuusage` | Bieżące wykorzystanie CPU. |
| `codec` | Wykryte sprzętowe kodeki. |
| `command` | Wynik własnego polecenia. |
| `colors` | Paleta terminala. |
| `cursor` | Motyw kursora. |
| `custom` | Własna treść. |
| `datetime` | Data i czas. |
| `display` | Rozdzielczość, skalowanie, odświeżanie ekranów. |
| `disk` | Zajętość, pojemność i typ systemów plików. |
| `diskio` | Operacje dyskowe. |
| `de` | Środowisko graficzne. |
| `dns` | Serwery DNS. |
| `editor` | Domyślny edytor. |
| `font` | Czcionki środowiska graficznego. |
| `gamepad` | Kontrolery do gier. |
| `gpu` | Układy graficzne, sterowniki, VRAM. |
| `host` | Model komputera. |
| `icons` | Motyw ikon. |
| `initsystem` | System init. |
| `keyboard` | Klawiatury. |
| `kernel` | Nazwa i wersja jądra. |
| `lm` | Menedżer logowania. |
| `loadavg` | Średnie obciążenie 1, 5 i 15 min. |
| `locale` | Locale systemu. |
| `localip` | Adresy lokalne i interfejsy. |
| `logo` | Dane wbudowanego logo do wyjścia JSON. |
| `media` | Odtwarzany utwór, artysta, postęp. |
| `memory` | Zajętość pamięci RAM. |
| `monitor` | Parametry fizyczne monitorów i EDID. |
| `mouse` | Myszy. |
| `netio` | Transfer i liczniki interfejsów sieciowych. |
| `opencl` | Wersja i platforma OpenCL. |
| `opengl` | Wersja, renderer i biblioteka OpenGL. |
| `os` | Nazwa, wersja i architektura systemu. |
| `packages` | Liczba pakietów według menedżera. |
| `physicaldisk` | Dyski fizyczne i ich parametry. |
| `physicalmemory` | Fizyczne moduły pamięci. |
| `player` | Odtwarzacz multimediów. |
| `poweradapter` | Zasilacz. |
| `processes` | Liczba procesów. |
| `publicip` | Publiczny adres IP; wymaga zapytania sieciowego. |
| `top` | Procesy o największym zużyciu zasobów. |
| `separator` | Linia oddzielająca. |
| `shell` | Powłoka i wersja. |
| `sound` | Urządzenia dźwiękowe. |
| `swap` | Zajętość swap. |
| `terminal` | Emulator terminala i wersja. |
| `terminalfont` | Czcionka terminala. |
| `terminalsize` | Rozmiar terminala. |
| `terminaltheme` | Motyw/kolory terminala. |
| `title` | Użytkownik i nazwa hosta. |
| `theme` | Motyw środowiska/aplikacji. |
| `tpm` | Informacje o TPM. |
| `uptime` | Czas od uruchomienia systemu. |
| `users` | Sesje zalogowanych użytkowników. |
| `version` | Wersja Fastfetch. |
| `vulkan` | Wersja i sterowniki Vulkan. |
| `wallpaper` | Tapeta. |
| `weather` | Pogoda; zapytanie sieciowe. |
| `wm` | Menedżer okien. |
| `wifi` | SSID, parametry i jakość połączenia Wi-Fi. |
| `wmtheme` | Motyw menedżera okien. |
| `zpool` | Pule ZFS. |

## 7. Parametry wspólne

Moduł: string (`"cpu"`) lub obiekt (`{ type = "cpu"; ... }` w Nix). Dozwolone są powtórzenia.

| Pole | Wartości | Działanie |
|---|---|---|
| `type` | jedna z nazw w sekcji 6 | Wybiera moduł. |
| `key` | string | Własna etykieta, a pojedyncza spacja ukrywa etykietę. W części modułów może zawierać zmienne formatu. |
| `keyColor` | kolor lub `null` | Nadpisuje `display.color.keys`. |
| `keyIcon` | string | Własny znak ikony. |
| `keyWidth` | int ≥ 1 | Indywidualna szerokość etykiety. |
| `outputColor` | kolor lub `null` | Nadpisuje globalny kolor wartości. |
| `format` | string | Wybiera dane i układ wartości; zależy od modułu. |
| `condition.system` | nazwa systemu, lista nazw, `null` | Ogranicza wykonanie do podanych systemów. |
| `condition."!system"` | nazwa systemu, lista nazw, `null` | Wyklucza podane systemy. |
| `condition.arch` | nazwa architektury, lista nazw, `null` | Ogranicza wykonanie do podanych architektur. |
| `condition."!arch"` | nazwa architektury, lista nazw, `null` | Wyklucza podane architektury. |
| `condition.succeeded` | `true`, `false`, `null` | Warunek zależny od powodzenia poprzedniego wykonania modułu, użyteczny przy odświeżaniu. |

Nie wszystkie moduły mają wszystkie pola. Na przykład `break` i `logo` przyjmują `type` i `condition`, a `colors` nie przyjmuje zwykłego `format`.

**Systemy:** `Android`, `Linux`, `DragonFly`, `MidnightBSD`, `FreeBSD`, `macOS`, `Windows`, `SunOS`, `OpenBSD`, `NetBSD`, `Haiku`, `GNU`, `Unknown`.

**Architektury:** `x86_64`, `i386`, `ia64`, `aarch64`, `arm`, `mips`, `powerpc`, `riscv`, `s390x`, `loongarch`, `sparc`, `alpha`, `hppa`, `sh`, `m68k`, `Unknown`.

### 7.1. Temperatura modułu (`temp`)

W modułach obsługujących temperaturę (np. CPU, GPU, bateria) `temp` przyjmuje `true`, `false` albo obiekt:

| Pole | Wartości | Działanie |
|---|---|---|
| `temp` | bool lub obiekt | Włącza pomiar; standardowo wyłączony, o ile moduł nie ustawia inaczej. |
| `temp.green` | int 0–100 | Próg chłodnego stanu w °C. |
| `temp.yellow` | int 0–100 | Próg stanu podwyższonej temperatury w °C; powyżej używany jest czerwony. |

### 7.2. Procenty modułu (`percent`)

| Pole | Wartości | Działanie |
|---|---|---|
| `percent.green` | int 0–100 | Próg zielony. |
| `percent.yellow` | int 0–100 | Próg żółty. |
| `percent.type` | maska 0–255 lub lista flag | Nadpisuje globalny styl procentów (sekcja 4.5). `0` dziedziczy styl. |

Dla obciążenia zwykle `green <= yellow`; dla pojemności baterii i innych wskaźników, gdzie większa wartość jest korzystna, można odwrócić kolejność progów. Kod 2.71.0 obsługuje oba kierunki.

## 8. Parametry szczegółowe

### 8.1. Procesor

| Moduł / opcja | Wartości | Działanie |
|---|---|---|
| `cpu.temp` | bool / obiekt | Pomiar temperatury CPU i progi. |
| `cpu.tempSensor` | string | Nazwa sensora; Linux: np. `hwmon0`, `thermal_zone0`. |
| `cpu.showPeCoreCount` | bool, domyślnie `true` | Rozróżnienie grup rdzeni o różnych charakterystykach. |
| `cpucache.compact` | bool, domyślnie `false` | Zwięzłe sumy według poziomu cache. |
| `cpuusage.percent` | obiekt | Progi i styl wykorzystania CPU. |
| `cpuusage.separate` | bool, domyślnie `false` | Obciążenie poszczególnych procesorów logicznych zamiast średniej. |
| `cpuusage.waitTime` | int ≥ 1 ms; domyślnie 200 | Odstęp między pomiarami obciążenia. |
| `loadavg.ndigits` | int 0–9; domyślnie 2 | Dokładność średnich obciążeń. |
| `loadavg.compact` | bool, domyślnie `true` | Wszystkie średnie w jednym wierszu. |
| `loadavg.percent` | obiekt | Styl i progi obciążenia procentowego. |

### 8.2. GPU i wyświetlacze

| Moduł / opcja | Wartości | Działanie |
|---|---|---|
| `gpu.temp` | bool / obiekt | Temperatura GPU. |
| `gpu.driverSpecific` | bool, domyślnie `false` | Rozszerzony odczyt danych przez sterownik. |
| `gpu.detectionMethod` | `auto`, `pci`, `vulkan`, `opencl`, `egl-ext`, `opengl` | Wybór źródła danych o GPU; dostępność zależy od platformy. |
| `gpu.hideType` | `null`, `none`, `integrated`, `discrete`, `unknown` | Ukrywa wybrany rodzaj GPU; `null`/`none` nie filtruje. |
| `gpu.percent` | obiekt | Progi i prezentacja wykorzystania GPU/pamięci. |
| `display.compactType` | `null`, `none`, `original`, `scaled`, `original-with-refresh-rate`, `scaled-with-refresh-rate` | Jeden wiersz z rozdzielczościami rzeczywistymi lub skalowanymi, opcjonalnie z odświeżaniem. `null`/`none` wyłącza skrót. |
| `display.preciseRefreshRate` | bool, domyślnie `false` | Pokazuje dokładną częstotliwość zamiast zaokrąglonej. |
| `display.order` | `null`, `none`, `asc`, `desc` | Domyślna kolejność albo sortowanie po nazwach ekranów. |
| `brightness.percent` | obiekt | Styl i progi jasności. |
| `brightness.compact` | bool | Zwięzły widok jasności. |

### 8.3. RAM, swap, dyski

| Moduł / opcja | Wartości | Działanie |
|---|---|---|
| `memory.percent` | obiekt | Procent użycia RAM. |
| `swap.percent` | obiekt | Procent użycia swap. |
| `disk.folders` | lista stringów lub tekst rozdzielony `:` (Windows: `;`) | Jawnie wybrane ścieżki, nadrzędne wobec filtrów `show*`. |
| `disk.hideFolders` | lista stringów lub tekst rozdzielony `:` (Windows: `;`) | Ukrywa podane punkty montowania lub wzorce glob. |
| `disk.hideFS` | lista stringów lub tekst rozdzielony `:` | Ukrywa podane typy systemów plików. |
| `disk.showRegular` | bool, domyślnie `true` | Zwykłe wolumeny. |
| `disk.showExternal` | bool, domyślnie `true` | Zewnętrzne wolumeny. |
| `disk.showHidden` | bool, domyślnie `false` | Ukryte wolumeny. |
| `disk.showSubvolumes` | bool, domyślnie `false` | Podwolumeny, np. Btrfs. |
| `disk.showReadOnly` | bool, domyślnie `false` | Wolumeny tylko do odczytu. |
| `disk.showUnknown` | bool, domyślnie `false` | Wolumeny o nieznanym rozmiarze. |
| `disk.useAvailable` | bool, domyślnie `false` | Uwzględnia dostępne bloki zamiast wszystkich wolnych bloków; istotne m.in. dla limitów użytkowników. |
| `disk.percent` | obiekt | Prezentacja wykorzystania przestrzeni. |
| `diskio.namePrefix` | string | Filtruje dyski według prefiksu nazwy. |
| `diskio.detectTotal` | bool, domyślnie `false` | Łączne liczniki zamiast chwilowego transferu. |
| `diskio.waitTime` | int ≥ 1 ms; domyślnie 250 | Okres pomiaru transferu. |

### 8.4. Sieć (`localip`, `netio`)

| Moduł / opcja | Wartości | Działanie |
|---|---|---|
| `localip.showIpv4` | bool, domyślnie `true` | Adresy IPv4. |
| `localip.showIpv6` | `true`, `false`, `gua`, `ula`, `lla`, `unknown` | Wszystkie użyteczne adresy IPv6, brak IPv6 lub filtr według typu. |
| `localip.showMac` | bool, domyślnie `false` | Adresy MAC. |
| `localip.showLoop` | bool, domyślnie `false` | Interfejs loopback. |
| `localip.showSpeed` | bool, domyślnie `false` | Prędkość łącza. |
| `localip.showMtu` | bool, domyślnie `false` | Rozmiar MTU. |
| `localip.showPrefixLen` | bool, domyślnie `true` | Długość prefiksu, np. `/24`. |
| `localip.showAllIps` | bool, domyślnie `false` | Wszystkie adresy interfejsu zamiast pierwszego. |
| `localip.showFlags` | bool, domyślnie `false` | Flagi interfejsu. |
| `localip.compact` | bool, domyślnie `false` | Adresy w jednej linii. |
| `localip.namePrefix` | string | Filtr nazw interfejsów, np. `en` albo `wl`. |
| `localip.defaultRouteOnly` | bool, domyślnie `true` | Tylko interfejsy domyślnej trasy. |
| `netio.namePrefix` | string | Filtr nazw interfejsów. |
| `netio.defaultRouteOnly` | bool | Filtr interfejsów domyślnej trasy. |
| `netio.detectTotal` | bool | Całkowity transfer zamiast aktualnej prędkości. |
| `netio.waitTime` | int w ms | Okres pomiaru prędkości. |

`gua`: global unicast; `ula`: unique local; `lla`: link-local.

### 8.5. Własne polecenia i dekoracje

| Moduł / opcja | Wartości | Działanie |
|---|---|---|
| `command.shell` | string | Program powłoki; domyślnie `/bin/sh` na Unix, `cmd` na Windows. |
| `command.param` | string | Argument uruchamiający tekst polecenia (`-c` lub `/c`); pusty jest pomijany. |
| `command.text` | string | Treść polecenia. |
| `command.useOutput` | `stdout`, `stderr`, `both` | Przechwytywane strumienie; domyślnie `both`. |
| `command.parallel` | bool, domyślnie `true` | Równoległe uruchamianie poleceń. |
| `command.splitLines` | bool, domyślnie `false` | Podział wyniku na wiersze. |
| `custom.format` | string | Własny tekst z formatowaniem. |
| `colors.symbol` | `block`, `background`, `circle`, `diamond`, `triangle`, `square`, `star` | Kształt próbki koloru; domyślnie `background`. |
| `colors.paddingLeft` | int 0–4294967295 | Odstęp z lewej. |
| `colors.block.width` | int 1–9, domyślnie 3 | Szerokość próbki przy `block` lub `background`. |
| `colors.block.range` | dokładnie 2 liczby całkowite 0–15 | Początek i koniec zakresu kolorów. |
| `colors.brightness` | `default`, `light`, `normal` | Wybór jasnych lub zwykłych kolorów ANSI. |

## 9. Formatowanie

### 9.1. Składnia

`format`: string ze zmiennymi w nawiasach klamrowych.

| Konstrukcja | Działanie |
|---|---|
| `{name}` | Wstawia wartość o wskazanej nazwie. |
| `{1}` | Pierwszy argument (starszy zapis pozycyjny). |
| `{name:10}` | Skraca wartość do zadanej długości. |
| `{name:-10}` | Skraca z wielokropkiem. |
| `{name<20}` | Wyrównanie do lewej. |
| `{name>20}` | Wyrównanie do prawej. |
| `{name\|20}` | Wyśrodkowanie. |
| `{name~0,3}` | Wycinek od pozycji 0 do 3 (bez końca). |
| `{name~2}` | Wycinek od pozycji 2 do końca. |
| `{?name}tekst{?}` | Pokazuje blok, gdy wartość jest dostępna / prawdziwa. |
| `{/name}tekst{/}` | Pokazuje blok, gdy wartość jest niedostępna / fałszywa. |
| `{$1}` / `{$-1}` | Pierwsza / ostatnia wartość z `display.constants`. |
| `{$USER}` | Zmienna środowiskowa. |
| `{#red}` / `{#}` | Ustawia kolor / resetuje formatowanie. |
| `{##89b4fa}` | Ustawia RGB. Dwa znaki `#` są celowe. |
| `{{` | Dosłowny otwierający nawias klamrowy. |

Długości i wycinki: bajty. Warunki liczbowe: wartość dodatnia jest prawdziwa.

### 9.2. Zmienne `format`

Składnia: `{nazwa-zmiennej}`.

| Moduł | Zmienne i ich znaczenie |
|---|---|
| `title` | `user-name` – użytkownik; `host-name` – host. |
| `os` | `sysname` – jądro; `name`, `pretty-name` – nazwy systemu; `id`, `id-like` – identyfikatory; `variant`, `variant-id` – odmiana; `version`, `version-id`, `codename`, `build-id` – dane wydania; `arch` – architektura; `kernel-release` – wersja jądra. |
| `kernel` | `sysname`, `release`, `version`, `arch`, `page-size`. |
| `host` | `family`, `name`, `version`, `sku`, `vendor`, `serial`, `uuid`. |
| `cpu` | `name`, `vendor`, `cores-physical`, `cores-logical`, `cores-online`, `freq-base`, `freq-max`, `temperature`, `core-types`, `packages`, `march`, `numa-nodes`. |
| `cpucache` | `result` – dane osobne; `sum` – suma; `level` – poziom cache. |
| `cpuusage` | `avg`, `max`, `min`, `max-index`, `min-index`, `avg-bar`, `max-bar`, `min-bar`. |
| `gpu` | `vendor`, `name`, `driver`, `temperature`, `core-count`, `type`, `dedicated-total`, `dedicated-used`, `shared-total`, `shared-used`, `platform-api`, `frequency`, `index`, `dedicated-percentage-num`, `dedicated-percentage-bar`, `shared-percentage-num`, `shared-percentage-bar`, `core-usage-num`, `core-usage-bar`, `memory-type`, `pcie-max-speed`, `pcie-curr-speed`. |
| `memory` | `used`, `total`, `percentage`, `percentage-bar`. |
| `disk` | `size-used`, `size-total`, `size-percentage`, `files-used`, `files-total`, `files-percentage`, `is-external`, `is-hidden`, `filesystem`, `name`, `is-readonly`, `create-time`, `size-percentage-bar`, `files-percentage-bar`, `days`, `hours`, `minutes`, `seconds`, `milliseconds`, `mountpoint`, `mount-from`, `years`, `days-of-year`, `years-fraction`, `size-free`, `bytes-used`, `bytes-total`. |
| `btrfs` | `name`, `uuid`, `devices`, `features`, `used`, `allocated`, `total`, `used-percentage`, `allocated-percentage`, `used-percentage-bar`, `allocated-percentage-bar`, `node-size`, `sector-size`. |
| `display` | `width`, `height`, `refresh-rate`, `scaled-width`, `scaled-height`, `name`, `type`, `rotation`, `is-primary`, `physical-width`, `physical-height`, `inch`, `ppi`, `bit-depth`, `hdr-enabled`, `manufacture-year`, `manufacture-week`, `serial`, `platform-api`, `hdr-compatible`, `scale-factor`, `preferred-width`, `preferred-height`, `preferred-refresh-rate`, `dpi`. |
| `localip` | `ipv4`, `ipv6`, `mac`, `ifname`, `is-default-route`, `mtu`, `speed`, `flags`. |
| `netio` | `rx-size`, `tx-size`, `ifname`, `is-default-route`, `rx-bytes`, `tx-bytes`, `rx-packets`, `tx-packets`, `rx-errors`, `tx-errors`, `rx-drops`, `tx-drops`. |
| `de` | `process-name`, `pretty-name`, `version`. |
| `battery` | `manufacturer`, `model-name`, `technology`, `capacity`, `status`, `temperature`, `cycle-count`, `serial`, `manufacture-date`, `capacity-bar`, `time-days`, `time-hours`, `time-minutes`, `time-seconds`, `time-formatted`. |
| `packages` | `nix-system`, `nix-user`, `nix-default`, `nix-all`, `all` – przydatne na NixOS; inne menedżery mają własne zmienne. |
| `datetime` | `year`, `year-short`, `month`, `month-pretty`, `month-name`, `month-name-short`, `week`, `weekday`, `weekday-short`, `day-in-year`, `day-in-month`, `day-in-week`, `hour`, `hour-pretty`, `hour-12`, `hour-12-pretty`, `minute`, `minute-pretty`, `second`, `second-pretty`, `offset-from-utc`, `timezone-name`, `day-pretty`, `am-pm`. |
| `command` | `result` – wynik polecenia. |

## 10. Przykłady

### 10.1. Home Manager — obraz i dane sprzętowe

```nix
{ lib, ... }:

{
  programs.fastfetch = {
    enable = lib.mkDefault true;

    settings = {
      "$schema" = "https://raw.githubusercontent.com/fastfetch-cli/fastfetch/2.71.0/doc/json_schema.json";

      logo = {
        type = "kitty";
        source = "${./logo.png}";
        width = 64;
        height = 18;
        position = "left";
        padding = {
          top = 1;
          left = 2;
          right = 4;
        };
      };

      display = {
        separator = "  │  ";
        key = {
          type = "both-1";
          width = 18;
        };
        color = {
          keys = "#89b4fa";
          title = "#b4befe";
          output = "#cdd6f4";
          separator = "#585b70";
        };
        size = {
          binaryPrefix = "iec";
          ndigits = 1;
        };
        temp = {
          unit = "C";
          ndigits = 0;
        };
      };

      modules = [
        "title"
        "separator"
        { type = "os"; format = "{name} {version}"; }
        { type = "kernel"; format = "{release}"; }
        "host"
        "uptime"
        "break"
        {
          type = "cpu";
          temp = true;
          format = "{name} ({cores-physical}C/{cores-logical}T){?temperature} - {temperature}{?}";
        }
        { type = "gpu"; temp = true; hideType = "integrated"; }
        "memory"
        "swap"
        { type = "disk"; folders = [ "/" ]; }
        "break"
        "de"
        "wm"
        "shell"
        "terminal"
        "terminalfont"
        "break"
        { type = "colors"; symbol = "circle"; }
      ];
    };
  };
}
```

### 10.2. Paski zajętości RAM i dysku

Fragment `programs.fastfetch.settings`:

```nix
{
  logo.type = "none";

  display = {
    percent.type = [ "bar" "num" "num-color" ];
    bar = {
      width = 12;
      char = {
        elapsed = "■";
        total = "·";
      };
      border = {
        left = "[";
        right = "]";
      };
    };
  };

  modules = [
    {
      type = "memory";
      key = "RAM";
      percent = { green = 50; yellow = 80; };
      format = "{used} / {total} {percentage-bar} {percentage}";
    }
    {
      type = "disk";
      folders = [ "/" ];
      percent = { green = 70; yellow = 90; };
      format = "{size-used} / {size-total} {size-percentage-bar} {size-percentage}";
    }
  ];
}
```

### 10.3. Etykiety własne i podział na sekcje

```nix
modules = [
  { type = "custom"; key = " "; format = "{##89b4fa}SYSTEM{#}"; }
  { type = "os"; key = "Distribution"; }
  { type = "kernel"; key = "Linux"; }
  "break"
  { type = "custom"; key = " "; format = "{##a6e3a1}HARDWARE{#}"; }
  "cpu"
  "gpu"
  "memory"
  "break"
  { type = "colors"; symbol = "block"; block.width = 3; }
];
```

### 10.4. NixOS: informacje o generacji i Secure Boot

```nix
modules = [
  "os"
  {
    type = "command";
    key = "Generation";
    text = "basename $(readlink /nix/var/nix/profiles/system) | cut -d- -f2";
    useOutput = "stdout";
  }
  "bootmgr"
  "tpm"
  {
    type = "packages";
    key = "Packages";
    format = "System: {nix-system}, User: {nix-user}";
  }
];
```

`Generation`: numer generacji profilu systemowego NixOS.

### 10.5. Laptop i desktop — osobne moduły

```nix
modules = [
  "title"
  "os"
  "cpu"
  "gpu"
  "memory"
  {
    type = "battery";
    condition.system = "Linux";
    percent = { green = 70; yellow = 30; };
    format = "{capacity-bar} {capacity}{?status} ({status}){?}";
  }
  {
    type = "display";
    compactType = "original-with-refresh-rate";
  }
];
```

### 10.6. Konfiguracja bez grafiki (JSONC)

```jsonc
{
  "$schema": "https://raw.githubusercontent.com/fastfetch-cli/fastfetch/2.71.0/doc/json_schema.json",
  "logo": null,
  "general": { "detectVersion": false },
  "display": { "key": { "width": 12 }, "showErrors": false },
  "modules": ["title", "os", "kernel", "cpu", "memory", "uptime"]
}
```

