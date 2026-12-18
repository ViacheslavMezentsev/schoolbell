# Школьник 5.1.129 · A2 и A3 / Schoolbell 5.1.129 · A2 and A3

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
