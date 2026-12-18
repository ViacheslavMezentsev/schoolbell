# U2 · Школьник и Pages / Schoolbell and Pages · 5.1.131

[TC-197, пп. 4.6.71–4.6.74](../requirements/TECHNICAL_SPECIFICATION.md) · [Исходные замечания / Baseline](ui-5.1.130.md) · [English](#english)

**Проверено локально.** В Chrome на Windows проверены шаблон LuCI с имитацией ответов устройства и собранная версия Pages. На каждой ширине проверены восемь вкладок в двух темах в обоих интерфейсах. Высота окна 900 CSS px. Вложенные разделы раскрыты.

| Ширина, CSS px | Пройдено | Активная вкладка обрезана | Страница шире окна | Размеры 🔊 и 🔔 отличаются |
| --- | ---: | ---: | ---: | ---: |
| 320 | 32/32 | 0 | 0 | 0 |
| 390 | 32/32 | 0 | 0 | 0 |
| 768 | 32/32 | 0 | 0 | 0 |
| 1280 | 32/32 | 0 | 0 | 0 |

1. Перейти на первую вкладку клавишей Home, пройти ленту стрелками вправо и влево. В выбранной вкладке нажать Tab и Shift+Tab. Выбранная кнопка целиком видна с запасом не менее 6 px для контура фокуса. Фокус переходит в панель и возвращается. Отдельный тест `node scripts/test-schoolbell-journal-ui.js` проверяет прокрутку в обе стороны, включая End и Home.
2. Раскрыть «Настройки → Резервная копия». На 320 px при системной полосе прокрутки 15 px ширина поля 231 px, оно внутри карточки. Между кнопками восстановления и проверки 8 px. Chrome может сокращать текст внутри стандартного поля. Переполнения страницы нет.
3. Открыть «Мелодии → Ручная проверка звука». Обе кнопки 48 × 48 px, размер значков 24 px. Доступные имена и подсказки есть, недоступные кнопки различимы и не вызывают событие при проверке click.

Проверены интервалы, отсутствие пересечений элементов управления и поведение панели сохранения при правке и отмене. Дополнительно на ширинах 320 и 390 px пройдены 64 сочетания без системных полос прокрутки и 40 сочетаний для первых пяти вкладок с тестовой пользовательской мелодией. Для её действий подтверждены интервалы 30, 8, 30 px.

Стенды не использовались, звук не запускался. Испытание на физическом телефоне остаётся в U1.

## English

**Local pass.** Chrome on Windows ran all eight tabs in both themes against the LuCI template with simulated responses and the built Pages site. All 128 combinations passed at 320, 390, 768 and 1280 CSS px, with a height of 900 px.

Arrow navigation in both directions kept at least 6 px of clearance for the selected tab’s focus ring. Tab entered the panel and Shift+Tab returned to the tab. The backup picker stayed inside its card with an 8 px gap between wrapped actions. Chrome may shorten text inside the native file picker. Both manual sound buttons measured 48 × 48 px with 24 px icons.

Additional narrow checks passed for 64 combinations without scrollbars and 40 across the first five tabs with a synthetic user track. No hardware or audio was used. Physical phone testing remains open under U1.
