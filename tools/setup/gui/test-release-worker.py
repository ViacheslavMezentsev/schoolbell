"""Local release tests: network failures, trust, cache and transactional publication."""
import copy
import hashlib
import json
from pathlib import Path
import shutil
import sys
import tempfile
import unittest
from unittest.mock import patch
import urllib.error

ROOT=Path(__file__).resolve().parents[3]
sys.path.insert(0,str(Path(__file__).parent))
import release_worker as r

NAME='schoolbell-v5.1.127-openwrt-19.07.9-ramips-mt76x8-mipsel_24kc.zip'
PREFIX='https://github.com/'+r.REPO+'/releases/download/v5.1.127/'


def release():
    return dict(tag_name='v5.1.127',prerelease=True,draft=False,body='Описание',
                assets=[dict(name=n,size=100,browser_download_url=PREFIX+n) for n in (NAME,'SHA256SUMS','SHA256SUMS.sig')])


class Releases(unittest.TestCase):
    def setUp(self):
        self.temp=tempfile.TemporaryDirectory();self.addCleanup(self.temp.cleanup)
        self.root=Path(self.temp.name);self.row=r.release_rows([release()],True)[0]
        self.payload=b'ZIP fixture';self.calls=[]
        self.data={NAME:self.payload,'SHA256SUMS':(hashlib.sha256(self.payload).hexdigest()+'  '+NAME+'\n').encode(),'SHA256SUMS.sig':b'unit-test signature'}
    def get(self,url,limit,target=None,progress=lambda *a:None):
        name=url.rsplit('/',1)[-1];self.calls.append(name)
        value=self.data[name]
        if target:target.write_bytes(value)
        return value
    def inspect(self,path,wizard):return dict(version='5.1.127')
    def download(self,**kw):
        return r.download(self.row,self.root/'cache','0.3.2',get=self.get,verifier=lambda _:None,inspector=self.inspect,**kw)
    def test_preview_empty_and_filter(self):
        self.assertEqual(r.release_rows([release()]),[])
        self.assertEqual(len(r.release_rows([release()],True)),1)
        for key,value in [('draft',True),('tag_name','v1.0.0')]:
            doc=release();doc[key]=value;self.assertEqual(r.release_rows([doc],True),[])
        doc=release();doc['assets'].pop();self.assertEqual(r.release_rows([doc],True),[])
        doc=release();doc['assets'][0]['name']='../bad.zip';self.assertEqual(r.release_rows([doc],True),[])
    def test_duplicate_assets_and_external_url(self):
        doc=release();doc['assets'].append(doc['assets'][0]);self.assertEqual(r.release_rows([doc],True),[])
        doc=release();doc['assets'][0]['browser_download_url']='https://example.org/bad';self.assertEqual(r.release_rows([doc],True),[])
    def test_pagination_and_malformed_api(self):
        calls=[]
        def get(url,limit):
            calls.append(url);return json.dumps([release()]*100 if len(calls)==1 else []).encode()
        self.assertEqual(len(r.discover(True,get)),100);self.assertEqual(len(calls),2)
        with self.assertRaises(ValueError):r.discover(True,lambda *a:b'{}')
        with self.assertRaises(ValueError):r.discover(True,lambda *a:b'not json')
    def test_download_and_cache_rechecked(self):
        first=self.download();self.assertTrue(Path(first['path']).exists())
        self.calls.clear();second=self.download();self.assertEqual(first,second);self.assertNotIn(NAME,self.calls)
        Path(first['path']).write_bytes(b'tampered')
        self.calls.clear();third=self.download()
        self.assertIn(NAME,self.calls);self.assertNotEqual(first['path'],third['path'])
        self.assertEqual(Path(first['path']).read_bytes(),b'tampered')
    def test_corrupt_zip_not_published(self):
        self.data[NAME]=b'bad'
        with self.assertRaises(ValueError):self.download()
        self.assertEqual(list((self.root/'cache').iterdir()),[])
    def test_interruption_cleans_partial(self):
        def broken(url,limit,target=None,progress=lambda *a:None):
            if url.endswith('.zip'):
                target.write_bytes(b'partial');raise ConnectionError('interrupted')
            return self.get(url,limit,target,progress)
        with self.assertRaises(ConnectionError):
            r.download(self.row,self.root/'cache','0.3.2',get=broken,verifier=lambda _:None,inspector=self.inspect)
        self.assertEqual(list((self.root/'cache').iterdir()),[])
        self.download()
    def test_signature_failure_and_missing_sum(self):
        with self.assertRaisesRegex(ValueError,'signature'):
            r.download(self.row,self.root/'cache','0.3.2',get=self.get,verifier=lambda _:(_ for _ in ()).throw(ValueError('signature')))
        self.assertNotIn(NAME,self.calls)
        self.data['SHA256SUMS']=b'0'*64+b'  other.zip\n'
        with self.assertRaises(ValueError):self.download()
    def test_duplicate_sums_and_traversal(self):
        for data in (self.data['SHA256SUMS']*2,b'0'*64+b'  ../file\n'):
            self.data['SHA256SUMS']=data
            with self.assertRaises(ValueError):self.download()
    def test_incompatible_archive_not_published(self):
        def incompatible(*args):raise ValueError('newer wizard')
        with self.assertRaisesRegex(ValueError,'более новая'):
            r.download(self.row,self.root/'cache','0.3.2',get=self.get,verifier=lambda _:None,inspector=incompatible)
        self.assertEqual(list((self.root/'cache').iterdir()),[])
    def test_url_policy(self):
        for url in ('http://github.com/x','https://evil.example/x','https://github.com:8443/x','https://name@github.com/x'):
            with self.assertRaises(ValueError):r.safe_url(url)
        bad=copy.deepcopy(self.row);bad['urls'][NAME]='https://evil.example/file'
        with self.assertRaises(ValueError):r.download(bad,self.root,'0.3.2')
    def test_real_pinned_signature_and_tampering(self):
        folder=self.root/'signed';shutil.copytree(ROOT/'tests/fixtures/release-signature',folder)
        self.assertEqual(r.signed_digest(folder,NAME),'8b0805b0da2af7f6a8df579a055eaa61a9bf87761358f4afd4dea3574a85d05d')
        (folder/'SHA256SUMS').write_bytes((folder/'SHA256SUMS').read_bytes()+b'\n')
        with self.assertRaisesRegex(ValueError,'Подпись'):r.signed_digest(folder,NAME)
    def test_no_missing_signature_acceptance(self):
        folder=self.root/'signed';shutil.copytree(ROOT/'tests/fixtures/release-signature',folder)
        (folder/'SHA256SUMS.sig').unlink()
        with self.assertRaises(ValueError):r.signed_digest(folder,NAME)
    def test_trusted_key_matches_repository(self):
        self.assertEqual(r.KEY, ' '.join((ROOT/'packaging/release/signing-key.pub').read_text().split()[:2]))
    def test_wrong_trusted_key_rejected(self):
        folder=self.root/'signed';shutil.copytree(ROOT/'tests/fixtures/release-signature',folder)
        with patch.object(r,'KEY',r.KEY[:-1]+'A'),self.assertRaises(ValueError):
            r.signed_digest(folder,NAME)
    def test_cache_offline_validation_and_hidden_partial(self):
        result=self.download()
        partial=self.root/'cache/.pending-test';partial.mkdir();(partial/NAME).write_bytes(b'partial')
        original=r.validate
        def validate(folder,name,wizard):
            return original(folder,name,wizard,verifier=lambda _:None,inspector=self.inspect)
        with patch.object(r,'validate',side_effect=validate),patch.object(r,'fetch',side_effect=AssertionError('network forbidden')):
            errors=[];rows=r.cached(self.root/'cache','0.3.2',errors)
            self.assertEqual(len(rows),1);self.assertEqual(errors,[])
            Path(result['path']).write_bytes(b'bad')
            self.assertEqual(r.cached(self.root/'cache','0.3.2',errors),[])
            self.assertEqual(len(errors),1)
    def test_redirect_downgrade_blocked(self):
        request=r.urllib.request.Request(r.API)
        with self.assertRaises(ValueError):
            r.Redirect().redirect_request(request,None,302,'redirect',{},'http://github.com/file')

    def test_missing_openssh(self):
        folder=self.root/'signed';shutil.copytree(ROOT/'tests/fixtures/release-signature',folder)
        with patch.object(r.subprocess,'run',side_effect=FileNotFoundError),self.assertRaisesRegex(ValueError,'OpenSSH'):
            r.verify_signature(folder)
    def test_network_error_messages(self):
        for error,message in [(urllib.error.HTTPError(r.API,403,'limit',{},None),'ограничил'),
                              (urllib.error.HTTPError(r.API,429,'limit',{},None),'ограничил'),
                              (urllib.error.HTTPError(r.API,404,'gone',{},None),'недоступен'),
                              (urllib.error.HTTPError(r.API,500,'error',{},None),'HTTP 500'),
                              (urllib.error.URLError('offline'),'Нет связи')]:
            with patch.object(r.urllib.request,'build_opener') as opener:
                opener.return_value.open.side_effect=error
                with self.assertRaisesRegex(ValueError,message):r.fetch(r.API,1024)
    def test_bounded_and_truncated_response(self):
        class Response:
            url=r.API
            headers={'Content-Length':'8'}
            def __enter__(self):return self
            def __exit__(self,*a):pass
            def read(self,n):return b''
        with patch.object(r.urllib.request,'build_opener') as opener:
            opener.return_value.open.return_value=Response()
            with self.assertRaisesRegex(ValueError,'размер'):r.fetch(r.API,4)
            with self.assertRaisesRegex(ValueError,'оборвалась'):r.fetch(r.API,16)


if __name__=='__main__':unittest.main()
