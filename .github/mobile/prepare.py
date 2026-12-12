import os, pathlib, re
P = pathlib.Path
base = P('android/build')
live = os.getenv('LIVE')=='true'
appid = os.environ['ADMOB_APP_ID'] if live else 'ca-app-pub-3940256099942544~3347511713'
unit = os.environ['ADMOB_UNIT_ID'] if live else 'ca-app-pub-3940256099942544/5224354917'
if not re.fullmatch(r'ca-app-pub-\d{16}~\d{10}',appid) or not re.fullmatch(r'ca-app-pub-\d{16}/\d{10}',unit):
    raise SystemExit('Missing or malformed AdMob IDs')
if live and ('3940256099942544' in appid+unit or appid[:27]!=unit[:27]):
    raise SystemExit('Check live IDs')
manifest = base/'src/main/AndroidManifest.xml'
if not manifest.exists(): manifest = base/'AndroidManifest.xml'
txt = manifest.read_text()
txt,n = re.subn(r'(<application\b[^>]*>)',r'\1\n<meta-data android:name="com.google.android.gms.ads.APPLICATION_ID" android:value="'+appid+'"/>',txt,count=1)
assert n==1
manifest.write_text(txt)
java = (base/'src/main/java' if (base/'src/main').is_dir() else base/'src')/'com/mesflit/tide/TideAds.java'
java.parent.mkdir(parents=True,exist_ok=True)
java.write_text(P('.github/mobile/TideAds.java').read_text().replace('UNIT_ID',unit))
with (base/'build.gradle').open('a') as f:
    f.write('''
dependencies {
    implementation "com.google.android.gms:play-services-ads:25.5.0"
    implementation "com.google.android.ump:user-messaging-platform:4.0.0"
}
''')
preset = P('export_presets.cfg')
preset.write_text(preset.read_text().replace('[preset.0]', '[preset.0]\ncustom_features="admob"').replace('use_gradle_build=false','use_gradle_build=true').replace('export_format=0','''export_format=0
gradle_build/min_sdk="24"
gradle_build/target_sdk="36"
permissions/internet=true
permissions/access_network_state=true'''))
