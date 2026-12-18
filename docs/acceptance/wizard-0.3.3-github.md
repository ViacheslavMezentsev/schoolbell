# Мастер 0.3.3 — GitHub Releases и Wi-Fi / Wizard 0.3.3 — releases and Wi-Fi

## 17.12.2026 · [v5.1.128](https://github.com/ViacheslavMezentsev/schoolbell/releases/tag/v5.1.128) · Публичная проверка / Public verification

[Сборка / Actions](https://github.com/ViacheslavMezentsev/schoolbell/actions/runs/50061193224) · [Коммит / Commit](https://github.com/ViacheslavMezentsev/schoolbell/commit/2c3ac437adcffb3161ac90053b0382343d86a522) · Windows x86_64 · OpenWrt 19.07.9 ramips/mt76x8

GitHub опубликовал предварительный выпуск 17.12.2026 в 14:36:03 UTC.
Подписанный тег указывает на коммит сборки. Подпись тега проверена.
Все четыре файла скачаны без авторизации после публикации. Размеры и SHA-256
совпали с данными GitHub, содержимое побайтно совпало с подготовленными файлами.
Windows и WSL подтвердили подпись списка сумм ключом проекта и хеши обоих ZIP.

GitHub published the prerelease on 2026-12-17 at 14:36:03 UTC. The verified signed
tag points to the build commit. All four anonymous downloads matched GitHub sizes
and digests and the staged files byte for byte. Windows and WSL verified the
checksum signature against the project key and checked both ZIP hashes.

| Файл / Asset | HTTP | SHA-256 |
| --- | --- | --- |
| `schoolbell-setup-wizard-v0.3.3-windows-x86_64.zip` | 200 | `01dd12029dfca21310f16de07800d34a69f25aeff62047ec9045098f15898c81` |
| `schoolbell-v5.1.128-openwrt-19.07.9-ramips-mt76x8-mipsel_24kc.zip` | 200 | `6d3084b1712ab98ec6bca81a1fe21a0b3dd5ef15b8e0e51a7e1eb4db87c0ceb1` |
| `SHA256SUMS` | 200 | `787ee23f3984ec51b1b2b2669874ed896b88763ac5726b9dce3209953bd6c91e` |
| `SHA256SUMS.sig` | 200 | `03da0c81a243e944fe05947331b9c539dceb3469133208c69a9f0bbae6562d60` |

### Модуль мастера 0.3.3 / Wizard 0.3.3 release worker

Проверка выполнена через `release_worker.py` и Python из опубликованного ZIP с отдельным пустым кэшем.

- Без предварительных выпусков список пуст. С ними видны 5.1.128 и 5.1.127 в таком порядке.
- Мастер проверил подпись, сумму и совместимость комплекта 5.1.128. Скачанный ZIP совпал с прямой загрузкой.
- Повторная загрузка использовала прежний ZIP без перезаписи. Чтение кэша с запрещёнными сетевыми подключениями прошло успешно. Повреждённую копию модуль отклонил.

The published wizard's Python runtime and release worker started with an empty isolated cache.
Stable-only discovery returned no entries. Opting into prereleases returned 5.1.128 followed by 5.1.127.
Signature, checksum and compatibility checks passed. The bundle matched the direct download.
A repeat download reused the ZIP without rewriting it. Offline cache validation passed with
network connections disabled, and the worker rejected a damaged copy.

В этой проверке не проходили GUI вручную и не обращались к роутерам. Стендовые результаты ниже относятся к локальным сборкам.
This check covered the release worker only. Interactive GUI and device tests were outside its scope. Bench results below apply to local builds.

## G3 — выбор комплекта / Bundle selection

18.12.2026 · Windows · опубликованный мастер 0.3.3 · PASS

1. Выбрали локальный ZIP 5.1.127 рядом с EXE. Поиск предварительных выпусков и скачивание 5.1.128 сохранили этот выбор.
2. Мастер подтвердил подпись, SHA-256 и совместимость. После «Использовать этот ZIP» форма показала 5.1.128 и путь в `release-cache`.
3. Снова выбрали 5.1.127. «Проверить кэш (без сети)» подтвердило подпись и суммы без смены выбора. «Использовать из кэша» выбрало тот же ZIP 5.1.128.

В журнале четыре результата `ZIP VERIFIED` в порядке 127 → 128 → 127 → 128.
Версия на кнопке установки, сохранённый путь и SHA-256 файла совпали с выбранным выпуском.
Сеть Windows не отключали. К роутерам не подключались, установку не запускали.

The published Windows wizard 0.3.3 passed G3. Preview search and download kept the local
5.1.127 ZIP selected. After signature, SHA-256 and compatibility checks, explicitly selecting
the download switched the form to 5.1.128 in `release-cache`. After reselecting 5.1.127,
cache validation preserved that choice until the user selected the cached bundle.
Both paths selected the same 5.1.128 ZIP. The install button, saved path and file digest
matched the release. Windows networking stayed enabled. No router access or installation.

## Локальная сборка / Local build

Локальная проверка 28.11.2026. Это рабочая сборка, не опубликованный релиз.
На тот момент публичный комплект Школьника оставался 5.1.127. Устройства не опрашивались и не изменялись.
Local verification only; no device operations or hardware acceptance.

## Проверка / Verification

Полный make all — PASS. Статическая сборка Windows — PASS; встроенные образы и
зависимость только от системных DLL проверены сборщиком. ТЗ 1.28: check_spec —
0 ошибок / 0 предупреждений. Переносимый ZIP сформирован и заново распакован;
суммы всех файлов, импорты поставляемого Python и встроенные образы — PASS.
Full host suite, static Windows build, portable archive and spec checks passed.

- Python: 19 локальных тестов; фильтрация preview/draft/профиля, пагинация, неверный JSON, HTTP 403/429/404/500,
  тайм-аут/обрыв, неверный источник, суммы и подпись, несовместимость, повреждённый
  кэш и повтор без перезаписи прежнего ZIP.
- Настоящая публичная SSH-подпись v5.1.127 проверяется закреплённым ключом;
  изменение подписанных байтов отклоняется. ASCII armor CRLF нормализуется для
  OpenSSH 8.2, сами подписанные байты не меняются.
- QML: 26 PASS, 0 FAIL, 0 SKIP; обе темы, отмена, локальный выбор во время поиска,
  явное применение скачанного/кэшированного ZIP, запрет замены во время установки.
- Публичный комплект скачан новым модулем без токена: SHA-256
  8b0805b0da2af7f6a8df579a055eaa61a9bf87761358f4afd4dea3574a85d05d.
  Подпись, manifest и повторная проверка кэша без сети — PASS в WSL и поставляемом Windows Python/OpenSSH.

Tests cover release filtering, bounded requests, network failures, signed metadata,
corruption, retry and offline cache verification. QML tests exercise both themes
and explicit selection. The public 5.1.127 bundle was downloaded without a token.

## Границы локальной проверки 28.11.2026 / Local test limits on 28 November 2026

Автоматические проверки QML не заменяют визуальную приёмку окончательного ZIP.
Окно собранного 0.3.3 запущено; инструмент управления окнами завершался с ошибкой,
поэтому интерактивный проход через его кнопки тогда не был подтверждён.
Не выполнялись прошивка, установка пакетов или повторная аппаратная приёмка.

The built window starts; desktop automation failed to initialise, so interactive
acceptance of the final archive remains pending. No firmware or package installation.

Поиск ограничен первыми 500 выпусками. Прерванная загрузка повторяется с начала.
После аварийного завершения скрытые временные каталоги игнорируются, не становятся
проверенным кэшем. Удаление кэша вручную допускается только вне установки.
Search covers up to 500 releases. Interrupted transfers restart from the beginning.
Crash leftovers stay hidden and are never treated as verified bundles.

## Повторная локальная проверка 17.12.2026 / Local recheck

Проверена рабочая пара мастера 0.3.3 и кандидата Школьника 5.1.128 из
незакоммиченного дерева. `make all` и `git diff --check` — PASS. Отдельные
тесты release worker (19), package worker (25), повторов GUI (25) и релизной
пары (7) — PASS. Целевая MIPS-сборка из локального кэша и загрузка модуля Lua
в QEMU — PASS; это не аппаратная приёмка.

Статический Windows EXE собран, проверил оба встроенных образа и прошёл три
теста C++: session proof, operation status, firmware action log. Переносимый
ZIP распакован в Windows Temp на машине сборки. `--check-firmware` вернул
код 0, а поставляемый Python принял соседний ZIP 5.1.128 как совместимый
`candidate` и сверил его SHA-256. Хеш локального ZIP:
`18595d9afdbfcfeef918adb07aaf9f30fcfa7b78369967d2a36a46bb0d0c2f93`.
Сборка не публиковалась; к устройствам не обращались. Перед выпуском нужны
проверка окончательных архивов и аппаратная приёмка новых функций.

The 0.3.3/5.1.128 working pair passed host tests, an offline target build,
QEMU Lua loading, static Windows build and unpacked portable archive checks.
The package ZIP is a local candidate from uncommitted sources. No device was
contacted, and final artifact and hardware acceptance remain pending.

## Отдельный стенд, 17.12.2026 / Separate bench

После локальных проверок на TL-MR3020 EU v3.30 с OpenWrt 19.07.9 проверили
обновление 5.1.127 → 5.1.128 из указанного выше локального ZIP через мастер
0.3.3. Перед записью сверили устройство, размеры семи разделов MTD, SHA-256
этих копий и overlay, прочитали все 272 файла архива. Для отката доступен
проверенный ZIP 5.1.127. Откат и чистую установку в этом опыте не выполняли.

Получены `WI-FI VERIFIED` и `INSTALL VERIFIED`. Версия и SHA-256 в отчёте
совпали с выбранным комплектом, службы работали, автозвонки выключены.
Положение, состояние радио и моста LAN читали по SSH примерно каждые 3 с.

| Положение / Switch | Радио и мост / Radio and bridge | LuCI по кабелю / Wired LuCI |
| --- | --- | --- |
| AP | Включено, wlan0 в LAN / On, bridged | Форма входа / Login page |
| WISP | Выключено, клиентов нет / Off, no clients | Форма входа / Login page |
| 3G/4G | Выключено, клиентов нет / Off, no clients | Форма входа / Login page |
| AP | Включено, wlan0 снова в LAN / On, bridged again | Форма входа / Login page |

После возврата в AP владелец подтвердил вход с iPad по Wi-Fi. Телефон
подключился и получил адрес, но страница не открылась. Причина не установлена.

Wizard 0.3.3 upgraded the separate router using the local candidate after
checking seven MTD images and the overlay backup. Services were running and
automatic bells were off. The owner confirmed Wi-Fi sign-in on an iPad.
A phone received a lease but could not open the page. The cause remains unknown.

### N7 — план холодного запуска / Cold boot plan

1. По Ethernet записать версию, громкость, состояние автозвонков и часы.
   Оставить кабель подключённым. На iPad проверить вход в AP.
2. Отключить питание отдельного роутера на 10–15 с и вернуть без Reset.
   Наблюдать за сетью с подачи питания. Дождаться загрузки, проверить новый
   запуск, Ethernet, положение, фактическое радио и повторный вход с iPad.
3. Перейти в WISP, дождаться выключения радио и повторить цикл питания.
   Отдельно записать краткое появление сети при старте и состояние после
   запуска службы. Список сетей iPad может пропустить короткое включение.
4. Сверить громкость, выключенные автозвонки и часы после каждого запуска.
   Вернуть AP, проверить вход. Не запускать звук и не менять время.

Repeat a 10–15 second power cut in AP and then WISP without pressing Reset.
Check wired access, radio state, clock, volume and disabled bells after each
boot. Record any transient SSID separately. An iPad scan may miss brief radio
activity. Return to AP and verify sign-in.

### N7 — результаты / Results

Оба запуска подтверждены сменой идентификатора загрузки. В AP владелец
подтвердил вход с iPad. В WISP после загрузки радио выключено, но при
старте hostapd зарегистрировал AP-ENABLED и через 10 с AP-DISABLED.
Порт wlan0 в LAN передавал трафик примерно с 30-й по 40-ю секунду
загрузки. Вход клиента в этот период не проверялся. Непрерывная блокировка
Wi-Fi вне AP пока не обеспечена. В обоих опытах LuCI вернулась по кабелю,
громкость осталась 100 %, автозвонки выключены, план не применён.
Часы после каждого запуска отставали от показания перед отключением.
После возврата из WISP в AP владелец подтвердил вход с iPad без перезагрузки.

Both boot IDs changed. The iPad could sign in after booting in AP. In WISP,
hostapd enabled the AP for about 10 seconds during startup before disabling
it. Client access during that interval was not tested. Wired LuCI returned,
volume stayed at 100%, bells stayed off and no plan was active. The clock
moved backwards on both boots. Switching back to AP restored iPad access without a reboot.

### N7 — повтор после исправления / Retest after the fix

Мастер 0.3.3 установил поверх прежнего кандидата ZIP 5.1.128 с SHA-256
`85b89fa1a9aff459f1572ba8d766a2400c23fe862f65b7bb08db9e20b6292757`.
Сохранённая сеть не перенастраивалась. Ранняя служба S19 временно отключает
radio0 до S20network. После проверки положения служба Школьника снимает
свою временную правку без сохранения во flash.

На отдельном MR3020 v3 выполнили три холодных запуска WISP → AP → WISP.
Оба журнала WISP начинаются с нулевой секунды и не содержат AP-ENABLED
или перехода wlan0 в forwarding. Радио выключено. В AP точка запустилась
примерно на 30-й секунде, один раз перезапустилась на 41–42-й секунде,
после чего вход с iPad подтверждён. Во всех трёх случаях проводной вход
восстановился, громкость 100 %, автозвонки выключены, активного плана нет,
отложенных изменений wireless нет. Отдельный холодный старт 3G/4G не проверяли.

The wizard reinstalled the candidate without reconfiguring Wi-Fi. Both WISP
boots showed no AP activation in the logs from boot time. The AP boot showed
one transient restart before successful iPad access. Wired access returned
after all three boots. Volume stayed at 100%, automatic bells remained off
and no pending wireless edits remained. A cold boot in 3G/4G was not tested.

**N9 — принято.** Владелец принял однократный перезапуск точки в AP как
особенность 5.1.128. Для этого выпуска исправление и повтор опыта не требуются.
В обоих запусках WISP после исправления точка оставалась выключенной.

**N9 — accepted.** The owner accepted the single access point restart during
AP boot for 5.1.128. No change or retest is planned for this release.
The access point remained off during both WISP boots after the fix.
