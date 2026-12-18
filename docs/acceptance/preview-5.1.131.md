# R9 · Школьник 5.1.131 · Setup Wizard 0.3.3

## Локальная проверка

[Описание выпуска](../releases/v5.1.131.md) входит в ZIP. Архив собран из рабочего дерева с параметром `--candidate`. Для публикации нужна новая сборка из принятого коммита.

- OpenWrt 19.07.9, ramips/mt76x8, mipsel_24kc. Целевая сборка через SDK прошла. QEMU загрузил модуль часов в Lua 5.1 (`MIPS_LUA_LOAD_OK`).
- В комплекте 35 IPK, включая Школьник 5.1.131 и модуль часов 1.0.0. Проверены все 58 внутренних сумм, текст заметок и наличие файлов для 12 ссылок в дереве исходников.
- Windows, распакованный [опубликованный мастер 0.3.3](wizard-0.3.3-github.md). Встроенная проверка прошивок прошла. Обработчик `inspect-zip` подтвердил версию и SHA-256 кандидата. Усечённый ZIP отклонён, сохранённый выбор не изменился.

Проверка кнопок G3 относилась к 5.1.128. Для 5.1.131 проверен локальный обработчик. Установку на устройство и скачивание будущего выпуска не выполняли.

## Local verification

The working-tree candidate includes the bilingual release notes. The OpenWrt SDK build and MIPS Lua module load under QEMU passed. The bundle contains 35 IPKs. All 58 internal digests, embedded notes and 12 local link targets were checked.

The published Windows wizard 0.3.3 passed its firmware check. Its packaged ZIP worker accepted 5.1.131, recorded the correct digest and rejected a truncated archive without replacing the selection. G3 covered the GUI with 5.1.128. Rebuild from the accepted commit and verify the downloaded pair and device upgrade before publication.
