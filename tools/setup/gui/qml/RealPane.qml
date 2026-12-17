import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtQuick.Dialogs
Rectangle {
 id: pane
 Component.onCompleted:{realBackend.refreshConnections();realBackend.refreshBundles()}
 FileDialog {
  id:bundleDialog;objectName:"bundle-file-dialog"
  title:"Выберите ZIP-комплект Школьника"
  fileMode:FileDialog.OpenFile
  nameFilters:["ZIP-комплекты (*.zip)"]
  onAccepted:realBackend.selectBundleUrl(selectedFile)
 }
 property string pendingAction:"install"
 function run(action,trustHost=false) {
  pendingAction=action;
  let secret=password.text;
  password.revealed=false;
  realBackend.start(action,selectedSource,selectedIndex,secret,trustHost,action==="install" && wifiProvision.checked,wifiSsid.text,wifiPassword.text);
  secret="";
 }
 property string selectedSource: realBackend.sourceIP
 property int selectedIndex: realBackend.adapterIndex
 property bool connectionSelected: false
 onVisibleChanged: {if(!visible){password.clear();wifiPassword.clear();wifiProvision.checked=false;} else {realBackend.refreshConnections();realBackend.refreshBundles();}}
 Connections {target:realBackend;function onSessionReset(){password.clear();wifiPassword.clear();wifiProvision.checked=false;pane.selectedSource="";pane.selectedIndex=0;pane.connectionSelected=false;realBackend.refreshConnections();connection.currentIndex=-1}}
 property bool helpVisible:false
 property bool wifiSupported: {let v=realBackend.bundleVersion.split(".").map(Number);return v.length===3 && v.every(Number.isFinite) && (v[0]>5 || v[0]===5 && (v[1]>1 || v[1]===1 && v[2]>=128))}
 onWifiSupportedChanged:if(!wifiSupported)wifiProvision.checked=false
 property var colors
 component RealButton: Button {
  id:control;implicitHeight:48;leftPadding:16;rightPadding:16;font.bold:true;opacity:enabled?1:0.45
  contentItem:Text {text:control.text;font:control.font;color:colors.text;horizontalAlignment:Text.AlignHCenter;verticalAlignment:Text.AlignVCenter}
  hoverEnabled:true
  background:Rectangle {radius:8;color:control.down||control.checked?colors.soft:colors.panel;border.color:control.visualFocus?colors.accent:colors.border}
 }
 color:colors.panel; border.color:colors.border; radius:14
 ColumnLayout {anchors.fill:parent; anchors.margins:20; spacing:12
  RowLayout {
   Layout.fillWidth:true
   Label {objectName:"section-title";text:"OpenWrt · Комплект";font.pixelSize:25;font.bold:true;Layout.fillWidth:true;wrapMode:Text.WordWrap}
   RealButton {objectName:"work-tab";text:"Установка";checkable:true;checked:!pane.helpVisible;onClicked:pane.helpVisible=false}
   RealButton {objectName:"help-tab";text:"Справка";checkable:true;checked:pane.helpVisible;onClicked:pane.helpVisible=true}
  }
  ScrollView {
   id:formScroll;objectName:"work-scroll";Layout.fillWidth:true;Layout.fillHeight:true
   visible:!pane.helpVisible;clip:true;contentWidth:availableWidth
   ColumnLayout {width:formScroll.availableWidth;spacing:12
  Label {Layout.fillWidth:true;wrapMode:Text.WordWrap;text:"Выберите ZIP и подключение, введите пароль и нажмите «Установить Школьник». Можно установить поверх или повторить после ошибки."}
  Label {Layout.fillWidth:true;wrapMode:Text.WordWrap;color:colors.warning;text:"MR3020 v3 · OpenWrt 19.07.9 · 192.168.1.1. Автозвонки должны быть выключены. Reset не нужен."}
  RowLayout {
   Layout.fillWidth:true
   Label {text:"Комплект:"}
   StyledComboBox {colors:pane.colors;id:bundlePicker;objectName:"bundle-picker";Layout.fillWidth:true;implicitHeight:48;font.pixelSize:18
    model:realBackend.bundleChoices;textRole:"label";wrapOptions:true
    property string selectedPath:realBackend.bundlePath
    function syncSelection(){let rows=realBackend.bundleChoices;currentIndex=-1;for(let i=0;i<rows.length;i++)if(rows[i].path===selectedPath){currentIndex=i;break}}
    onSelectedPathChanged:Qt.callLater(syncSelection)
    onModelChanged:Qt.callLater(syncSelection)
    Component.onCompleted:syncSelection()
    displayText:realBackend.zipMode ? realBackend.bundlePath.split(/[\\/]/).pop() : "Выберите ZIP-комплект"
    enabled:!realBackend.busy
    onActivated:function(index){realBackend.selectBundle(realBackend.bundleChoices[index].path)}
   }
   IconButton {objectName:"choose-bundle-file";colors:pane.colors;symbol:"folder";label:"Выбрать файл…";enabled:!realBackend.busy;onClicked:bundleDialog.open()}
   RealButton {text:"↻";font.pixelSize:28;implicitWidth:48;leftPadding:0;rightPadding:0
    enabled:bundlePicker.enabled;Accessible.name:"Найти ZIP рядом с мастером";ToolTip.visible:hovered;ToolTip.text:Accessible.name
    onClicked:realBackend.refreshBundles()}
  }
  Label {objectName:"bundle-source";Layout.fillWidth:true;wrapMode:Text.WrapAnywhere;color:colors.muted
   text:realBackend.bundlePath.length ? "Выбранный архив: "+realBackend.bundlePath : "Архив не выбран"
   textFormat:Text.PlainText
  }
  Label {objectName:"bundle-status";Layout.fillWidth:true;wrapMode:Text.WordWrap;color:colors.muted
   text:realBackend.zipMode ? "Комплект: Школьник "+realBackend.bundleVersion+". Первая установка, обновление и повторная установка." : "Выберите ZIP рядом с мастером из списка или нажмите «Выбрать файл…»."}

  RealButton {objectName:"github-toggle";text:releasePanel.visible?"▾ Скачать с GitHub":"▸ Скачать с GitHub";onClicked:releasePanel.visible=!releasePanel.visible}
  ColumnLayout {
   id:releasePanel;objectName:"github-panel";visible:false;Layout.fillWidth:true;spacing:8
   Label {text:"GitHub · ViacheslavMezentsev/schoolbell";font.bold:true;Layout.fillWidth:true;wrapMode:Text.WordWrap}
   CheckBox {id:previewReleases;objectName:"github-preview";text:"Показывать предварительные выпуски";enabled:!releaseBackend.busy}
   Flow {Layout.fillWidth:true;spacing:6
    RealButton {objectName:"github-search";text:"Найти выпуски";enabled:!releaseBackend.busy;onClicked:releaseBackend.search(previewReleases.checked)}
    RealButton {objectName:"github-cache";text:"Проверить кэш (без сети)";enabled:!releaseBackend.busy;onClicked:releaseBackend.inspectCache()}
    RealButton {objectName:"github-cancel";text:"Отменить";visible:releaseBackend.busy;onClicked:releaseBackend.cancel()}
   }
   StyledComboBox {id:releasePicker;objectName:"github-picker";colors:pane.colors;Layout.fillWidth:true;wrapOptions:true
    model:releaseBackend.releases;textRole:"label";enabled:!releaseBackend.busy;currentIndex:count?0:-1
    displayText:count?currentText:"Выпуск не выбран"
   }
   Label {objectName:"github-description";visible:releasePicker.currentIndex>=0;Layout.fillWidth:true;wrapMode:Text.WordWrap;textFormat:Text.PlainText
    text:releasePicker.currentIndex>=0 && releasePicker.currentIndex<releaseBackend.releases.length?releaseBackend.releases[releasePicker.currentIndex].description:""
    maximumLineCount:8;elide:Text.ElideRight;color:pane.colors.muted
   }
   RealButton {objectName:"github-download";text:"Скачать выбранный комплект";enabled:!releaseBackend.busy && releasePicker.currentIndex>=0;onClicked:releaseBackend.download(releasePicker.currentIndex)}
   Label {objectName:"github-status";Layout.fillWidth:true;wrapMode:Text.WordWrap;textFormat:Text.PlainText
    text:releaseBackend.message || "Поиск и скачивание не меняют выбранный ZIP. Локальные файлы доступны без Интернета.";color:pane.colors.muted}
   ProgressBar {id:downloadProgress;Layout.fillWidth:true;visible:releaseBackend.busy;value:releaseBackend.progress;indeterminate:releaseBackend.progress<0
    background:Rectangle {implicitHeight:8;radius:4;color:pane.colors.border}
    contentItem:Item {implicitHeight:8;clip:true
     Rectangle {id:downloadSegment;height:parent.height;radius:4;color:pane.colors.accent
      width:downloadProgress.indeterminate?parent.width*0.28:parent.width*downloadProgress.position
      x:0
      NumberAnimation on x {from:-downloadSegment.width;to:downloadProgress.availableWidth;duration:1400;loops:Animation.Infinite;running:downloadProgress.visible && downloadProgress.indeterminate;onRunningChanged:if(!running)downloadSegment.x=0}
     }
    }
   }
   RealButton {objectName:"github-use";text:"Использовать этот ZIP";visible:releaseBackend.readyPath.length>0
    enabled:!releaseBackend.busy && !realBackend.busy
    onClicked:realBackend.selectBundle(releaseBackend.readyPath)
   }
   StyledComboBox {id:cachePicker;objectName:"github-cache-picker";colors:pane.colors;Layout.fillWidth:true;wrapOptions:true
    visible:releaseBackend.cached.length>0;model:releaseBackend.cached;textRole:"label";currentIndex:count?0:-1;enabled:!releaseBackend.busy}
   RealButton {objectName:"github-cache-use";text:"Использовать из кэша";visible:cachePicker.visible
    enabled:!realBackend.busy && !releaseBackend.busy && cachePicker.currentIndex>=0
    onClicked:realBackend.selectBundle(releaseBackend.cached[cachePicker.currentIndex].path)
   }
  }

  RowLayout {
   Layout.fillWidth:true
   Label {text:"Подключение к роутеру:"}
   StyledComboBox {
    colors:pane.colors
    id:connection;objectName:"connection-picker";Layout.fillWidth:true;implicitHeight:48
    model:realBackend.connections;textRole:"label";currentIndex:-1
    displayText:["ready","uncertain","done","current","backedup"].indexOf(realBackend.stage)>=0 ? realBackend.connectionLabel(pane.selectedSource,pane.selectedIndex) : pane.connectionSelected ? currentText : "Выберите выделенный USB–Ethernet"
    enabled:!realBackend.busy
    onActivated:{let row=realBackend.connections[currentIndex];password.clear();pane.selectedSource=row.source;pane.selectedIndex=row.index;pane.connectionSelected=true;if(wifiSsid.text.length===0){let suggestion=realBackend.suggestedWifiSsid(row.index);if(suggestion.length>0)wifiSsid.text=suggestion}}
   }
   RealButton {text:"↻";font.pixelSize:28;implicitWidth:48;leftPadding:0;rightPadding:0;Accessible.name:"Обновить список подключений";ToolTip.visible:hovered;ToolTip.text:Accessible.name;enabled:connection.enabled;onClicked:{password.clear();pane.connectionSelected=false;realBackend.refreshConnections();connection.currentIndex=-1}}
  }
  Label {Layout.fillWidth:true;wrapMode:Text.WordWrap;color:colors.muted
   text:realBackend.connections.length ? "Выберите USB–Ethernet, подключённый к нужному роутеру." : "Подключите USB–Ethernet к роутеру и нажмите ↻."}

  RowLayout {
   Label {text:"Пароль root:"}
   PasswordField {id:password;clearOnHide:false;objectName:"router-password";colors:pane.colors;Layout.fillWidth:true;enabled:!realBackend.busy;placeholderText:"Пароль администратора OpenWrt (root)"}
  }
  Label {objectName:"root-password-hint";Layout.fillWidth:true;wrapMode:Text.WordWrap;color:pane.colors.muted
   text:"На новой OpenWrt сначала задайте пароль root через LuCI (Система → Администрирование). Здесь введите тот же пароль, что используете для входа в LuCI."}
  CheckBox {id:wifiProvision;objectName:"wifi-provision";text:"Настроить Wi-Fi после установки";enabled:!realBackend.busy && pane.wifiSupported}
  Label {objectName:"wifi-version-hint";visible:!pane.wifiSupported;Layout.fillWidth:true;wrapMode:Text.WordWrap;color:colors.warning
   text:realBackend.bundleVersion ? "Сейчас выбран Школьник "+realBackend.bundleVersion+". Для настройки Wi-Fi выберите комплект 5.1.128 или новее в списке «Комплект» выше." : "Для настройки Wi-Fi выберите комплект Школьника 5.1.128 или новее в списке «Комплект» выше."}
  ColumnLayout {visible:wifiProvision.checked;Layout.fillWidth:true;spacing:8
   Label {Layout.fillWidth:true;wrapMode:Text.WordWrap;color:colors.muted;text:"Задайте имя сети и пароль с наклейки KEY или свой пароль. Если пароль оставить пустым, Школьник создаст его; после установки покажите пароль в «Настройки → Доступ по Wi-Fi». Wi-Fi работает только в положении AP, проводной доступ сохраняется."}
   RowLayout {Layout.fillWidth:true;Label {text:"Имя сети:";Layout.preferredWidth:145}
    TextField {id:wifiSsid;objectName:"wifi-ssid";Layout.fillWidth:true;implicitHeight:48;maximumLength:32;placeholderText:"Пусто — Школьник задаст имя сам";color:colors.text;selectByMouse:true
     background:Rectangle {radius:8;color:colors.bg;border.color:wifiSsid.activeFocus?colors.accent:colors.border}}
   }
   RowLayout {Layout.fillWidth:true;Label {text:"Пароль Wi-Fi:";Layout.preferredWidth:145}
    PasswordField {id:wifiPassword;objectName:"wifi-password";clearOnHide:false;colors:pane.colors;Layout.fillWidth:true;enabled:!realBackend.busy;placeholderText:"KEY с корпуса или свой пароль"}
   }
   Label {Layout.fillWidth:true;wrapMode:Text.WordWrap;color:colors.muted;text:"Если при выборе подключения MAC роутера доступен, мастер предложит имя Schoolbell-XXXX. Введённое вами имя не заменяется. Пароль: 8–63 печатных символа; он не записывается в журнал или сеанс мастера."}
  }
  Flow {Layout.fillWidth:true;spacing:6
   RealButton {objectName:"install-button";text:"Установить Школьник "+realBackend.bundleVersion;enabled:!realBackend.busy && realBackend.bundlePath.length>0 && pane.selectedSource.length>0 && password.text.length>0;onClicked:confirm.open()}
   RealButton {objectName:"prepare-button";text:"Проверить устройство";enabled:!realBackend.busy && realBackend.bundlePath.length>0 && pane.selectedSource.length>0 && password.text.length>0;onClicked:run("prepare")}
   RealButton {text:"Проверить результат";enabled:!realBackend.busy && realBackend.bundlePath.length>0 && pane.selectedSource.length>0 && password.text.length>0;onClicked:run("verify")}
  }
  Label {Layout.fillWidth:true;wrapMode:Text.WordWrap;font.bold:true;color:realBackend.stage==="done"?colors.success:colors.warning
   text:realBackend.busy?realBackend.operationMessage:realBackend.stage==="authentication-error"?"Не удалось войти как root. Проверьте пароль OpenWrt, исправьте его в поле и повторите действие. Новый сеанс не нужен.":realBackend.stage==="done"?"Установка проверена. При необходимости можно установить повторно.":realBackend.stage==="uncertain"||realBackend.stage==="error"?"Последний результат не подтверждён. Можно проверить результат или повторить установку.":"Проверка и резервная копия необязательны. Настройки сохраняются при установке поверх."}
  Label {id:schoolbellLink;objectName:"schoolbell-link";visible:!realBackend.busy && realBackend.installationAttempted;Layout.fillWidth:true;wrapMode:Text.WrapAnywhere;textFormat:Text.RichText
   text:'Интерфейс Школьника: <a href="http://192.168.1.1/cgi-bin/luci/admin/schoolbell">http://192.168.1.1/cgi-bin/luci/admin/schoolbell</a>'
   color:pane.colors.text;linkColor:pane.colors.accent;onLinkActivated:Qt.openUrlExternally(link)
   HoverHandler {cursorShape:schoolbellLink.hoveredLink.length>0?Qt.PointingHandCursor:Qt.ArrowCursor}
   ToolTip.visible:hoveredLink.length>0
   ToolTip.delay:400
   ToolTip.text:"Открыть интерфейс Школьника"
  }
  Label {visible:!realBackend.busy && realBackend.installationAttempted && realBackend.stage!=="done";Layout.fillWidth:true;wrapMode:Text.WordWrap;color:pane.colors.muted;text:"После ошибки установки доступность интерфейса не подтверждена."}
  RealButton {text:"Подтвердить новый SSH-ключ…";visible:!realBackend.busy && realBackend.hostKeyWarning.length>0;onClicked:hostConfirm.open()}
  RealButton {objectName:"firmware-backup";text:"Сохранить полную копию (необязательно)";enabled:!realBackend.busy && pane.selectedSource.length>0 && password.text.length>0;onClicked:run("backup")}
  RealButton {objectName:"cancel-operation";text:"Отменить операцию";visible:realBackend.busy;enabled:realBackend.canCancel;onClicked:realBackend.requestCancel()}
  ProgressBar {
   id:operationProgress;objectName:"package-progress";Layout.fillWidth:true;indeterminate:true;visible:realBackend.busy
   Accessible.name:"Выполняется операция; время завершения неизвестно"
   background:Rectangle {implicitHeight:8;radius:4;color:pane.colors.border}
   contentItem:Item {
    implicitHeight:8;clip:true
    Rectangle {id:movingSegment;objectName:"package-progress-segment";width:parent.width*0.28;height:parent.height;radius:4;color:pane.colors.accent
     NumberAnimation on x {from:-movingSegment.width;to:operationProgress.availableWidth;duration:1400;loops:Animation.Infinite;running:operationProgress.visible && realBackend.busy}
    }
   }
  }
  Rectangle {
   Layout.fillWidth:true;Layout.preferredHeight:140;Layout.minimumHeight:140
   color:colors.bg;border.color:colors.border;radius:8
   ScrollView {id:outputScroll;anchors.fill:parent;anchors.margins:10;anchors.rightMargin:62;contentWidth:availableWidth;clip:true
    TextArea {text:realBackend.report;readOnly:true;selectByMouse:true;wrapMode:TextEdit.Wrap;font.pixelSize:13;padding:0;background:null
     onTextChanged:Qt.callLater(function(){outputScroll.ScrollBar.vertical.position=Math.max(0,1-outputScroll.ScrollBar.vertical.size)})}
   }
   RealButton {id:copyReport;objectName:"copy-report";anchors.right:parent.right;anchors.top:parent.top;anchors.margins:6
    text:copied?"✓":"⧉";font.pixelSize:24;implicitWidth:48;leftPadding:0;rightPadding:0
    property bool copied:false
    enabled:realBackend.report.length>0;Accessible.name:"Копировать результаты";ToolTip.visible:hovered;ToolTip.text:copied?"Скопировано":"Копировать все результаты"
    onClicked:{realBackend.copyReport();copied=true;copiedTimer.restart()}
    Timer {id:copiedTimer;interval:2000;onTriggered:copyReport.copied=false}
   }
  }
  Flow {Layout.fillWidth:true;spacing:6
   RealButton {objectName:"new-session";text:"Новый сеанс";enabled:!realBackend.busy;onClicked:newSessionConfirm.open()}
   RealButton {text:"Открыть резервную копию";implicitHeight:48;onClicked:realBackend.openBackup()}
   RealButton {text:"Архив копий";onClicked:realBackend.openHistory()}
   RealButton {text:"Открыть Школьник";implicitHeight:48;enabled:!realBackend.busy && realBackend.installationAttempted;onClicked:realBackend.openDevice()}
  }
   }
  }
  ScrollView {
   id:helpScroll;objectName:"help-scroll";Layout.fillWidth:true;Layout.fillHeight:true
   visible:pane.helpVisible;clip:true;contentWidth:availableWidth
   ColumnLayout {width:helpScroll.availableWidth;spacing:16
    Repeater {
     model:[
      {title:"Комплект с GitHub",body:"Откройте «Скачать с GitHub», при необходимости включите предварительные выпуски и нажмите «Найти выпуски». Выберите версию и скачайте её. После проверки подписи, сумм и совместимости нажмите «Использовать этот ZIP». Для повторной работы без Интернета нажмите «Проверить кэш (без сети)». Поиск и загрузка не заменяют текущий архив автоматически."},
      {title:"Что понадобится",body:"Роутер с OpenWrt, питание, USB–Ethernet и кабель RJ45, ZIP-комплект и пароль root. На новой OpenWrt задайте пароль через LuCI. Reset для пакетов не нужен."},
      {title:"Установка",body:"Выберите ZIP, подключение и введите пароль root. «Установить Школьник» работает для новой установки, обновления, той же версии и повтора после ошибки. При комплекте 5.1.128 и новее можно дополнительно указать имя и пароль Wi-Fi. Если пароль пуст, Школьник создаст его; откройте настройки после установки, чтобы увидеть его. Предварительная проверка и полная копия необязательны. Проводная сеть, часы и громкость сохраняются."},
      {title:"Ошибки и повтор",body:"Каждое нажатие установки создаёт отдельную попытку, сохраняя предыдущие материалы. Ручной новый сеанс не требуется. Ошибка связи, пароля или opkg показывается в протоколе; исправьте причину и повторите. Успех показывается только после проверки версии, служб и выключенных автозвонков. Проверка не обещает совместимость любого комплекта с любой OpenWrt."},
      {title:"Ключ SSH",body:"После перепрошивки ключ роутера меняется. Мастер показывает отпечаток и предлагает подтвердить новый ключ. Подтверждение относится только к показанному ключу; затем повторяется выбранное действие. Пароль остаётся в текущей вкладке, глазок позволяет проверить ввод."},
      {title:"Копии и результаты",body:"Полная копия сохраняется отдельной кнопкой и не обязательна для установки. ⧉ копирует протокол. Старые сеансы и копии сохраняются на ПК. Не публикуйте их: они могут содержать частные настройки. Во время установки не отключайте питание и кабель."}
     ]

     delegate:ColumnLayout {required property var modelData;Layout.fillWidth:true;spacing:6
      Label {text:modelData.title;font.bold:true;font.pixelSize:20;Layout.fillWidth:true;wrapMode:Text.WordWrap}
      Label {text:modelData.body;Layout.fillWidth:true;wrapMode:Text.WordWrap}
     }
    }
   }
  }
 }
 Dialog {id:recoveryConfirm;anchors.centerIn:parent;width:580;modal:true;title:"Восстановить локальный сеанс?";standardButtons:Dialog.Ok|Dialog.Cancel
  Label {width:530;wrapMode:Text.WordWrap;text:"Мастер проверит, завершился ли прежний процесс, и сохранит оставшиеся блокировки в архиве. Копии сохранятся. Установка не повторяется. После начавшейся записи потребуется проверка результата на роутере."}
  onAccepted:realBackend.recoverSession()
 }
 Dialog {id:newSessionConfirm;anchors.centerIn:parent;width:580;modal:true;title:"Начать новый сеанс?";standardButtons:Dialog.Ok|Dialog.Cancel
  Label {width:530;wrapMode:Text.WordWrap;text:"Предыдущие резервные копии и протокол сохранятся в архиве на компьютере. Пароль будет очищен. Для следующего обновления потребуется новая проверка и резервная копия. Роутер не изменяется."}
  onAccepted:realBackend.newSession()
 }
 Dialog {id:hostConfirm;anchors.centerIn:parent;width:Math.min(580,pane.width-30);modal:true;title:"Принять SSH-ключ роутера?";standardButtons:Dialog.Ok|Dialog.Cancel
  Label {width:hostConfirm.availableWidth;wrapMode:Text.WrapAnywhere;text:"После перепрошивки ключ меняется. Убедитесь, что выбран ваш роутер. Новый отпечаток:\n"+realBackend.hostKeyWarning}
  onAccepted:run(pendingAction,true)
 }
 Dialog {id:confirm;objectName:"install-confirm";anchors.centerIn:parent;width:Math.min(580,pane.width-30);modal:true;title:"Установить Школьник "+realBackend.bundleVersion+"?";standardButtons:Dialog.Ok|Dialog.Cancel
  Label {width:confirm.availableWidth;wrapMode:Text.WordWrap;text:"Комплект будет установлен, в том числе поверх имеющейся версии. Настройки сохраняются. Резервная копия необязательна. Громкость и часы не меняются. "+(wifiProvision.checked?"После установки будет настроена точка Wi-Fi; проводное подключение сохранится.":"Настройки сети не меняются.")+" Не отключайте питание и кабель."}
  onAccepted:run("install")
 }
}
