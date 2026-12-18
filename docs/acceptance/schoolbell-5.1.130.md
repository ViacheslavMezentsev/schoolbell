# Школьник 5.1.130 · U4 / Schoolbell 5.1.130 · U4

18.12.2026 · TP-Link TL-MR3020 v3 · OpenWrt 19.07.9 · `b4af1af`

## Обновление рабочего стенда

Перед обновлением с 5.1.129 проверили резервную копию и сверили пакет для отката с установленными файлами. После обновления через opkg все 92 файла совпали с локально собранным IPK 5.1.130. Экспорты Школьника до и после обновления совпали побайтно.

Из 36 проверенных файлов изменился только `automatic.json`. Увеличился служебный счётчик поколения. План, расписания, медиатека, настройки сети и звука сохранились. Автозвонки остались выключенными.

## Сводка «Звонки и режим работы»

При [сбросе на отдельном стенде с 5.1.129](schoolbell-5.1.129.md) поле показывало «Тихий день», а сводка сообщала, что расписание не выбрано. На рабочем стенде с 5.1.130 проверили отображение уже сохранённого значения `fixed_schedule=quiet`.

1. Открыли «Настройки». В исходной сводке видны «Учебный план 2026–2027», громкость 50 % и предзвонок за 2 минуты.
2. В форме выбрали «По расписанию». Поле «Ежедневное расписание» показало «Тихий день». После сворачивания раздела сводка показала «Расписание „Тихий день“» и отметку о несохранённых изменениях.
3. Выбрали «Расписания → Отменить правки». В сводке вернулись исходный календарный план, громкость и предзвонок. Контрольные суммы черновика, применённого плана и настроек звука совпали со значениями до проверки формы.

**U4 пройдена.** Настройки не сохраняли и не применяли. Сброс и повторную загрузку страницы после сброса на 5.1.130 не проверяли. Установку из релизного ZIP через мастер предстоит проверить отдельно.

## English

The working router was upgraded from 5.1.129 via opkg after verifying the backup and rollback package. All 92 installed files matched the locally built 5.1.130 IPK. Schoolbell exports were byte-identical. Of 36 files compared, only the generation counter in `automatic.json` changed. The plan, schedules, media, network and audio settings were preserved. Automatic bells stayed off.

**U4 passed.** With the saved fixed selection already set to `quiet`, switching the form from calendar mode to a daily schedule showed “Quiet day” in both the field and the collapsed summary. Discarding the edit restored the original calendar summary, 50% volume and two-minute pre-bell. Draft, applied plan and sound control checksums were unchanged.

No settings were saved or applied. The original issue was observed during the [5.1.129 reset test](schoolbell-5.1.129.md). Reset and subsequent page reload were not repeated on 5.1.130. Testing the release ZIP with the wizard remains a separate step.
