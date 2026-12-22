"""Read upstream release metadata. No validator is downloaded or run here."""
from pathlib import Path
from urllib.request import urlopen,Request
from xml.etree import ElementTree as XML
import json,re,os
yaml=Path('.github/workflows/einvoice_validate.yaml').read_text()
def fetch(url):
    with urlopen(Request(url,headers={'User-Agent':'abap-documents-release-watch'}),timeout=30) as f:
        return f.read(2000000)
def report(text):
    print(text)
    if os.getenv('GITHUB_STEP_SUMMARY'):
        with open(os.environ['GITHUB_STEP_SUMMARY'],'a') as f:f.write(text+'\n\n')
changes=[]
for key,group in [('KOSIT','org/kosit/validator'),('MUSTANG','org/mustangproject/Mustang-CLI')]:
    current=re.search(key+r"_VERSION: '([^']+)'",yaml)[1]
    root=XML.fromstring(fetch('https://repo.maven.apache.org/maven2/'+group+'/maven-metadata.xml'))
    stable=[n.text for n in root.findall('versioning/versions/version') if re.fullmatch(r'\d+\.\d+\.\d+',n.text)]
    latest=max(stable,key=lambda value:tuple(map(int,value.split('.'))))
    report(f'{key} · pinned {current} · upstream {latest}')
    if current!=latest:changes.append(key)
config=re.search(r"XRECHNUNG_CONFIG_URL: '([^']+)'",yaml)[1]
base=config.rsplit('/',2)[0]
metadata=XML.fromstring(fetch(base+'/maven-metadata.xml'))
latest=metadata.findtext('versioning/latest') or metadata.findtext('versioning/release')
if not latest:raise ValueError('Missing configuration version')
report('XRechnung configuration · '+latest)
if '/'+latest+'/' not in config:changes.append('XRechnung')
release=json.loads(fetch('https://api.github.com/repos/itplr-kosit/validator-configuration-xrechnung/releases/latest'))
report('Reference release · '+release['html_url'])
if latest not in release['tag_name']:changes.append('XRechnung release tag')
if changes:raise SystemExit('Review new upstream versions and checksums for '+', '.join(changes))
