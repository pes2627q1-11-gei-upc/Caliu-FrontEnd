# SonarCloud i cobertura

Projecte: [Caliu-FrontEnd](https://sonarcloud.io/dashboard?id=pes2627q1-11-gei-upc_Caliu-FrontEnd).

La CI conserva el format, l'anàlisi, els tests i el llindar del 80 % de línies.
Després envia `coverage/lcov.info` a SonarCloud amb `sonar.dart.lcov.reportPaths`.
L'escaneig espera el Quality Gate i falla si no el supera.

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
