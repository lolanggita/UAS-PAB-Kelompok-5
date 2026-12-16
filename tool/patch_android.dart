// Menyesuaikan folder android/ hasil `flutter create` agar sesuai kebutuhan
// JejakKarbon. Aman dijalankan berulang kali (idempoten).
//
//   dart run tool/patch_android.dart
//
// Yang diubah:
//   1. minSdk = 26 (Android 8.0, NFR-05)
//   2. Core library desugaring (wajib untuk flutter_local_notifications)
//   3. Izin & receiver notifikasi terjadwal di AndroidManifest.xml
//   4. Nama aplikasi "JejakKarbon"
import 'dart:io';

const desugarLib = 'com.android.tools:desugar_jdk_libs:2.1.4';

void main() {
  final kts = File('android/app/build.gradle.kts');
  final groovy = File('android/app/build.gradle');
  final manifest = File('android/app/src/main/AndroidManifest.xml');

  if (!kts.existsSync() && !groovy.existsSync()) {
    stderr.writeln('Folder android/ belum ada. Jalankan dulu dari root proyek:');
    stderr.writeln('  flutter create --platforms=android --org id.ac.telkomuniversity .');
    exit(1);
  }

  if (kts.existsSync()) {
    _patchKts(kts);
  } else {
    _patchGroovy(groovy);
  }
  if (manifest.existsSync()) _patchManifest(manifest);
  stdout.writeln('Selesai. Jalankan: flutter clean && flutter pub get');
}

void _patchKts(File f) {
  var s = f.readAsStringSync();
  s = s.replaceAll(RegExp(r'minSdk\s*=\s*[^\n]+'), 'minSdk = 26');
  if (!s.contains('isCoreLibraryDesugaringEnabled')) {
    s = s.replaceFirst(
      'compileOptions {',
      'compileOptions {\n        isCoreLibraryDesugaringEnabled = true',
    );
  }
  if (!s.contains('desugar_jdk_libs')) {
    s += '\ndependencies {\n    coreLibraryDesugaring("$desugarLib")\n}\n';
  }
  f.writeAsStringSync(s);
  stdout.writeln('✔ ${f.path} diperbarui');
}

void _patchGroovy(File f) {
  var s = f.readAsStringSync();
  s = s.replaceAll(
    RegExp(r'minSdk(Version)?\s*=?\s*flutter\.minSdkVersion'),
    'minSdkVersion 26',
  );
  if (!s.contains('coreLibraryDesugaringEnabled')) {
    s = s.replaceFirst(
      'compileOptions {',
      'compileOptions {\n        coreLibraryDesugaringEnabled true',
    );
  }
  if (!s.contains('desugar_jdk_libs')) {
    s += "\ndependencies {\n    coreLibraryDesugaring '$desugarLib'\n}\n";
  }
  f.writeAsStringSync(s);
  stdout.writeln('✔ ${f.path} diperbarui');
}

void _patchManifest(File f) {
  var s = f.readAsStringSync();

  const permissions = [
    'android.permission.POST_NOTIFICATIONS',
    'android.permission.RECEIVE_BOOT_COMPLETED',
  ];
  for (final p in permissions) {
    if (!s.contains(p)) {
      s = s.replaceFirst(
        '<application',
        '<uses-permission android:name="$p"/>\n    <application',
      );
    }
  }

  if (!s.contains('ScheduledNotificationReceiver')) {
    const receivers = '''
        <receiver android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver" />
        <receiver android:exported="false"
            android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
                <action android:name="android.intent.action.QUICKBOOT_POWERON" />
                <action android:name="com.htc.intent.action.QUICKBOOT_POWERON"/>
            </intent-filter>
        </receiver>
    </application>''';
    s = s.replaceFirst('</application>', receivers);
  }

  s = s.replaceAll(
    RegExp(r'android:label="[^"]*"'),
    'android:label="JejakKarbon"',
  );
  f.writeAsStringSync(s);
  stdout.writeln('✔ ${f.path} diperbarui');
}
