# S1 · Выбор и исполнение плана / Plan selection and execution

18.12.2026 · [ТЗ, пп. 4.6.85–4.6.88](../requirements/TECHNICAL_SPECIFICATION.md) · [A4 и S3](schoolbell-5.1.129.md) · [English](#english)

Сверка для 5.1.129. TC-207–TC-209 проверены локально. Проверка S3 по TC-210 завершена на рабочем стенде. Ниже перечислены отдельные
проверенные условия. Сверка кода показывает, где реализована проверка, но сама по себе
не подтверждает её выполнение. Стендовые результаты относятся к указанным версиям.

## TC-207 · Выбор и границы

- **Локально.** [Контекст и события](../../tests/test_automatic.lua) различают дату в A вне выбранного B,
  назначенное пустое расписание, неназначенный день и отсутствие выбора. Для диапазона
  31 декабря – 1 января проверены оба края и тишина после конца. [Предпросмотр](../../tests/test_annual_editor.lua)
  проверяет соседние планы и предзвонок через полночь. [Календарный эталон](../../tests/test_automatic_oracle.lua)
  сверяет 15 основных и 6 предварительных событий по времени и ID мелодии.
- **S2, выбор сохранён.** В локальной сборке Pages в Chrome выбрали B и постоянное расписание
  «Короткие уроки». В A изменили название и назначили на один день «Экзамены», затем перешли в режим «По расписанию» и обратно.
  После каждого из четырёх сохранений перезагрузили страницу. Выбор B, имя A и постоянное
  расписание совпали с сохранёнными данными. Применения и запуска не было.
  [Тест интерфейса](../../scripts/test-schoolbell-routes.js) проверяет отправленный черновик и новую
  страницу, [тест Lua](../../tests/test_schedule_store.lua) — сохранение и чтение в изолированном хранилище.
- **S2, границы проверены локально.** В [контрольном календаре](../../tests/selected-plan.json)
  у A есть два звонка 30 декабря. При выборе B оба исчезают. В B с 31 декабря по 3 января
  включительно основные звонки в 00:03 и 08:30 приходятся на 31 декабря, 1 и 3 января.
  Единственный предзвонок в 23:58 31 декабря относится к 00:03 1 января. Предзвонки
  накануне начала B и в тихий день 2 января исключены. 4 января событий нет.
  [Исполнитель](../../tests/test_automatic_oracle.lua) за шесть модельных суток с шагом в секунду
  выдал все семь событий один раз каждое. Сверены время, тип, дата основного звонка,
  идентификаторы расписания, строки и мелодии. Звук не запускали.
  [Предпросмотры Pages и Lua](../../scripts/test-site-demo.js) совпали по всем полям.
  Повторить из корня проекта в WSL можно двумя командами.

  ```sh
  export LUA_PATH="$PWD/src/lua/?.lua;$PWD/vendor/?.lua;;" TZ=UTC
  lua5.1 tests/test_automatic_oracle.lua && SCHOOLBELL_LUA=lua5.1 node scripts/test-site-demo.js
  ```

## TC-208 · Остановленный A и сохранённый B

- **Локально.** [Хранилище](../../tests/test_automatic.lua) возобновляет остановленный снимок при более
  новом черновике, отклоняет неверную ревизию и поколение. [Интерфейс](../../scripts/test-schoolbell-routes.js)
  проверяет явное применение, возобновление без потери правок и отсутствие свежего подтверждения.
  [Статус](../../tests/test_automatic_status.lua) проверяет срок действия и смену загрузки.
- **S2, проверено локально.** В Chrome открыли две страницы Pages в отдельных фреймах
  с общим хранилищем. Остановили «Учебный пример 2026» (A), сохранили «Экзаменационную
  неделю» (B). Интерфейс предупредил о расхождении и назвал A. Кнопка в шапке возобновила
  A, явное применение B сохранило включённое состояние. Вторая страница обнаружила изменение
  черновика до отправки команды. При прямой отправке старого применения получен
  `draft_conflict`, B продолжил работу с прежним поколением. После остановки B старое
  возобновление A вернуло `active_conflict`, автозвонки остались выключенными.
- [Тест Pages](../../scripts/test-site-demo.js) дополнительно отклоняет старое сохранение и
  проверяет переход B из «Вне дат плана» в день с расписанием в полночь.
  [Тест интерфейса](../../scripts/test-schoolbell-routes.js) проверяет отмену без отправки,
  смену подписи по данным исполнителя и «Нет свежих данных» через 15 секунд без подтверждения.
  [Тест Lua](../../tests/test_automatic.lua) сверяет события обоих снимков и неизменность
  файла исполнителя при отказе в применении. Использованы изолированное хранилище и модельные
  часы. Работа физического устройства и одновременная запись из двух процессов не проверялись.

## TC-209 · Ссылки и перенос

- **S2, проверено локально.** [Редактор](../../scripts/test-schoolbell-routes.js) показывает
  «Выберите план» в календарном режиме без планов и для старого года без выбора.
  При открытии данные не переписываются. Сохранение выбора не запускает звонки.
- [Хранилище](../../tests/test_automatic.lua) отклоняет применение без выбора и возобновление
  старого снимка без ID даже после сохранения B. Нужно явно применить B.
  Переименование сохраняет ID. После выбора A удаление B запрещено, пока на B ссылается
  остановленный снимок. После применения A удаление проходит. Неизвестный ID отклоняется
  при сохранении. При чтении повреждённой ссылки требуется восстановление, исходные данные
  и снимок исполнителя остаются без изменений.
- [Резервные копии](../../tests/test_backup.lua). В контрольной копии формата
  `schoolbell-backup/1` сохранился год без выбора, в `schoolbell-backup/2` — ID второго плана.
  При неизвестном ID с корректными контрольными суммами восстановление отклонено.
  Повторный экспорт заполненного хранилища побайтово совпал с исходным.
- **Совместимость с 5.1.75.** На хосте экспортёр из коммита `9146c34` создал копию
  формата 2 с двумя планами без выбора, расписанием, настройками звука и MP3.
  После восстановления в 5.1.129 повторный экспорт совпал побайтово (26 587 байт).
  Автозвонки выключены, применение без выбора отклонено.
- [Импорт](../../tests/test_plan_import.lua) добавил третий план без изменения A и B,
  выбранного B, постоянного расписания и его содержимого. Автозвонки не запустились.

## TC-210 · Звук и счётчик

| Подтверждено | Граница проверки |
| --- | --- |
| [5.1.108 и полный день](../archive/TODO_ARCHIVE.md) — обе пары слышны в двух режимах, счётчик 0 → 2 → 4. В отдельном опыте за день зарегистрирован 21 успех. | Слышимость каждого из 21 событий не проверялась. |
| [5.1.120](ACCEPTANCE_RUN.md) — при закрытых страницах слышны предзвонок и основной в 19:42 и 19:43. Журнал подтвердил обе пары запросов и завершений, счётчик 4 → 6. В другом опыте ошибка без карты не увеличила счёт. | В снимке один план. Для обоих событий задана одна мелодия. Журнал содержит тип и срок, без ID аудио. |
| [5.1.129](schoolbell-5.1.129.md) — два ручных успеха, за день 0 → 0. [Тест счётчика](../../tests/test_bell_metrics.lua) учитывает только успешные автоматические звонки. | Акустическая запись есть для одного ручного звонка. |

**S3, пустое расписание проверено на рабочем стенде 5.1.129.** На текущую дату вместо
«Будней» назначили «Праздники» без строк. Время сверили с ПК, свежего подтверждения NTP
не было. С 15:35:49 до 15:37:14 UTC+5 журнал зарегистрировал только включение и выключение
автомата. В 21 наблюдении исполнитель работал с признаком `empty` без текущего и следующего
события. Счётчик за день остался 0. Интервал охватил две границы минут после окончания
обычных уроков. Восстановлены «Будни» и исходный снимок, автозвонки выключены, громкость
не менялась. Экспорты до и после проверки совпали побайтово.

**S3, пара на выбранном B.** На рабочем стенде 5.1.129 временно ограничили A предыдущим
днём и выбрали B на 18 декабря. Перед запуском сверили часы с ПК (расхождение менее 4 с,
без свежего подтверждения NTP) и SHA-256 файлов мелодий. Пользователь закрыл страницы
управления и подтвердил на слух два разных звонка. Время указано для UTC+5.

| Событие | ID и мелодия | Запрос | Успешное завершение |
| --- | --- | --- | --- |
| Предзвонок | `test` · тестовый звонок | 15:48:00 | 15:48:04 |
| Основной | `0` · «Время» | 15:49:00 | 15:49:11 |

У обоих событий ID в состоянии исполнителя `playing` совпал с предпросмотром.
Журнал подтвердил план B, вид события, срок, запрос и завершение. Время запроса
не измеряет акустическую задержку. Счётчик вырос с 0 до 2. После повторного открытия
пользователь подтвердил на карте 2 автозвонка за 18 декабря. В 15:49:21 автомат остановлен.
Восстановлены исходная ревизия, полный диапазон плана, «Будни» и остановленный снимок.
Громкость осталась −6 дБ. Экспорты до и после опыта побайтово совпали.

## English

Review for 5.1.129. TC-207 through TC-209 passed locally. S3 for TC-210 passed on the working router. The linked local tests and historical
device runs above cover individual conditions. Coverage and next steps follow.

- **TC-207.** Local tests cover plan context, range edges and midnight previews. In Chrome, the
  local Pages build retained B and the fixed schedule through four saves and reloads, including
  renaming A, changing a day in A to the exam schedule and switching modes twice. Separate JS and Lua tests verified the draft and storage.
  With B selected, Pages and Lua previews matched exactly. The worker admitted six main bells
  and one pre-bell over six simulated days. Both endpoints were included. The December 31
  pre-bell at 23:58 belonged to January 1 at 00:03. There were no events on the scheduled
  A-only date, the quiet day or the day after B. No device or audio was involved.
- **TC-208.** Two local Pages frames in Chrome shared storage. The UI warned about the
  mismatch and named stopped A. Resume kept A despite saved B. Explicit Apply switched to B
  while running. The stale page detected the newer draft before sending. Delayed apply and
  resume requests failed without changing B or its generation. Automated tests also covered
  stale saves, cancellation, midnight, header expiry at 15 seconds and the Lua worker's
  event lists. These tests used local simulations and ordered requests, without hardware
  or simultaneous writes from separate processes.
- **TC-209.** Empty calendars and legacy snapshots required explicit selection and application.
  Renaming B kept its ID. Removing B required releasing both saved and applied references.
  Unknown IDs failed without replacing existing data. Backup format 1 retained an unselected
  year and format 2 retained the selected plan. A separate format 2 backup produced by the
  5.1.75 exporter (`9146c34`) with two plans, settings and audio round-tripped byte for byte
  through 5.1.129. Importing another plan preserved both plans, selected B and the fixed
  schedule. Neither restore nor import enabled automatic bells.
- **TC-210.** Earlier runs confirmed audible pairs, a two-count increase with pages closed,
  21 logged successes in a day and exclusion of an audio failure. Two manual successes on
  5.1.129 left the daily count at zero. On 5.1.129 an assigned empty holiday produced no requests across two minute
  boundaries after regular classes. The count stayed at zero. Time was checked against the PC
  without fresh NTP confirmation. After restoring the original schedule both exports matched
  byte for byte, automatic bells were off and volume was unchanged.
  With management pages closed and B selected among two plans, the user heard two distinct
  bells. The worker confirmed IDs `test` and `0` during playback. Requests at 15:48:00 and
  15:49:00 completed at 15:48:04 and 15:49:11 (UTC+5). The count rose from zero to two.
  The user confirmed two on the reopened December 18 map. The original plan and stopped
  snapshot were restored, exports matched byte for byte and volume stayed at −6 dB.
