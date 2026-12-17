# Мастер установки / Setup wizard

[Единое руководство установки](../../../docs/INSTALLATION.md) · [Installation guide](../../../docs/INSTALLATION.en.md) · [Релизы / Releases](../../../docs/RELEASING.md)

[План трёх маршрутов](../../../docs/SETUP_WIZARD_PLAN.md) · [Implementation plan](../../../docs/SETUP_WIZARD_PLAN.en.md)

[Проверки 0.3.3 и 5.1.128 / Acceptance results](../../../docs/acceptance/wizard-0.3.3-github.md)

## Русский

Мастер **0.3.3** опубликован в [предварительном выпуске v5.1.128](https://github.com/ViacheslavMezentsev/schoolbell/releases/tag/v5.1.128). Все три маршрута выполняют реальные операции: установка OpenWrt, установка внешнего ZIP и восстановление заводской прошивки. Встроены OpenWrt 19.07.9 и OEM Build250625 для TL-MR3020 EU v3.30. Выбор внешнего ZIP показывает полный путь; кнопки списка задач, папки и выхода снабжены подсказками. [Начать с релиза](../../../docs/GETTING_STARTED.md).

Скачанная пара 0.3.1 / 5.1.127 проверена на устройстве; публичное скачивание и подписи 0.3.2 проверены отдельно. Для 0.3.3 проверены публичные загрузки, подписи и работа кэша. Проверка GUI и устройства с опубликованными архивами остаётся отдельной задачей. Исторические записи ниже сохраняют границы прежних этапов и не отменяют текущую поддержку трёх маршрутов.

### Что понадобится

Windows 11, отдельный USB–Ethernet-адаптер, кабель RJ45, питание роутера и пароль
root. Пилот ограничен отдельным MR3020 v3 / OpenWrt 19.07.9. Поддержка других
профилей и ОС не подтверждена. Автозвонки перед подготовкой должны быть выключены.

### Установка

1. Положите `schoolbell-v…-openwrt-….zip` рядом с EXE, нажмите ↻ и выберите комплект.
   До обращения к роутеру проверяются формат, профиль, версия мастера и SHA256.
   Встроенных IPK нет. Либо откройте «Скачать с GitHub»: поиск, предварительные выпуски по отдельной галочке, скачивание и «Использовать этот ZIP». Подпись, суммы и совместимость проверяются до выбора; проверенный кэш доступен без сети.
2. Выберите выделенный USB–Ethernet и введите пароль. Глазок показывает/скрывает
   пароль; он хранится только в памяти текущей формы. Между операциями и при чтении
   справки пароль сохраняется; новый сеанс, смена подключения и закрытие
   очищают его.
3. «Сохранить полную копию» независимо от ZIP сохраняет overlay и MTD на ПК,
   сверяет размер и SHA256, не меняет пакеты. Копии содержат частные настройки.
4. «Проверить устройство» — необязательная диагностика OpenWrt. Установить можно
   сразу, в том числе поверх той же версии или после ошибки.
5. При желании отметьте «Настроить Wi-Fi после установки» (ZIP 5.1.128+).
   При выборе USB–Ethernet мастер предложит имя по актуальному MAC роутера, если поле пусто; ручное имя он не меняет. Если MAC не прочитан, имя задаст Школьник. Укажите KEY с наклейки либо свой пароль. Пустое поле пароля
   сохраняет действующий пароль или создаёт новый, который затем можно
   посмотреть в Школьнике. Wi-Fi включается только в положении AP; проводной
   доступ сохраняется.
6. Нажмите «Установить Школьник» и подтвердите. Не отключайте питание и кабель.
   Мастер не регулирует громкость и часы; автозвонки остаются выключенными.
7. INSTALL VERIFIED означает успешную проверку пакета и служб. Проверьте интерфейс
   кнопкой «Открыть Школьник». После ошибки можно проверить результат или явно
   повторить установку без нового сеанса.

Сохранённые результаты прошлого сеанса не являются новой проверкой роутера.
Копии и журнал сохраняются при повторе; автоматического повторения записи нет.

⧉ копирует весь протокол. «Установка» и «Справка» используют общий заголовок;
форма прокручивается на небольшом экране. Все списки имеют общий стиль. Доступны
системная, светлая и тёмная темы с сохранением выбора. Закрытие во время операции
блокируется; в покое требуется подтверждение с сохранением копий/журнала.

### Операции и отмена

Результаты GUI передаются отдельным локальным JSON-каналом, не распознаются по
тексту SSH/журнала. Каждая операция имеет новый идентификатор и привязку к каталогу
сеанса; GUI проверяет схему, этап, последовательность и результат для данного
действия. Успех требует подтверждения worker и штатного exit 0. Отсутствие или
повреждение подтверждения не означает успех; явный повтор доступен.

«Отменить операцию» доступна для проверки архива, подготовки, копии и проверки
результата. Запрос обрабатывается между чтениями; текущий SSH-запрос не убивается.
Установка и архивирование сеанса не прерываются. Частичные копии сохраняются,
отмена не означает откат; после возможной записи остаётся отдельная проверка.
После сбоя нажмите «Восстановить незавершённый сеанс». Блокировка ОС не позволит
вмешаться в работающий worker. Маркеры новой версии сохранятся в recovery-history;
копии и признаки записи не меняются. После записи сначала проверьте результат.
Блокировки старой версии и повреждённые маркеры требуют ручной диагностики. JSON-файлы операций хранятся рядом с сеансами в operations;
они не содержат пароль или текст удалённого вывода. Это локальный протокол,
не защита от вредоносной программы с правами того же пользователя.

### Сборка и проверки

В PowerShell: `./build-windows.ps1`. Требуются MSYS2 MinGW64, CMake, Ninja, GCC и
Qt6 static; альтернативный путь задаётся `-MsysRoot`. `-RecoveryImage` задаёт
закреплённый образ восстановления (проверяется SHA256). Результат —
`out/setup-gui-external/schoolbell-setup-wizard.exe` от корня репозитория. Рядом
нужны поставляемые сборкой Python runtime, worker-скрипты и образ восстановления;
одного EXE для реальных операций недостаточно. Qt/QML статические, сторонних DLL
в импортах нет. EXE без Authenticode; чистая VM-проверка и вопросы лицензий остаются отдельными
задачами, публикация разрешена владельцем без их блокирующего статуса. Lua нужен тестам Школьника в WSL, не GUI.

`make all` — host-проверки; Qt Quick Test: `qmltestrunner -platform offscreen
-input tools/setup/gui/tests`. При проблемах UNC скопируйте qml/ и tests/ вместе
во временный локальный каталог. Host-тесты не заменяют приёмку на роутере.

24.11.2026: внешний ZIP принят на отдельном устройстве после разрешённого удаления
Школьника при сохранённых зависимостях. Первая попытка SSH 255: команда 9708 байт
превысила MAX_CMD_LEN=9000 Dropbear 2019.78. Исправлены хеш-сравнение состава и цикл
проверки версий; добавлен предел 8000 байт. После UNCHANGED VERIFIED и нового сеанса
получен FRESH VERIFIED. Владелец подтвердил UI 5.1.127, автозвонки выключены и
громкость 100 %. Полная установка зависимостей на чистую прошивку и восстановление
копии остаются отдельными проверками. [Протокол](../../../docs/acceptance/ACCEPTANCE_RUN.md).

## English

Setup wizard **0.3.3** from [prerelease v5.1.128](https://github.com/ViacheslavMezentsev/schoolbell/releases/tag/v5.1.128) performs all three real routes: OpenWrt, an external Schoolbell ZIP and OEM recovery. OpenWrt 19.07.9 / OEM Build250625 are embedded for TL-MR3020 EU v3.30. The ZIP selection shows its full path; task, folder and exit icons have tooltips. [Start with a release](../../../docs/GETTING_STARTED.en.md).

Downloaded pair 0.3.1 / 5.1.127 passed hardware checks; public 0.3.2 downloads and signatures were checked separately. Public downloads, signatures and cache checks passed for 0.3.3. Interactive and device checks for the published archives remain separate. Historical entries below describe earlier stages, not current route availability.

Requires Windows 11, dedicated USB–Ethernet/RJ45, router power and root password.
The pilot targets MR3020 v3 / OpenWrt 19.07.9 only, with automatic bells off.
Place a compatible ZIP beside the EXE, refresh and select it. Validation is local.
No IPKs are embedded. GitHub discovery/download and offline cache verification are
available in the download section. Full MTD/overlay backup and device diagnostics
are optional. Installation supports fresh setups, reinstalls and explicit retries.
For ZIP 5.1.128+, optional Wi-Fi setup accepts SSID and the router label KEY or a
custom password. Selecting USB–Ethernet proposes Schoolbell-XXXX from a current router MAC entry only while SSID is empty; a custom name stays untouched. If no MAC is available, Schoolbell chooses the name. Leaving the Wi-Fi password blank keeps a valid existing key or
lets Schoolbell generate one, viewable later in Schoolbell Settings. Wi-Fi is
available in AP switch position; Ethernet remains available. Keep power and
Ethernet connected. The password stays in the form between operations/help;
closing or changing session/connection clears it.

INSTALL VERIFIED confirms version, services and disabled automatic bells.
An error permits verification or explicit retry without a new session.
Saved results describe previous attempts, not a fresh device check.
Backups contain private settings and must not be published. Logs can be copied;
the scrollable form and shared dropdowns support light/dark/system themes.
Closing is blocked while busy and confirmed otherwise.

GUI results now use a separate local JSON channel, bound to operation/session IDs
and action-specific outcomes. Log text cannot signal success. Exit 0 and a valid
completed record are both required. Read-only operations support cooperative
cancellation between requests; SSH is not killed. Installation and archival cannot
be cancelled. Partial evidence stays on disk, cancellation is not rollback, and
the explicit recovery action archives new-format crash markers only while holding an OS lease.
Backups and write evidence remain intact; legacy or corrupt markers require manual diagnosis. Local operations records contain
no passwords or remote output; this is not a security boundary against the same OS user.

Build with `./build-windows.ps1` using MSYS2 static Qt6/MinGW64. Output directory:
`out/setup-gui-external`. Real operations require the adjacent Python/runtime
scripts and pinned recovery image, not just the static EXE. No Authenticode;
clean-host and distribution/licensing acceptance remains pending. Lua is a WSL
Schoolbell test dependency, not a GUI runtime requirement. Run `make all` and
Qt Quick tests (copy qml/tests together locally if UNC resolution fails).

2026-11-24: GUI ZIP app installation passed after authorized app removal with
dependencies retained. Initial SSH 255 was caused by a 9708-byte command exceeding
Dropbear's 9000-byte limit. Inventory hashing/compact version checks and an
8000-byte guard fixed it. The failed session was archived after unchanged-state
proof; a new attempt passed. Owner confirmed UI 5.1.127, automation off, volume
100%. Full dependency provisioning and restoration remain separate tests.
[Acceptance](../../../docs/acceptance/ACCEPTANCE_RUN.en.md) ·
[Dropbear source](https://raw.githubusercontent.com/mkj/dropbear/DROPBEAR_2019.78/sysoptions.h).

The executable/artifact name remains `schoolbell-setup-wizard`; display name is
«Мастер установки». The internal RouterSetupPrototype data directory is retained
to preserve old sessions and backups. Source [requirements](../../../docs/requirements/TECHNICAL_SPECIFICATION_SETUP_GUI.md).

Сетевой этап: [предварительный план RU/EN](../NETWORK_PREFLIGHT.md). Кнопка ↻ в маршрутах прошивки читает адаптеры; после выбора и подтверждения модели выполняется предварительная проверка. Сеть не меняется, Reset пока не нужен.

Network stage: [preflight plan RU/EN](../NETWORK_PREFLIGHT.md). Firmware routes now collect local Windows inventory and check a fresh snapshot after adapter/model selection. No network mutation, probes or TFTP; do not press Reset yet.

Сетевой помощник: после предварительной проверки можно подтвердить подготовку
временного адреса через UAC; отдельная кнопка восстанавливает DHCP по сохранённому
GUID. Это не запуск TFTP. Реальные операции с адаптером ещё не приняты; выполнены
только тесты с подменой команд. См. границы и восстановление в NETWORK_PREFLIGHT.

Network helper: explicit UAC-confirmed temporary addressing and GUID-bound DHCP
restoration are connected. This is not TFTP. Actual adapter operations remain
unaccepted; mocked-command tests only. See NETWORK_PREFLIGHT for recovery limits.

### Резервная копия перед перепрошивкой / Backup before flashing

В обоих вариантах прошивки резервная копия необязательна и не блокирует запуск. В форме нет отдельного выбора о копии; остаётся одно подтверждение перед запуском. Полная копия из OpenWrt остаётся отдельным действием; после завершённой ZIP-установки для новой копии начните новый сеанс.

Both firmware operations can run without a backup. No separate backup choice blocks the form; one start confirmation remains. A full OpenWrt backup remains a separate action; start a new session to create one after a completed ZIP installation.

Заводская система: копия настроек сохраняется вручную через TP-Link → System Tools → Backup & Restore; это не копия всех разделов flash и не перенос настроек в OpenWrt. Полная копия кнопкой мастера доступна только на работающей OpenWrt через SSH. Выбор способа зависит от текущей системы, а не только от целевой прошивки (возврат OEM возможен также из OEM).

OEM: save configuration manually through TP-Link → System Tools → Backup & Restore. This is neither a full flash backup nor an OpenWrt configuration migration. The wizard full-backup action requires running OpenWrt with SSH. The method depends on the current OS, not merely the destination firmware (OEM-to-OEM is also possible).

### Текущее состояние 25.11.2026 / Current status

Мастер 0.3.0 встроил оба образа и реальную GUI-передачу с ожиданием загрузки и DHCP.
Возврат OEM и установка OpenWrt + свежего Школьника проверены на отдельном устройстве;
старый SSH-ключ перед ZIP заменён вручную после сверки. Прежние записи «без TFTP»
выше описывают ранние этапы. Новый portable ZIP и чистая Windows требуют своей приёмки.
Упаковка: `python3 scripts/build-wizard-release.py --build out/setup-gui-external --out out/wizard-preview`.

Wizard 0.3.0 embeds both images and connects actual transfer, boot wait and DHCP.
OEM recovery and OpenWrt plus fresh Schoolbell passed on a separate device with
manual verified SSH-key replacement before ZIP installation. Earlier no-TFTP notes
above describe previous stages. The new portable ZIP and clean Windows still need
separate acceptance. See [release procedure](../../../docs/RELEASING.en.md).

### Источник ZIP / ZIP source

Кнопка «Выбрать файл…» открывает ZIP из любого каталога; отмена не меняет выбор. Под списком показан полный путь выбранного архива. Строки списка содержат имя и каталог; сохранённый внешний архив остаётся в списке, даже если рядом с EXE есть одноимённый ZIP. Обновление списка не меняет выбор. Отсутствующий файл отмечен в списке.

“Выбрать файл…” opens a ZIP from any directory; cancellation preserves the selection. The full selected archive path appears below the picker. Rows include the name and directory; a restored external archive remains listed alongside same-named local ZIPs. Refresh preserves the selection; missing files are marked.

Кнопка со списком из трёх строк возвращает к выбору задачи; открытая папка выбирает ZIP. Справа вверху — выход с подтверждением. Во время операции сначала дождитесь завершения или используйте остановку. Все значки имеют подсказки.

The three-row list returns to task selection; the open folder selects a ZIP. Top-right exit asks for confirmation. During an operation, wait for completion or use Stop first. All icons have tooltips.


## GitHub Releases — 0.3.3

**RU.** В области «Скачать с GitHub» включите «Показывать предварительные выпуски»
и нажмите «Найти выпуски». После выбора версии
и скачивания нажмите «Использовать этот ZIP». До этой кнопки прежний выбор не
меняется. «Проверить кэш (без сети)» заново проверяет подписи, суммы и совместимость.
Требуется Windows OpenSSH Client (ssh-keygen). Ошибка сети не мешает выбору
локального архива. Подробности и границы: [протокол](../../../docs/acceptance/wizard-0.3.3-github.md).

**EN.** Open the GitHub download section and enable prereleases
before searching for 5.1.128. Download a selected version, then explicitly use
the verified ZIP; the previous selection is preserved until that action. Offline
cache inspection rechecks signatures, hashes and compatibility. Windows OpenSSH
Client (ssh-keygen) is required. Network failures do not block local ZIP selection.
See the [verification report](../../../docs/acceptance/wizard-0.3.3-github.md).
