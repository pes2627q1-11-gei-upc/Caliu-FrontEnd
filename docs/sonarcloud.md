# SonarCloud i cobertura

Projecte: [Caliu-FrontEnd](https://sonarcloud.io/dashboard?id=pes2627q1-11-gei-upc_Caliu-FrontEnd).

La CI conserva el format, l'anàlisi, els tests i el llindar del 80 % de línies.
Després envia `coverage/lcov.info` a SonarCloud amb `sonar.dart.lcov.reportPaths`.
L'escaneig espera el Quality Gate i falla si no el supera.

## Abast de les mètriques

La versió actual de SonarCloud analitza el projecte complet i avisa que
`sonar.sources` i `sonar.tests` ja no tenen efecte. Es fa servir
`sonar.test.inclusions=test/**` per identificar les proves, i se n'exclouen
explícitament la cobertura i les duplicacions. Les proves continuen passant
per `flutter test`, l'anàlisi estàtica i el format de la CI.

Els `lib/l10n/app_localizations*.dart`, generats per `flutter gen-l10n`, i els
`GeneratedPluginRegistrant.*` queden fora de l'anàlisi Sonar. Es conserven les
traduccions ARB i tot el codi escrit a mà, inclosos `app_messages.dart`, les
pantalles i els clients HTTP. No s'exclou cap funcionalitat de la cerca ni
es canvien els mínims del Quality Gate o del pas del 80 % de cobertura de la CI.

Després del push, comprova que els tests ja no apareixen com a codi de producció
al resum de cobertura i que els duplicats assenyalats no provenen dels fitxers
generats. Les mètriques anteriors no s'actualitzen fins a una anàlisi nova.

## Activació

1. Comprova que el projecte està vinculat al repositori i que la branca principal
   de SonarCloud és `development`.
2. Genera un token des de My Account → Security amb un compte que tingui
   **Execute Analysis** al projecte. Crear el token no concedeix aquest permís.
3. Desa'l a GitHub → Settings → Secrets and variables → Actions com a secret
   de repositori `SONAR_TOKEN`. No l'enganxis al codi, al xat ni a la PR.
4. Quan la branca estigui preparada per executar la CI, desactiva Automatic
   Analysis a SonarCloud → Administration → Analysis Method i utilitza GitHub Actions.
5. Puja la branca i comprova l'execució del pas SonarCloud: commit correcte,
   cobertura de Dart importada i Quality Gate resolt.

Sense token, una PR interna o un push falla explícitament després dels tests.
Les PR de forks executen les proves, però ometen Sonar perquè no reben secrets.
No s'utilitza `pull_request_target` per executar codi d'una PR amb credencials.

El mínim del 80 % de la CI i el Quality Gate de Sonar són controls diferents.
El Gate pot valorar només codi nou; cal consultar també les incidències globals.
Per fer-lo obligatori al merge, comprova els checks requerits de GitHub després
de la primera anàlisi. Aquest canvi no modifica les proteccions del repositori.

Referència: [Cobertura de Dart a SonarCloud](https://docs.sonarsource.com/sonarqube-cloud/analyzing-source-code/test-coverage/dart-test-coverage).
