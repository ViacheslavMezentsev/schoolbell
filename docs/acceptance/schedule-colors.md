# S5 · Цвета расписаний / Schedule colors

[TC-195, пп. 4.6.64–4.6.66](../requirements/TECHNICAL_SPECIFICATION.md) · 5.1.130 · `make all`

## Локальная проверка

1. В Pages экспортирован план на 17 дней. Первым 16 дням назначены разные расписания с номерами цветов от 16 до 1. Обратный порядок позволяет заметить перенумерацию по позиции. Последний день тихий.
2. Проверены чтение файла `.sbp` и предпросмотр в Pages. Тот же файл импортирован через Lua 5.1 в локальное хранилище Школьника. При импорте ID расписаний могут измениться. Проверяли, что ссылка каждого дня ведёт к правильному имени и числовому цвету.
3. После повторного чтения создана резервная копия и восстановлена в другом пустом хранилище. Содержимое черновика совпало полностью, включая ссылки на расписания. В модели интерфейса цвета всех 16 дней совпали с таблицей ТЗ. Тихому дню цвет палитры не присвоен.

## Обе темы в Chrome

Локально проверены шаблон LuCI с исходными стилями и скриптами Школьника и сборка Pages. Вместо ответов роутера использована локальная модель с сохранением в браузере. Стенды не использовались.

- В светлой и тёмной темах сверены снимки и координаты кнопок. Во всех 40 проверках сетки было четыре ряда по четыре кнопки без пересечений. Все 16 номеров, CSS-имён и цветов совпали с ТЗ. Минимальный контраст цифр по вычисленным стилям составил 4,85:1 при пороге 4,5:1.
- В каждом варианте создали расписание, выбрали цвет 16 и сохранили. Копия получила первый свободный цвет. Для неё выбрали 12 и удалили оригинал. После сохранения и перезагрузки страницы копия сохранила 12. У остальных расписаний цвета не изменились. Сверены числовые значения, выделение в палитре и индикатор в списке.
- В обоих интерфейсах открыли восстановленный черновик из предыдущего опыта. Все 16 дней сохранили цвета в обеих темах. У 17-го дня осталась подпись «Тихий день» и нейтральный фон (`#FFFFFF` или `#161B22`).

Повторяемая часть в `make all` проверяет логику редактора в обоих вариантах через `scripts/test-schoolbell-routes.js`, включая повторное использование освободившегося цвета. Снимки, геометрия и вычисленные стили проверены отдельно в Chrome.

## English

The Pages exporter produced a 17-day plan with color IDs 16 through 1 in reverse order and a final quiet day. The test checked the decoded file and preview, then passed the same file to the Lua 5.1 importer on the host. Each day resolved to the expected schedule name and numeric color even when import assigned new schedule IDs.

After reopening the store, the test exported a backup and restored it into an empty store. The entire saved draft matched, including schedule references. The UI model rendered the 16 expected colors from the specification and kept the quiet day outside the palette.

Chrome ran the LuCI template with the original Schoolbell assets and the built Pages site locally, using browser storage in place of a router. Screenshots and 40 geometry checks confirmed a 4×4 grid in both themes. All 16 CSS names, numbers and colors matched the specification. Minimum computed contrast was 4.85:1 against a 4.5:1 requirement.

In all four combinations, the original used color 16. The copy received the first free color, then kept the manually selected color 12 after deleting the original, saving and reloading. The other IDs, palette selection and selector indicators remained consistent. The restored calendar showed all 16 colors and a labeled neutral quiet day in both themes.

`make all` covers editor behavior in both builds, including reuse of freed colors. Screenshots, layout and computed styles were checked separately in Chrome. No hardware was used.
