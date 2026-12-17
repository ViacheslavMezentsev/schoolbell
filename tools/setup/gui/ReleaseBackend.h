#pragma once
#include <QObject>
#include <QProcess>
#include <QJsonDocument>
#include <QJsonObject>
#include <QJsonArray>
#include <QStandardPaths>
#include <QCoreApplication>
#include <QVariantList>
#include <QDir>
#include <QUuid>
#include <QTimer>

// Independent of device/session workers: searching or downloading never changes the selected ZIP.
class ReleaseBackend : public QObject {
 Q_OBJECT
 Q_PROPERTY(bool busy READ busy NOTIFY changed)
 Q_PROPERTY(QString message READ message NOTIFY changed)
 Q_PROPERTY(QVariantList releases READ releases NOTIFY changed)
 Q_PROPERTY(QVariantList cached READ cached NOTIFY changed)
 Q_PROPERTY(QString readyPath READ readyPath NOTIFY changed)
 Q_PROPERTY(double progress READ progress NOTIFY changed)
 QProcess process;
 QByteArray buffer;
 QVariantList rows, local;
 QString status, path, action, scratch;
 QTimer deadline;
 double fraction=-1;
 bool cancelled=false, received=false;
public:
 ReleaseBackend(QObject *parent=nullptr):QObject(parent) {
  deadline.setSingleShot(true);deadline.setInterval(360000);
  connect(&deadline,&QTimer::timeout,this,[this]{received=true;status="Истекло время ожидания GitHub. Повторите запрос.";process.kill();});
  auto env=QProcessEnvironment::systemEnvironment();env.insert("PYTHONIOENCODING","utf-8");
  process.setProcessEnvironment(env);
  connect(&process,&QProcess::readyReadStandardOutput,this,[this]{
   buffer+=process.readAllStandardOutput();
   while(buffer.contains('\n')) {
    auto end=buffer.indexOf('\n');auto line=buffer.left(end);buffer.remove(0,end+1);
    auto doc=QJsonDocument::fromJson(line).object();
    if(doc.contains("progress")) {
     auto total=doc.value("total").toDouble();fraction=total>0?doc.value("progress").toDouble()/total:-1;
     status="Скачивается ZIP… "+QString::number(doc.value("progress").toDouble()/1048576,'f',1)+" МиБ";
    }
    if(doc.contains("error")){received=true;status=doc.value("error").toString();path.clear();}
    if(doc.contains("releases")) {
     received=true;rows=doc.value("releases").toArray().toVariantList();
     status=rows.isEmpty()?"Подходящих выпусков не найдено. Для первого выпуска включите предварительные версии.":"Выберите выпуск. Совместимость с мастером будет проверена после скачивания.";
    }
    if(doc.contains("cached")) {
     received=true;local=doc.value("cached").toArray().toVariantList();
     status=local.isEmpty()?"Проверенных комплектов в кэше нет.":"Подписи и суммы кэша проверены. Выберите комплект.";
     auto warnings=doc.value("warnings").toArray();
     if(!warnings.isEmpty())status+=" Не прошли проверку: "+QString::number(warnings.size())+". "+warnings.first().toString();
    }
    if(doc.contains("ready")) {
     received=true;path=doc.value("ready").toObject().value("path").toString();fraction=1;
     status="ZIP проверен: подпись, SHA-256 и совместимость. Нажмите «Использовать этот ZIP».";
    }
    emit changed();
   }
  });
  connect(&process,&QProcess::errorOccurred,this,[this](QProcess::ProcessError e){
   if(e==QProcess::FailedToStart){deadline.stop();if(!scratch.isEmpty())QDir(scratch).removeRecursively();received=true;status="Не удалось запустить загрузчик. Проверьте распаковку мастера.";emit changed();}
  });
  connect(&process,qOverload<int,QProcess::ExitStatus>(&QProcess::finished),this,[this](int code,QProcess::ExitStatus exit){
   deadline.stop();if(!scratch.isEmpty())QDir(scratch).removeRecursively();
   if(cancelled){status="Скачивание или поиск отменены. Выбранный комплект не изменён.";path.clear();}
   else if(!received || code || exit!=QProcess::NormalExit) {
    path.clear();if(!received)status="Загрузчик завершился без результата. Повторите запрос или выберите локальный ZIP.";
   }
   emit changed();
  });
 }
 ~ReleaseBackend(){if(busy()){process.kill();process.waitForFinished(3000);}if(!scratch.isEmpty())QDir(scratch).removeRecursively();}
 bool busy()const{return process.state()!=QProcess::NotRunning;}
 QString message()const{return status;}
 QVariantList releases()const{return rows;}
 QVariantList cached()const{return local;}
 QString readyPath()const{return path;}
 double progress()const{return fraction;}
 void launch(QString operation,bool preview=false,QVariantMap row={}) {
  if(busy())return;
  action=operation;buffer.clear();received=false;cancelled=false;path.clear();fraction=-1;
  status=operation=="list"?"Поиск выпусков на GitHub…":operation=="cache"?"Проверяются подписи и суммы кэша…":"Проверяется подпись выпуска…";
  auto base=QCoreApplication::applicationDirPath();
  QStringList args={base+"/release_worker.py",operation,"--cache",QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation)+"/release-cache","--wizard",QCoreApplication::applicationVersion()};
  scratch=QStandardPaths::writableLocation(QStandardPaths::AppLocalDataLocation)+"/release-cache/.pending-"+QUuid::createUuid().toString(QUuid::Id128);
  args<<"--scratch"<<scratch;
  if(preview)args<<"--preview";
  deadline.start();
  process.start(base+"/python/python.exe",args);
  if(operation=="download"){process.write(QJsonDocument::fromVariant(row).toJson(QJsonDocument::Compact)+"\n");process.closeWriteChannel();}
  emit changed();
 }
 Q_INVOKABLE void search(bool preview){if(!busy()){rows.clear();launch("list",preview);}}
 Q_INVOKABLE void inspectCache(){if(!busy()){local.clear();launch("cache");}}
 Q_INVOKABLE void download(int index){if(!busy() && index>=0 && index<rows.size())launch("download",false,rows[index].toMap());}
 Q_INVOKABLE void cancel(){if(busy()){cancelled=true;process.kill();}}
 signals:void changed();
};
