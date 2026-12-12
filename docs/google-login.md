# Login amb Google (H.U #233)

L'app envia l'ID token de Google a `POST /auth/google`. El backend el verifica amb el seu `GOOGLE_WEB_CLIENT_ID`, així que **l'audiència del token ha de ser el client web** del projecte de Google Cloud, a totes les plataformes.

Sense `GOOGLE_WEB_CLIENT_ID` l'app compila igual i el botó «Continua amb Google» no surt.

## Client web (totes les plataformes)

El client ID no és cap secret. Es passa en compilar:

```bash
flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=xxxx.apps.googleusercontent.com
```

o posant-lo a `.env` (vegeu `.env.example`) i fent servir `--dart-define-from-file=.env`.

## Web

Al web Google obliga a fer servir el seu botó (Google Identity Services); l'app el mostra en lloc del nostre.

A Google Cloud, el client web ha de tenir com a **Authorized JavaScript origins** les adreces des d'on s'obre l'app:

- En local: `http://localhost:5000` (el port de `scripts/run-web.ps1`).
- La versió desplegada (la URL de `docs/deploy-web.md`).

Perquè surti a la versió desplegada, el pas `flutter build web` del CI (`.github/workflows/ci-flutter.yml`) ha de rebre també `--dart-define=GOOGLE_WEB_CLIENT_ID=...`.

## Android

Cal un **client Android** al mateix projecte de Google Cloud amb:

- Package name: l'`applicationId` (`com.example.caliu`).
- L'empremta **SHA-1** del certificat amb què se signa l'APK. Cada ordinador té el seu certificat de debug, així que cal donar d'alta la SHA-1 de cada persona que ho vulgui provar:

  ```bash
  keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android | grep SHA1
  ```

  (El fitxer es crea la primera vegada que es compila l'app per a Android.)

L'app no necessita el client Android al codi: fa servir el client web com a `serverClientId`. Si la SHA-1 no hi és, el selector falla amb `DEVELOPER_ERROR` (codi 10).

## iOS

Cal compilar amb Xcode (macOS). A Google Cloud cal un **client iOS** amb el bundle ID `com.example.caliu`. Després, a `ios/Runner/Info.plist`:

```xml
<key>GIDClientID</key>
<string>CLIENT_ID_IOS.apps.googleusercontent.com</string>
<key>CFBundleURLTypes</key>
<array>
  <dict>
    <key>CFBundleURLSchemes</key>
    <array>
      <!-- El client ID iOS al revés -->
      <string>com.googleusercontent.apps.CLIENT_ID_IOS</string>
    </array>
  </dict>
</array>
```

També es pot passar el client iOS amb `--dart-define=GOOGLE_IOS_CLIENT_ID=...` en lloc de `GIDClientID`, però l'URL scheme de l'`Info.plist` és obligatori.
