# Школьник 5.1.129 · A2–A4 и S3–S4 / Schoolbell 5.1.129 · A2–A4 and S3–S4

18.12.2026 · TP-Link TL-MR3020 EU v3.30 · OpenWrt 19.07.9

## A2 · Подтверждение времени (TC-234)

В журнале рабочего стенда зафиксированы подтверждение NTP, истечение его срока и новое подтверждение.
Первый наблюдатель пропустил переход из-за дополнительного события stratum. Повторный анализ исходных
записей с учётом последнего события подтвердил полный цикл.

На отдельном стенде ПК передавал только пакеты NTP внешнего сервера. Общего доступа в Интернет
у роутера не было. После коррекции даты статус оставался в ожидании до получения stratum 4.
Передачу прервали на 15 мин 18 с. За это время 17 запросов остались без ответа.
Через 6 мин 19 с служба сообщила о потере синхронизации (unsync). После восстановления связи
тот же процесс подтвердил время через 84 с, в данных для интерфейса подтверждение появилось через 102 с.

За время разрыва событий periodic не было. Локальный тест проверил три таких уведомления без
продления подтверждения и переход от 900 к 901 секунде. После опыта исходные настройки NTP восстановлены.

## A3 · Повтор загрузки MP3 (TC-190)

На отдельном стенде соединение HTTP прервали после записи 32 768 из 63 321 байта.
Через секунду при проверке временный файл и блокировка уже отсутствовали. Список и поколение
медиатеки сохранились. Повторная загрузка прошла, SHA-256 скачанного файла совпал с исходным.
После удаления тестовой записи остались все шесть исходных мелодий.

Принудительную остановку обработчика и одновременное восстановление двумя процессами проверили
в WSL. Только один процесс выполнил очистку. При занятой блокировке и неопределённом исходе
декодирования очистка запрещена. Причину исторического инцидента установить однозначно не удалось.

Во время испытаний автозвонки оставались выключенными, громкость не менялась.

## A4 · Отпускание кнопки мыши и начало ручного звонка

Рабочий стенд, AB13X через OHCI, 50 % (−6 дБ), штатная мелодия `test.mp3`.
На одной записи с микрофона (48 кГц) нажатие слышно на 0,494 с, отпускание на 1,539 с,
начало мелодии на 2,458 с. От отпускания до мелодии прошло **919 мс**. Время удержания
кнопки исключено. Начальная пауза файла (около 106 мс) входит в результат.

За начало приняли первые 5 мс устойчивого сигнала выше −45 дБ относительно полной шкалы
в левом канале после фильтра верхних частот 900 Гц. При изменении порога от −51 до −36 дБ
получили 918–925 мс. Это чувствительность одного замера к порогу. Щелчок лишь приближённо
обозначает момент обработки команды браузером. Разброс между запусками, предельная задержка
и точность звонков по расписанию не измерялись.

## S3 · Учёт звонков (TC-210)

После исходной сверки журнал зарегистрировал два ручных запроса и два успешных завершения.
Новых автоматических успехов не было. Счётчик за день остался равен нулю, ожидающих
учёта событий нет. Для A4 получена запись одного из этих звонков.

«Праздники» не вызвали попыток воспроизведения. Затем при закрытых страницах на плане B
прозвучали две разные мелодии. После повторного входа карта за 18 декабря показала 2.
Расписание восстановлено, автомат выключен, громкость не менялась.
[Время, ID и результаты сверки](plan-coverage.md).

## S4 · Перезагрузка через «Систему» (TC-193)

На отдельном стенде подготовили план «S4 Проверка», расписание «S4 Уроки» с отключённой
строкой и пользовательскую мелодию «S4 Время». Исходную копию и копию с тестовыми данными
проверили пробным восстановлением на хосте. Перед перезагрузкой автозвонки были выключены,
громкость составляла 100 %, предзвонок задан за 3 минуты.

В «Настройки → Система» выбрали «Перезагрузить устройство» и подтвердили действие.
После возврата связи изменился идентификатор загрузки Linux. Кнопка «Обновить страницу»
открыла форму входа LuCI. Прежние записи журнала сохранились, добавились
`system_reboot` и `device_boot`. Экспорты Школьника до и после совпали побайтово
(42 742 байта), включая MP3. Исполнитель сохранил ревизию и выбранный план, автозвонки
остались выключенными. Контрольные суммы файлов конфигурации OpenWrt и паролей совпали.

В этом опыте не проверяли остановку уже включённых автозвонков.

## S4 · Сброс настроек Школьника через «Систему» (TC-194)

