# Login amb Google (H.U #233)

L'app envia l'ID token de Google a `POST /auth/google`. El backend el verifica amb el seu `GOOGLE_WEB_CLIENT_ID`, així que **l'audiència del token ha de ser el client web** del projecte de Google Cloud, a totes les plataformes.

El login amb Google està activat per defecte a l'APK i al web, sense `--dart-define`, amb el client web públic de Caliu: `140070008408-miu9e5a62dpjfbm1r4u27bqfunr2rt2t.apps.googleusercontent.com`.

Per desactivar-lo i amagar el botó «Continua amb Google», compila amb `--dart-define=GOOGLE_WEB_CLIENT_ID=` o defineix `GOOGLE_WEB_CLIENT_ID=` a `.env` i passa `--dart-define-from-file=.env`. Un valor explícitament buit anul·la el client per defecte.

## Client web (totes les plataformes)

El client ID no és cap secret. Per sobreescriure el valor per defecte, passa'l en compilar:

```bash
flutter run --dart-define=GOOGLE_WEB_CLIENT_ID=xxxx.apps.googleusercontent.com
```

o posant-lo a `.env` (vegeu `.env.example`) i fent servir `--dart-define-from-file=.env`.

## Web

Al web Google obliga a fer servir el seu botó (Google Identity Services); l'app el mostra en lloc del nostre.

A Google Cloud, el client web ha de tenir com a **Authorized JavaScript origins** les adreces des d'on s'obre l'app:

- En local: `http://localhost:5000` (el port de `scripts/run-web.ps1`).
- La versió desplegada (la URL de `docs/deploy-web.md`).

Al CI (`.github/workflows/ci-flutter.yml`), la variable de repositori `GOOGLE_WEB_CLIENT_ID` només es passa al build si té un valor. Si és buida o no existeix, s'utilitza el client per defecte.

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
