# Schoolbell user guide

[Metrics and simulator](#metrics-resources-and-the-pages-simulator) · [Installation from a release](../GETTING_STARTED.en.md)

In 5.1.27, Media → Add melody creates an entry; selecting an existing entry replaces its file while preserving references. New MP3 files are limited to 64 KiB. Free space appears in the header and Media. From 5.1.31, the journal is bounded only by 32 KiB; age and clock changes do not remove entries.


5.1.22 (host): device local time HH:MM is right-aligned above the CPU bar; uptime is below (page age in Pages). Reuses existing clock polling and hides stale time. Default idle logout is 30 minutes; existing choices are preserved. Major section gaps are aligned and the bell-delete cross enlarged. Pages synchronized; this version is not installed on the device.


5.1.13: compact sound-status/diagnostics row removes the empty header gap. Status and draft notices are grouped above the tabs, both with a Details hint. Only lower CPU tick labels were removed; percentage and colors remain. Feedback credits author Vyacheslav Mezentsev and co-author Codex (OpenAI). Pages shares the layout; no device installation.

5.1.12: automatic status reads no longer revalidate an unchanged plan. After full validation, the worker publishes a private RAM snapshot bound to the exact active-file bytes and current boot. GET compares bytes; a mismatch, age over 40 s, damaged snapshot or installation/restore operation cannot confirm readiness. Validation on changes/application and playback admission remains. No additional HTTP requests or flash writes. Pages keeps the shared interface and does not simulate hardware latency. This stage does not update the installed package.


5.1.9: the collapsed draft panel matches the upper status panel: theme background and a yellow left border. The heading reads “Музыкальный настраиваемый звонок”.


The Draft panel starts collapsed. Click its summary to see the active-plan comparison and save/apply controls. Yellow reminds you that saving does not enable bells. Browser playback uses the viewing computer/phone; Shkolnik speaker playback uses the speakers connected to Shkolnik.

## When a problem occurs

Use Resolve problem in the header. The panel explains the latest confirmed state. Read status again never repeats commands or replaces edits. Suggested actions open the relevant section; saving and enabling remain separate actions. An expired session offers sign-in.

No fresh data means no current module response, not a confirmed Wi-Fi failure. Details show whether the saved and working copies match. For recurring problems, open the journal and feedback. Time protection and locks are never automatically cleared.

Calendar months run consecutively across year boundaries. Longer plans use pages of 12 months with previous/next buttons. Navigation does not require saving.


After session loss, sound and automation controls are disabled and the status panel requests login. This does not mean the service stopped. An unconfirmed logout does not prove the server session ended: sign in normally and retry logout after connectivity returns.

The header contains compact Login/Logout controls, with no visible countdown. Idle duration is under Settings → Interface (1–120 minutes, default 15); it is a running-page timer, not LuCI server policy. Polling does not renew it. Logout does not stop automatic bells. General is the first section in Settings. Header labels are hidden by default. Use General settings to show them. The preference is saved in this browser.
Login uses the same tab. Before navigation, the unsaved draft is temporarily stored in this tab’s sessionStorage (32768 characters, up to 8 hours, no password/token); storage failure cancels navigation. The same user gets the edits back automatically, without writing them to the router. A changed server revision requires reconciliation. This is not a backup: closing the tab, clearing browser storage, expiry or another user can lose edits; selected upload files are not transferred.


The first **Cheat sheet** tab groups instructions under General, Interface, Plans and schedules, and Sound and melodies. All four sections start collapsed. The tab opens by default; the last tab is remembered within the same session.

[Русский](USER_GUIDE.md)

For **schoolbell 5.1.0** (host checks, no installation), dated 2026-10-26.
not the public mockup. Supported fixture: OpenWrt 19.07.9, TL-MR3020 v3.30 and USB
audio. An administrator installs the equipment and [package](../architecture/PACKAGING.en.md).
Individual functions have been tested; full endurance, cold-start and power-loss
acceptance remains pending. See the [acceptance programme](../acceptance/ACCEPTANCE.en.md).
Russian button labels below match the current UI.

The + button in a bell row inserts a new bell immediately after it and focuses its time. The ▲/▼ arrows move the entire row without changing bell times. Delete all bells clears the selected schedule after confirmation while retaining the schedule itself. These actions edit the draft; saving is explicit and the active plan does not change automatically.

## 1. Open the module

Join a network that can reach the router. Obtain its address and login from the
administrator. Open `http://<router-address>/cgi-bin/luci/admin/schoolbell` and use
normal LuCI login. Use HTTPS only when configured. Never enter router credentials
into the public Pages demo; it does not control your device.

Top controls are «Без звука» (Mute), «Подать звонок» (manual bell) and theme.
Click the status header to collapse details. It shows mode, versions, router/browser
time and executor countdown, not unsaved changes. The countdown currently covers
only today; a dash says nothing about tomorrow's assignments.

Tabs: «Календарь» assigns dates; «Расписания» edits rows; «Предпросмотр» previews
the draft; «Мелодии» manages audio; «Настройки» controls time/mode/backup;
«Журнал» shows recorded events; «Обратная связь» explains reporting issues.

## 2. First test

1. In Settings, check school timezone and router date/time. Ask the administrator
   to correct wrong time before continuing.
2. Check the device date and time in the expanded header.
3. Create a schedule with an enabled test-melody row a few minutes after current
   router time. Disable preliminary ringing for this test.
4. In Settings select «По расписанию» and that schedule, then «💾 Сохранить настройки».
5. Preview today and check there are no unsaved changes.
6. Click «Применить сохранённый черновик», confirm, start Automatic bells in the header, and ensure Mute is off
   and the executor permits ringing. Use a short melody and low speaker volume.
7. After the test click «Отключить автозвонки». The schedule remains saved.

Fixed mode repeats daily, including weekends. Use the annual plan for differing days.

## 3. Edit schedules

Select a schedule or «+ Создать», set a name and palette color. «+ Добавить звонок»
adds a row: local school time HH:MM, main melody, enabled flag and preliminary flag.
The preliminary melody and common offset of 1–10 minutes are in Settings.
An empty schedule is silent. «Копировать» makes a variant. Remove calendar/fixed
references before deleting a used schedule. Annual and fixed references block deletion until explicitly replaced. Draft edits do not alter the active copy. «Очистить строки» clears draft rows.

Avoid two events at the same minute, including preliminary bells: the current
executor rejects such a day, rather than queuing melodies. Save edits, then separately
apply them if they should change working bells.

## 4. Paint the calendar

Choose a plan or Create Plan in Calendar. Enter its name and inclusive start/end dates,
then apply them to the draft. Ranges cannot overlap; new dates are quiet. Paint with
schedule colors; View Day never edits. Previous/next month pages navigate within the plan without
changing boundaries. Save the draft, select Calendar Plan mode in Settings and save;
activation remains separate. Resize preserves assignments by date and confirms loss.
Copy requires new dates and warns that day-offset copying may change weekdays.
Delete preserves schedules/media; removing the last annual plan explicitly switches
the draft to Fixed/Quiet. Unassigned dates/gaps are quiet, with no annual repeats.

Preview includes unsaved draft edits. It is not the active plan or proof of valid
time/audio; it does not check timezone transitions or execution readiness.

## 5. Save versus enable

| Action | Meaning |
| --- | --- |
| Editing | Changes remain in the browser |
| «Сохранить черновик» / «Сохранить черновик на роутере» | Persist the draft without replacing the active copy |
| «Загрузить сохранённое» | Reload saved data; unsaved work may be lost |
| «Применить сохранённый черновик» | Explicitly activate the saved copy after confirmation |
| «Отключить автозвонки» | Disable automatic bells without deleting the plan |

Read the separate draft and active-plan lines. If saving fails, your edits stay in the browser. Choose Discard edits and confirm to load the saved draft. Once enabled, bells work with the browser
closed. Missed bells are not replayed. Use Mute for urgently stopping current sound;
disabling automatic bells alone does not prohibit manual ringing.

## 6. Manual sound and volume

«Подать звонок» plays one manual bell through router speakers, using the melody
selected and saved in Settings. It is unavailable while Mute is enabled.
Mute blocks router output and requests stopping the current player. Wait for
confirmation; a lost response does not establish that sound stopped. Unmute never
catches up. Stop browser audio through its own player controls.

The two test routes in «Мелодии → Ручная проверка звука» both use the bundled test
file immediately, independently of draft rows. The browser route sounds on your
computer/phone/tablet; the router route sounds through USB audio and school speakers.
For another melody use «В браузере» in its table row.

Select router volume and «Применить громкость». Volume uses whole percentages, for example 25% or 100%. Rounded 0% means minimum; use «Без звука» to mute. It affects the next manual/test/automatic bell,
not the one already playing. Browser volume belongs to your device. Successful
player completion does not prove that speakers/amplifier have power.

## 7. Upload melodies and check space

If the connection drops, wait a few seconds and refresh the melody list. If the file is missing, upload it again. If the library is still busy, let playback or other operations finish before retrying.

Bundled melodies cannot be replaced or deleted. New user MP3 files are limited to
**64 KiB (65,536 bytes) and 60 seconds**. Existing files and backups remain readable.

1. Disable automatic bells.
2. Open Melodies and choose Add melody or an existing melody to replace.
3. Select an MP3 and enter its title.
4. Click Upload or Upload and replace, confirm, and wait for the result.

Replacement preserves schedule references. The × button in the Delete column is
available only for unused user melodies. Remove references from schedules, manual
bell and pre-bell settings and save; the applied plan must also stop referencing it.
Unsaved changes block deletion. Bundled melodies have no delete button.
A previous copy may remain temporarily for recovery after deletion.

The list and free space refresh when opening the tab and after upload/deletion.
Refresh list retries after a connection error or changes from another browser.
The persistent storage bar is blue up to 75%, yellow above 75%, red above 90%.
Actual usage is separate from the required system reserve and temporary copy space.
Uploads are rejected when space is insufficient.

## 8. Timezone and verification

Automatic bells are off after a router boot. Check the device date and time in the expanded header. Use Settings → Date and time to correct the zone or set the time from your browser. Use Automatic bells to start the applied plan. Restarting the service in the same boot preserves its state. Setting the clock preserves the switch and missed bells are not replayed.

## 9. Backup, restore and transfer

Before major edits, upgrades or replacement: disable automatic bells, save the draft,
then Settings → Backup → «Скачать резервную копию». Verify the .sbb download and keep
dated copies on your computer.

The archive contains saved settings/schedules/year assignments, named user MP3,
Mute and volume. It excludes unsaved changes, automatic authorization, journal,
network/passwords, clocks/NTP and time trust. Bundled melodies belong to the package.
Timezone is checked on restore, not automatically installed from the archive.

Choose a trusted .sbb, click «Восстановить» and confirm. This replaces the whole saved
plan and user library; it is not a merge. After reload automatic bells remain off.
Review dates/schedules/files/volume/time before enabling.

A new device needs a compatible module, dependencies/bundled melodies and the same
school timezone. Independently verify its time and audio after import. Network and
credentials are not cloned. If the response is lost, «Проверить состояние» first;
use «Продолжить прерванное восстановление» when offered. Do not blindly repeat the
import or delete service files yourself.

## 10. After a power outage

The short checklist is one click away under **Troubleshooting** in the device
interface, including when Internet is unavailable. The
[Pages guide](https://viacheslavmezentsev.github.io/schoolbell/guide.en.html#after-power-loss)
has the same steps when the site is reachable.

1. Wait for Shkolnik to boot and sign in. If Wi‑Fi is unavailable, connect a
   computer by cable, using a USB–Ethernet adapter if needed.
2. Compare the date and local time in Metrics with a phone or computer. If
   incorrect, first check the phone/computer clock, then open Settings → Date
   and time. Set time from browser, confirm, refresh and compare again.
3. Check that the intended plan is applied and sound is allowed. If no plan is
   applied, apply the saved plan in Settings.
4. Press Automatic bells in the header and wait for Enabled. If it fails, leave
   bells off and open Troubleshooting and Journal.

Missed bells are not replayed. Without an RTC or external synchronisation, time
may be wrong after a full power outage. Boot is recorded in the journal.

With clock enforcement enabled, even a service restart within the same boot
requires renewed confirmation. With enforcement explicitly disabled, a service
restart in the same boot/timezone can preserve the previously enabled plan;
a new boot or timezone mismatch still blocks it. Installation, upgrade, rollback
and restore leave automatic bells off. Unattended recovery after power loss is
not supported yet.

## 11. Troubleshooting

| Symptom | Action |
| --- | --- |
| Save disabled | Wait for data and check there are edits; read the adjacent message |
| Enable disabled | Save/reconcile the draft; the public demo cannot enable a real router |
| Unknown Mute / disconnected | Wait for refresh, check router reachability and LuCI login; do not assume the last action succeeded |
| Busy | Wait, stop browser listening and reread state. Persistent busy needs administrator help, not lock deletion |
| Unknown outcome | Inspect state/list/title/revision before retrying upload, restore or ringing |
| No sound | Distinguish browser/router, check Mute, volume, speaker power/cable; for automatic bells also time, active plan/date and enabled row |
| No next bell | Check mode/today/active copy; countdown currently covers today only |
| Device booted | Check the local time, then start automatic bells |
| MP3 will not fit | Use a shorter/more compact MP3; allow for reserve and temporary copies |
| Bad backup/storage error | Keep bells off; check archive, compatibility and timezone; contact administrator for storage failures |
| Old UI after upgrade | Save needed edits, then Ctrl+F5; reload normally on mobile |

## 12. Journal and feedback

Use «Обновить журнал». Table times are UTC; rotation discards older entries, so this
is not permanent history. Full core system-event subscription is still pending.
Player success does not confirm audible sound.

Feedback links to the [project repository](https://github.com/ViacheslavMezentsev/schoolbell). Search [schoolbell Issues](https://github.com/ViacheslavMezentsev/schoolbell/issues) or use the bug/feature forms, which also link to the RU/EN guides. Include the Schoolbell version,
equipment, steps, expected/actual result and exact error/operation ID. Attach a
screenshot or short log only after removing credentials/tokens/personal data.
GitHub submission requires Internet/account and is performed by you, not automatically.

## Auto bells in the header (5.1.3)

The button stops or resumes the **previously applied plan**, without applying saved or unsaved draft changes. First apply a checked, saved draft in Settings. With no applied plan the header takes you there. Stop retains that plan; missed bells are not replayed. It also stops an automatic bell already playing; manual sound is controlled separately by the sound-mute button. The worker stays running for status reporting.

The badge below the button is green for confirmed operation, yellow for off/muted/waiting, red for blocked/error/no connection. Text accompanies every color. A command acknowledgement is not a running-status confirmation. After a connection loss, wait for status rather than clicking repeatedly. Time checks and media admission still apply. Pages shows “Демо” and does not play scheduled audio.


The Journal shows 20 entries per page. Errors toggles red error records; Copy copies all loaded history regardless of filter or page. Timestamps use Shkolnik’s current timezone and UTC offset, not the phone’s timezone. History is bounded by 16 KiB and 7 days: old records are hidden on reads and physically pruned on append. This is not a guaranteed week-long archive: size rotation may remove records sooner. Incorrect clocks affect age calculation. The mute button keeps a compact label; color and icon indicate the enabled state.

## Temporary contention and backup time

Draft reads retry temporary contention a bounded number of times. After failure use Retry read; to reload an open draft use Discard edits and confirm replacement. Saves never replay automatically. Do not remove locks manually.

A separately powered Modbus RTC board is proposed for future post-reboot time recovery; it is not implemented. Discovery does not establish trust. Freshness/health checks, explicit trusted-source selection and separate permission to resume the previously applied plan are required. A backup battery/UPS can power the device and speakers, but has finite capacity; it neither verifies clock accuracy nor replaces an RTC after full power loss. Power compatibility and runtime need validation on the actual setup.

## Moving selected calendar plans

5.1.21 adds [device .sbp export with all dependencies](../formats/PORTABLE_PLAN_EXPORT_DEVICE.en.md). On the destination, use [preview and add-only draft import](../formats/PORTABLE_PLAN_IMPORT.en.md). This does not replace a full .sbb backup or enable automatic bells.

In Schedules, Preview offers 🔊 browser playback and 🔔 Shkolnik speaker playback of the melody currently selected in that row, even before saving the draft. Speaker playback requires confirmation and respects mute; it does not enable automatic bells. Pages provides browser playback of bundled melodies only. The red × in Delete removes the draft row.

In 5.1.31, click each settings heading to expand its section. Enabled/pre-bell switches are off on the left and on on the right. The automatic bell icon shows the applied mode, not the unsaved draft.

## System

Expand System in Settings. The first click prepares confirmation; only Confirm
starts the operation. Cancel leaves settings unchanged.

- **Reboot device:** the interface becomes temporarily unavailable. Data is retained,
  automatic bells are disabled. Wait about a minute and reload the page.
- **Reset Schoolbell settings:** schedules and plans are removed; manual/pre-bell
  sounds return to the test melody, pre-bell to 2 minutes, volume to 100%, time
  checks on and automatic bells off. User melodies and the journal are retained.
  Network, OpenWrt password, clocks/NTP and timezone remain unchanged. Reload after
  success; unsaved edits in this browser are discarded and idle logout returns to 30 minutes.

If a response is lost, check state before repeating. Commands are never replayed
automatically. An interrupted reset can be completed by explicitly confirming
reset again. Both hardware operations are disabled in the demo.

In Melodies, + above the table opens the add form. The `*` button on a user melody opens replacement for that entry, retaining schedule references. Choose an MP3, review its title and confirm the upload. Bundled melodies cannot be replaced; deletion restrictions are unchanged.

To rename a user melody, select `*`, edit the title and select ✓ Save title without choosing an MP3. Automatic bells must be off. The file and schedule references remain unchanged. To replace the audio, choose an MP3 and use the separate upload button.

Below Audio, the header shows the physical switch position and current device IP. Position updates on the next poll, usually within 15–16 seconds; it does not mean that the corresponding network profile is applied. On MR3020 v3, AP permits only Wi-Fi already configured and enabled in OpenWrt. WISP and 3G/4G turn the radio off; Ethernet remains available. An unreadable switch also turns Wi-Fi off. Settings → Wi-Fi access lets you set the network name and password and enable or disable Wi-Fi in AP. The expanded section also shows the device LAN MAC used for the Schoolbell-XXXX suffix; this is not the access point BSSID. Its collapsed heading shows the SSID and actual radio state on the right; the values refresh while the page is open. On first enable, Schoolbell generates a random WPA2 password if you leave the field blank and shows it after saving; you can reveal it again later. You may enter the KEY printed on the router label yourself; software cannot read it from the case. The configuration is saved on the router without opening LuCI. The switch does not rewrite saved network settings. During normal startup the radio waits for the switch check. This is a software control.

The blue bar below the audio row shows saved volume, not signal level; mute does not change its fill.

Move the volume slider to a step and select ✓ Apply volume. The saved gain stays unchanged until applied. Steps are evenly spaced: 0, 10, 20…100 %, mapped to the nearest supported device gain. Existing settings stay unchanged until applied; 0 % is a rounded minimum, while Mute fully disables sound. Journal controls: ↻ refresh, ⧉ copy, ▲/▼ previous/next page with the filtered row range. Melodies uses the same controls for pages of ten.

💾 Save draft saves current edits. 💾 Save settings saves bell settings together with the entire schedule/plan draft. Neither action enables automatic bells. Discard edits reloads the saved draft with confirmation before losing unsaved changes;

## Automatic bell metrics

Metrics combines device resources and recorded automatic playbacks. Successful scheduled and calendar-plan playbacks count, including pre-bells; manual tests, cancellations and failures do not. Player success does not prove sound reached the speakers.

Counters persist independently of journal rotation, across restarts and settings reset. Up to 400 recorded dates are retained; the grid shows 33 weeks. Pre-upgrade history may be incomplete: only retained journal events can be recovered. Unknown dates do not imply silence. Zero is the recorded completion count for a date when automation was enabled, not proof of continuous operation. Counters are not transferred in .sbb/.sbp.

In Settings select calendar mode, choose a plan and save. Apply the saved draft to select the working plan while preserving the current on/off state. After each device boot, review the local time and use Automatic bells to start. The journal records the boot. The next scheduled playback uses the available audio output after a card replacement. Fixed mode displays the working schedule name. Stop automatic bells before saving changes to the working source. The calendar outlines today according to the device clock. The header button resumes the previously applied version. The header shows the plan and daily schedule used by the worker.

To delete the applied calendar plan, apply another plan or a fixed schedule first. Stopping retains the plan for resume. Check the plan name in the date preview.

The journal shows the actual local event time. New automatic bell entries also show the scheduled time, pre-bell or main bell, calendar plan (when selected) and schedule. Copying the journal retains the UTC offset.

When you change a melody or a date, preview uses the new selection. Reopening the same day can reuse its prepared result. Each device playback still checks mute and output availability. The browser can reuse the bundled test MP3 after checking its version.

In the journal choose all sources, user actions, or module and system events. Warning and error filters apply within that source. A local-date heading appears at the start of each page and at each change of day. Copy includes the whole journal. The preview names the schedule and melody beside each bell time.

Above the bell table, ▲ and ▼ page through ten rows at a time. The range shows each page’s position in the full schedule. Inserting or moving a bell opens its page. Confirming ×× removes all rows in the selected schedule.

Under Bell settings, 🔊 plays the selected manual or pre-bell melody in the browser and 🔔 through the device speakers. Enable speaker confirmation to ask before each operator-triggered playback. It is off by default, saved immediately on the device and applies to all browsers. Scheduled bells run independently. The range precedes four buttons for first, previous, next and last page.

The ×× button after Copy clears all journal entries after confirmation, including entries hidden by filters. The daily automatic bell counts are retained.

Settings → Interface offers journal sizes of 16, 32 (default), 64 and 128 KiB. Apply with ✓. Reducing the size requires confirmation and immediately retains only the newest records that fit. The local journal and its capacity stay with the device across settings restore. Automatic bell counts are preserved.

Collapsed settings sections summarize their main values. Opening a section hides its summary. Labels identify unsaved or unapplied changes.

## Interface and Pages in 5.1.120

Collapsed Metrics shows free flash, saved volume and Internet status on the right; expanding hides the summary. It reuses Resources polling. “Unconfirmed” means no fresh reply from the probe target, not proof of a disconnected network.

In Date and time, select Set time from browser, compare the readings in the confirmation dialog and accept. Acceptance sets the clock and disables automatic bells; cancellation changes nothing. If confirmation expires, start again. ↻ only refreshes readings. In Pages only the virtual clock changes, never your computer’s clock.

In Pages expand Device simulator below Metrics. Apply the saved plan in Settings and enable ▶. Use Next bell, +1 min or ×1/×60/×600 speed; you can also set the date or pause time. Setting a date does not replay missed events; stepping forward evaluates the crossed interval. Main bells and pre-bells execute silently, with outcomes in the journal and successful automatic events on the daily map.

Audio, Internet and NTP are simulated states, not equipment or network checks. NTP status alone does not set virtual time. CPU and flash have no fabricated measurements. The 🔊 preview still plays MP3 audio in the browser.

Keep the page open. Reopening leaves automatic bells off and time paused; settings and history remain local to this browser. A prolonged browser stall also pauses time without catching up the missed interval. Simulate reboot exercises this behavior without accessing a router. Local-data reset and migration of an eligible legacy draft are at the bottom of the simulator. Guide and Training links remain above the tabs.

Expanded Metrics → Resources groups device model, Internet/NTP and switch/IP above the CPU, Flash and audio meters. The model is reported by the system without guessing a hardware subrevision. If only a board identifier is available, it is labeled as a board; missing information is shown explicitly. Pages identifies the simulator.

## Metrics, resources and the Pages simulator

Resources show independent Internet and NTP states. Settings → Interface lets you disable the Internet probe for offline operation or change its target. An unconfirmed result means no reply from that target, not proof of an outage. NTP requires an explicit stratum event from the current service within 15 minutes. Periodic notifications do not renew confirmation. Until the first confirmation the status shows that synchronization is pending. If the service reports a loss of synchronization, the status returns to pending. If no further events arrive for 15 minutes, it shows the age of the last confirmation. Hover to see the timestamp in your browser’s time zone. The service does not report every exchange, so an older event alone does not mean the clock is wrong.

If the router clock leads or trails the browser by more than five seconds, Resources shows the difference. Compare both clocks with a reliable reference. The comparison is hidden for slow or stale responses and in the simulator. These indicators do not control automatic bells. Probe settings are separate from portable .sbb backups.

Below Flash, saved volume is on the left and the default `/dev/dsp` controller/card name is on the right, followed by the volume bar. Missing output is explicit; other cards are not selected automatically. Volume steps from 0 to 100 % in increments of 10 map to the nearest supported gain, not measured loudness. Flash uses MiB (1024² bytes), with blue fill up to 75 %.

Pages includes a Device simulator below Metrics. Apply a saved plan in Settings, enable ▶, then use Next bell or accelerated time. Silent simulated events appear in the journal and activity map; audio, Internet and NTP are modeled. Reopening the page disables automation. This does not test hardware.

Collapsed Metrics shows free flash, saved volume and Internet status on the right. The summary reuses the expanded panel’s cached readings without extra network probes.