Перед сбросом экспорт совпал с копией после перезагрузки. В «Настройки → Система»
выбрали «Сбросить настройки Школьника» и подтвердили действие. План и расписание
удалены, применённого плана нет. Автозвонки выключены. Для ежедневного расписания
выбран «Тихий день», для ручного звонка и предзвонка — тестовый звук. Интервал
предзвонка вернулся с 3 до 2 минут. Громкость осталась 100 %, звук разрешён.

После сброса каталог и пользовательский MP3 совпали побайтово с копией до сброса.
Сохранились все 11 записей журнала, добавилась одна запись `system_reset`.
Идентификатор загрузки, адрес LAN, состояние Wi-Fi, часовой пояс и контрольные суммы
конфигурации OpenWrt и файла паролей не изменились. Интерфейс открылся после обновления.

После сверки удалили только добавленную для S4 мелодию. Итоговый экспорт совпал
с исходной копией до S4 (654 байта). Записи об испытаниях оставлены в журнале.

**Наблюдение U4.** В свёрнутом разделе «Звонки и режим работы» отображается
«Расписание „не выбран“», хотя в раскрытом поле и в данных выбран «Тихий день».

## English

**A2 (TC-234).** The working router logged a fresh NTP confirmation, expiry and renewal. The first
observer missed expiry after a second stratum event. Replaying the original samples against the latest
event confirmed the cycle.

The separate router had only an NTP relay through the PC. The Internet probe remained unconfirmed.
A clock step left the status pending until stratum 4 arrived. During a 15 min 18 s interruption,
17 requests went unanswered. The daemon reported unsync after 6 min 19 s. Once the relay resumed,
the same process confirmed synchronization after 84 s. The UI snapshot reflected it after 102 s.
No periodic events occurred during the outage. Local tests covered three periodic callbacks without
renewal and the 900/901 second boundary. The original NTP settings were restored.

**A3 (TC-190).** The HTTP connection was reset after the separate router wrote 32,768 of 63,321 bytes.
One second later the partial file and lock were gone. The list and generation were unchanged.
Retry succeeded and the downloaded file matched the original SHA-256. Removing the test entry
left all six original melodies. WSL tests covered a killed uploader and two competing recovery
processes. Only one performed cleanup. Busy locks and uncertain decoder outcomes prevented cleanup.
The cause of the historical incident remains unconfirmed.

Automatic bells stayed off and volume was unchanged throughout the tests.

**A4.** On the working router with AB13X over OHCI at 50% (−6 dB), one microphone recording
captured the press at 0.494 s, release at 1.539 s and melody onset at 2.458 s.
The **919 ms** release-to-sound interval includes about 106 ms of leading silence in `test.mp3`.
The release sound approximates the browser click. Onset required 5 ms above −45 dBFS
on the 48 kHz left channel after a 900 Hz high-pass filter. Changing the threshold from
−51 to −36 dBFS yielded 918–925 ms on this recording. This does not measure run-to-run
variation, worst-case latency or scheduled bell timing.

**S3 (TC-210).** Two manual requests completed successfully. No automatic successes
were logged. The daily count remained zero with no pending updates. One of these bells
was recorded for A4. The empty holiday produced no attempts. Two distinct
automatic bells on B were audible with management pages closed. The reopened map showed
two for December 18. The schedule was restored, automatic bells were off and volume was
unchanged. See the [timing and playback checks](plan-coverage.md).

**S4 (TC-193).** On the separate router, both the original and seeded backups passed a
host restore test. The seeded plan referenced a schedule with a disabled row and a user
MP3. Automatic bells were off, volume was 100% and the pre-bell interval was three minutes.
After confirmation in Settings → System, the Linux boot ID changed. Refresh opened the
LuCI login form. Previous journal entries remained, followed by `system_reboot` and
`device_boot`. The two 42,742-byte exports matched exactly, including audio. The worker
retained the selected plan and revision. OpenWrt configuration and password file checksums
matched. Automatic bells stayed off. This run did not test stopping active bells.

**S4 (TC-194).** Reset through Settings → System cleared the schedules and plans, including
the applied plan. Automatic bells stayed off. The daily selection returned to Quiet day,
both sounds to the test tone and the pre-bell interval to two minutes. Volume remained
at 100% with mute off. The media catalog and uploaded MP3 matched byte for byte. All 11
journal entries survived and one `system_reset` entry appeared. The boot ID, LAN address,
Wi-Fi state, time zone, OpenWrt configuration and password file checksums were unchanged.
After removing only the S4 track, the final export matched the original 654-byte backup.
The test history was retained. The collapsed settings summary incorrectly reported no
selection while the field and the saved data both indicated Quiet day (U4).
