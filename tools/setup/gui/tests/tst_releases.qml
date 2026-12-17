import QtQuick
import QtQuick.Controls
import QtTest
import "../qml"
Item {
 width:1000;height:700
 Theme {id:theme}
 QtObject {
  id:realBackend
  property bool busy:false
  property string sourceIP:""
  property int adapterIndex:0
  property var bundleChoices:[]
  property string bundlePath:"C:/original.zip"
  property string bundleVersion:"5.1.127"
  property bool zipMode:true
  property var connections:[]
  property string stage:"idle"
  property string operationMessage:""
  property bool installationAttempted:false
  property string hostKeyWarning:""
  property bool canCancel:false
  property string report:""
  property bool interrupted:false
  signal sessionReset()
  function refreshConnections(){}
  function refreshBundles(){}
  function selectBundle(path){bundlePath=path}
  function connectionLabel(){return ""}
 }
 QtObject {
  id:releaseBackend
  property bool busy:false
  property string message:""
  property var releases:[]
  property var cached:[]
  property string readyPath:""
  property double progress:-1
  property bool requestedPreview:false
  property int requestedIndex:-1
  function search(preview){requestedPreview=preview;busy=true}
  function download(index){requestedIndex=index;busy=true}
  function inspectCache(){busy=true}
  function cancel(){busy=false;readyPath="";message="Отменено"}
 }
 RealPane {id:pane;anchors.fill:parent;colors:theme}
 TestCase {
  name:"ReleaseSelection";when:windowShown
  function control(name){let c=findChild(pane,name);verify(c!==null,name);return c}
  function test_explicit_selection_and_cancel(){
   for(let mode of ["light","dark"]) {
    theme.mode=mode
    realBackend.bundlePath="C:/original.zip";realBackend.busy=false
    control("github-panel").visible=true
    compare(control("github-preview").checked,false)
    control("github-search").clicked()
    compare(releaseBackend.requestedPreview,false)
    compare(realBackend.bundlePath,"C:/original.zip")
    verify(control("choose-bundle-file").enabled)
    control("github-cancel").clicked()
    compare(releaseBackend.busy,false)
    compare(realBackend.bundlePath,"C:/original.zip")
    releaseBackend.releases=[{label:"Школьник 5.1.127",description:"Описание",version:"5.1.127"}]
    wait(20);control("github-picker").currentIndex=0
    control("github-download").clicked();compare(releaseBackend.requestedIndex,0)
    releaseBackend.busy=false;releaseBackend.readyPath="C:/cache/verified.zip"
    compare(realBackend.bundlePath,"C:/original.zip")
    realBackend.busy=true;verify(!control("github-use").enabled)
    realBackend.busy=false;verify(control("github-use").enabled)
    control("github-use").clicked();compare(realBackend.bundlePath,"C:/cache/verified.zip")
    releaseBackend.cached=[{label:"Проверенный кэш",path:"C:/cache/offline.zip"}]
    wait(20);control("github-cache-picker").currentIndex=0
    control("github-cache-use").clicked();compare(realBackend.bundlePath,"C:/cache/offline.zip")
    releaseBackend.readyPath="";releaseBackend.releases=[];releaseBackend.cached=[]
   }
  }
 }
}
