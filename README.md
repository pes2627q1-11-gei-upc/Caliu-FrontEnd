# Caliu · FrontEnd

<p align="center">
  <img src="docs/assets/banner.svg" alt="Caliu: Sent el Caliu, enamora’t de la cultura catalana" width="100%">
</p>

App mòbil **Flutter** de **Caliu**: mapa i agenda d’esdeveniments culturals a Catalunya (equip **Cultura't** · PES FIB-UPC · grup 11).

<p align="center">
  <a href="https://github.com/pes2627q1-11-gei-upc/Caliu-FrontEnd/actions/workflows/ci-flutter.yml"><img src="https://github.com/pes2627q1-11-gei-upc/Caliu-FrontEnd/actions/workflows/ci-flutter.yml/badge.svg?branch=main" alt="CI Flutter"></a>
  <img src="https://img.shields.io/badge/Flutter-stable-02569B?logo=flutter&logoColor=white" alt="Flutter">
  <img src="https://img.shields.io/badge/Maps-Google%20Maps-4285F4?logo=googlemaps&logoColor=white" alt="Google Maps">
  <img src="https://img.shields.io/badge/API-Caliu%20Backend-339933?logo=nodedotjs&logoColor=white" alt="API">
</p>

<p align="center">
  <a href="docs/onboarding.md"><b>Onboarding</b></a> ·
  <a href="docs/deploy.md"><b>Deploy</b></a> ·
  <a href="docs/sonarcloud.md"><b>SonarCloud i cobertura</b></a> ·
  <a href="docs/sprint-1.md"><b>Sprint 1</b></a> ·
  <a href="CONTRIBUTING.md"><b>Contribuir</b></a> ·
  <a href="https://github.com/pes2627q1-11-gei-upc/Caliu-Backend"><b>Backend</b></a> ·
  <a href="https://github.com/pes2627q1-11-gei-upc/Caliu-Backend/blob/development/docs/openapi.yaml"><b>OpenAPI</b></a>
</p>

## Què fa

- **Mapa** amb esdeveniments propers (geolocalització) i **clustering** de marcadors (#114; el zoom en tocar un clúster és la #115).
- **Fitxa** d’esdeveniment amb imatge, categories, lloc i enllaç web oficial quan hi ha `url`. **Veure ruta** obre les indicacions a Google Maps quan l’esdeveniment té una ubicació o un lloc concret.
- **Compartir** des de la fitxa obre el menú del dispositiu amb les dades originals, la mateixa data i horari que la fitxa, les etiquetes traduïdes i l’enllaç oficial HTTP/HTTPS quan està disponible. No genera cap enllaç públic de Caliu.
- **Assoliments** des de **Perfil → Compte**: catàleg de medalles amb el progrés real del compte (`GET /achievements`). El check-in hi compta a l'instant, i la pantalla es recarrega en estirar cap avall, amb el botó «Actualitza» i en tornar a l'app (#251).
- **Cerca i filtres** (text, categories/chips, radi).
- Parla amb el backend **només** per HTTP/JSON; contracte: OpenAPI del repo backend.
- **Veure al mapa** des de la fitxa centra el mapa de Caliu en l’esdeveniment i obre la previsualització del marcador quan hi ha coordenades.
- **Avís de medalles** (H.U #18): si un check-in nou desbloqueja medalles, la fitxa ho avisa amb un diàleg que permet obrir els Assoliments. El backend no diu quines medalles desbloqueja el check-in, així que l'app compara `GET /achievements` d'abans i de després. Si alguna consulta falla, el check-in funciona igual però sense avís.
- **Afegir al calendari** obre un esborrany a Google Calendar amb el lloc i l’enllaç oficial, si estan disponibles. Si l’agenda només indica el dia, l’esborrany és de dia sencer. Si hi ha hora d’inici però falta la de fi, proposa una durada de 2 hores. Si l’interval dura 14 dies o més, proposa avui quan ja està en curs (segons el dia de Madrid), o el primer dia si encara no ha començat. En els intervals amb hora manté l’hora d’inici i proposa 2 hores, sense superar el final real de l’activitat. Les activitats llargues ja finalitzades no mostren el botó. S’utilitza `/calendar/render` per obrir l’esborrany a Android.

El selector de radi de la cerca permet aplicar entre 1 i 50 km, d'1 en 1, des de la
ubicació real, amb un valor inicial de 5 km. El filtre es comparteix amb el
mapa i es pot treure sense perdre els altres filtres de cerca.
«Filtrar» s'obre com una pantalla completa, amb cerca, categories i targetes
de data; es tanca amb la creu o el botó enrere. El contingut es pot desplaçar
i el botó d'aplicar queda fix a baix, dins de la zona segura.
El lliscador actualitza només la previsualització i el recompte. «Aplicar
filtres» confirma tots els canvis a la cerca i al mapa; la creu i el botó
enrere els descarten. Els límits de l'API continuen sent 0,1–500 km;
el selector de la interfície ofereix 1–50 km.
Comarca i Municipi són selectors amb les localitats retornades per
`GET /events/locations`. En escollir una comarca, el municipi es restableix
i només s'ofereixen els seus municipis. Cal desplegar primer aquest endpoint
al backend; si no està disponible, es mostra un error amb opció de reintentar.
Si una localitat seleccionada ja no surt al catàleg, es conserva al selector
fins que l'usuari la canviï o restableixi els filtres.

## Arrencada ràpida

Requisits: [Flutter](https://docs.flutter.dev/get-started/install) (stable), Android SDK, Docker Desktop (per l’API local), clau **Maps SDK for Android**.

```powershell
git clone https://github.com/pes2627q1-11-gei-upc/Caliu-FrontEnd.git
cd Caliu-FrontEnd
flutter pub get
```

1. Configura la clau de Maps (secció següent).
2. Aixeca el backend i defineix `API_BASE_URL`.
3. Executa:

```powershell
flutter run --dart-define=API_BASE_URL=http://IP_DEL_PC:3000
```

## Secrets (Maps)

La clau **no** es puja a GitHub.

1. Copia [`android/local.properties.example`](android/local.properties.example) → `android/local.properties` (Flutter ja pot haver creat `sdk.dir` / `flutter.sdk`).
2. Afegeix:

```properties
MAPS_API_KEY=la_teva_clau_aqui
```

3. Activa **Maps SDK for Android** a Google Cloud Console.
4. `android/local.properties` està al `.gitignore`. No posis mai la clau al `AndroidManifest.xml`.

## Login amb Google

El login amb Google està activat per defecte a l'APK i al web amb el client web públic de Caliu (`GOOGLE_WEB_CLIENT_ID`, el mateix del backend), sense haver de passar `--dart-define`. Es pot sobreescriure amb `--dart-define=GOOGLE_WEB_CLIENT_ID=altre-client.apps.googleusercontent.com` o `.env` amb `--dart-define-from-file=.env`. Per desactivar-lo i amagar el botó, passa `--dart-define=GOOGLE_WEB_CLIENT_ID=` (o un valor buit a `.env`). Configuració per a web, Android i iOS: [`docs/google-login.md`](docs/google-login.md).

Les alertes dels preferits també estan activades per defecte: silenciar un preferit desactiva el recordatori «Hi aniré» d'aquell esdeveniment (#270, #271, #272). Per desactivar la campana, compila amb `--dart-define=FAVORITE_ALERTS=false` o posa `FAVORITE_ALERTS=false` a `.env` i passa `--dart-define-from-file=.env`.

Els GIFs del xat dels esdeveniments es cerquen a [KLIPY](https://klipy.com) directament des de l'app i s'envien com un missatge amb l'URL del GIF (el backend no canvia). Per activar el botó de GIF cal una clau de KLIPY: `--dart-define=KLIPY_API_KEY=...` o `KLIPY_API_KEY=...` a `.env`. Sense clau, el botó no es mostra. Al web de testing la clau surt del secret `KLIPY_API_KEY` del repo.

## Backend local

Cal el repo [Caliu-Backend](https://github.com/pes2627q1-11-gei-upc/Caliu-Backend) amb `.env` (copieu `.env.example` allà).

Per al flux d'usuaris de Sprint 1, utilitza la branca `development` del backend
i el desplegament de Render corresponent. El contracte actualitzat és a
[`docs/openapi.yaml` de `development`](https://github.com/pes2627q1-11-gei-upc/Caliu-Backend/blob/development/docs/openapi.yaml).

```powershell
cd Caliu-Backend
docker compose up -d mongo api-node
curl.exe http://localhost:3000/health
```

Dades: `docker compose exec api-node npm run seed` (només Mongo local) o dades d’Atlas. Comprova:

```powershell
curl.exe "http://localhost:3000/events?lat=41.3851&lng=2.1734&radiusKm=15&limit=5"
```

### URL de l’API des del mòbil

| Entorn | Base URL | Com |
|--------|----------|-----|
| Emulador Android | `http://10.0.2.2:3000` | `flutter run` (default) |
| Mòbil físic **USB** | `http://127.0.0.1:3000` | `.\scripts\run-mobil.ps1` (`adb reverse`) |
| Mòbil físic Wi‑Fi | `http://IP_DEL_PC:3000` | mateixa xarxa; a eduroam sovint falla → USB |
| Demo / profe (Render) | `https://caliu-api.onrender.com` | APK o `flutter run` amb aquesta URL |

API pública (Render): https://caliu-api.onrender.com/health  

```powershell
flutter run --dart-define=API_BASE_URL=https://caliu-api.onrender.com
# o APK:
flutter build apk --dart-define=API_BASE_URL=https://caliu-api.onrender.com
```

> Al pla free de Render el servei pot estar adormit: la primera petició pot trigar ~30–60 s.

**Mòbil per USB (recomanat):**

```powershell
# Backend en marxa + cable + depuració USB
.\scripts\run-mobil.ps1
```

A l’app, pestanya **Perfil** → «Estat del servidor» (ha de sortir verd / Connectat).

Més detall: [docs/onboarding.md](docs/onboarding.md).

## Provar a la web

L'app final és **només Android**, però també es compila per a web perquè la puguem provar des de l'ordinador sense emulador ni mòbil. Guia completa: [docs/deploy-web.md](docs/deploy-web.md).

### Versió desplegada (sempre activa)

**https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/**

- Es publica a **cada push a `development`** si el CI passa (format, anàlisi, tests i SonarCloud). Workflow [`ci-flutter.yml`](.github/workflows/ci-flutter.yml). També es pot llançar a mà.
- Fa servir l'API de Render (`https://caliu-api.onrender.com`).
- Si no veus l'últim canvi: **Ctrl + Shift + R** (el navegador guarda la versió anterior uns minuts).

**Panell d'administració:** https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/admin/ (només comptes amb rol d'administrador; vegeu [docs/deploy-web.md](docs/deploy-web.md#5-panell-dadministració-web-hu-237)).

### En local

Des de l'arrel del repo:

```powershell
.\scripts\run-web.ps1
```

- Obre Chrome a `http://localhost:5000` amb hot reload (`r` a la terminal per recarregar, `R` per reiniciar).
- Agafa la clau de Maps d'`android/local.properties` (genera `web/maps_config.js`, que no es puja).
- Fa servir l'API de `.env` si existeix (copia `.env.example` → `.env`); si no, Render.

Per comprovar que compila com al deploy:

```powershell
flutter build web --release --dart-define=API_BASE_URL=https://caliu-api.onrender.com
python -m http.server 5000 --directory build\web   # obre http://localhost:5000
```

### Si no carreguen esdeveniments

1. **Render s'adorm** (pla gratuït): obre https://caliu-api.onrender.com/health, espera `{"status":"ok"}` (fins a 1 min) i recarrega.
2. **F12 → Console:** si surt un error de **CORS**, el port no és el 5000 o falta l'origen a `CORS_ORIGINS` de Render.
3. **Mapa gris:** falta la clau a `android/local.properties` o la *Maps JavaScript API* no està activada.

> Abans de tancar una H.U, prova-la també al mòbil: permisos, notificacions i rendiment real no es poden validar a web.

## Stack

| Peça | Tecnologia |
|------|------------|
| UI | Flutter (Material) |
| Mapa | `google_maps_flutter` |
| Ubicació | `geolocator` |
| HTTP | `http` |
| Enllaços | `url_launcher` |
| API | Caliu-Backend (`GET /events`, …) |

### Compte i preferències

- En arribar a la pantalla principal amb sessió iniciada (login, registre o
  sessió desada), es demana primer el permís de notificacions i després el
  d'ubicació. Aquesta seqüència només s'intenta un cop per instal·lació, amb
  el flag `initial_permissions_requested` a `shared_preferences`. Si s'ha
  desactivat «usar la meva ubicació», no es demana ubicació. Denegar permisos
  no bloqueja l'app; els controls de «Hi aniré», mapa i check-in es mantenen.
  Sense sessió, obrir el mapa demana la ubicació amb l'explicació habitual.
  Si ja s'ha demanat des del mapa, el login posterior no la torna a demanar.

- A **Perfil → Compte → Notificacions**, amb la sessió iniciada, es poden activar
  o desactivar les notificacions d'**esdeveniments propers** i **missatges del xat**.
  Els valors es carreguen amb `GET /users/me/settings`; cada interruptor envia
  només el seu camp (`nearbyEvents` o `chatMessages`) amb `PATCH /users/me/settings`
  (backend #274). El canvi és immediat i, si falla, es reverteix i es mostra un
  error. Si falla la càrrega, es pot reintentar. No es desen còpies locals ni es
  modifica el permís d'ubicació del dispositiu.

- A **Perfil → Compte → Idioma**, disponible també sense sessió, es pot triar
  **Dispositiu**, **Català**, **Español** o **English**. La tria es desa localment
  entre sessions i s’aplica sense reiniciar. Dispositiu segueix l’idioma del
  sistema, amb català com a fallback. La interfície, les validacions i els
  errors locals es mostren en l’idioma triat. Els esdeveniments, els preferits,
  les recomanacions, el calendari, l’activitat i l’historial es demanen al backend
  amb `lang=ca|es|en` i es recarreguen en canviar l’idioma. El mode demostració
  no es tradueix.

- El registre (`POST /auth/register`) crea el compte i retorna `{ user, token, tokenType, expiresIn }`; l'app desa el JWT amb `flutter_secure_storage` i entra al perfil sense un segon login.
- L'inici de sessió usa `POST /auth/login` amb email i contrasenya. En reiniciar l'app, es recupera el token segur i es consulta `GET /users/me`.
- El perfil es consulta i modifica amb `GET /users/me` i `PATCH /users/me` (només username). No s'utilitza cap ruta `/profile`.
- Les preferències es consulten i substitueixen amb `GET`/`PUT /users/me/preferences`; el selector obté el catàleg de `GET /events/categories`.
- Els preferits, les alertes, les preferències i el radi només es desen al backend (H.U #27). Al dispositiu només es guarden el token de sessió, l'idioma de l'app, si ja s'ha fet la petició inicial de permisos, si ja s'ha demanat el permís d'ubicació i si l'usuari vol usar la ubicació (`use_location`, a `shared_preferences`). Les implementacions simulades de preferits i alertes són a `test/support/favorites_mocks.dart` i només les fan servir els tests.
- **Hi aniré** (H.U #17) es desa al backend (tasca #241): el botó de la fitxa fa `PUT`/`DELETE /events/{id}/going` i la pestanya del perfil llegeix `GET /users/me/going`. Si l'acte ja ha acabat o s'ha arxivat (409), el botó torna a l'estat anterior i ho explica. La versió simulada és a `test/support/going_mocks.dart`, només per als tests.
- El logout envia `POST /auth/logout` amb el token actual i després l'elimina del dispositiu. Si no hi ha connexió, es pot reintentar o tancar només localment; aquesta segona opció no confirma la revocació remota.
- **Eliminar el compte** (H.U #33) demana dues confirmacions; a la segona cal escriure la contrasenya, que s'envia a `DELETE /users/me` com a `{ "password" }` (tasca #306 del backend; amb una contrasenya incorrecta respon 403 i es pot tornar a provar). Si el servidor respon 204, s'esborra el token i les dades del compte del dispositiu i l'app torna a Inici. Si falla, la sessió es manté i es mostra l'error.
- Totes les peticions autenticades envien `Authorization: Bearer <token>`. Per ús públic, configura una URL HTTPS.

## Calendari personal (H.U #236)

Des de **Perfil → Compte → Calendari** es poden consultar els esdeveniments
preferits i els marcats amb **«Hi aniré»**. No inclou l'historial d'assistència.
La graella mensual marca tots els dies de cada activitat; tocar un dia en
mostra la llista i tocar un esdeveniment n'obre la fitxa. Els mesos, els dies
i els estats buits segueixen l'idioma de l'app (ca/es/en).

El repositori consulta `GET /users/me/calendar?from=YYYY-MM-DD&to=YYYY-MM-DD`
amb el JWT de la sessió actual. El rang inclou `from` i exclou `to`, en
`Europe/Madrid`, i la resposta és
`{ items: [{ _id, title, startDate, endDate, sources? }] }`.
El subtítol de cada acte indica **Preferits**, **Hi aniré** o tots dos segons
`sources` (`favorite`, `going`). S'ignoren els valors desconeguts; si el camp
falta, no és una llista o no conté cap origen reconegut, es manté el text
genèric «Preferits i «Hi aniré»» per compatibilitat amb el backend antic.
Els actes que travessen diversos dies es retallen al mes visible i es mostren
un sol cop per dia. La fitxa consulta `GET /events/{id}` per carregar les dades
completes. Si falta sessió es demana iniciar-la; els altres errors mostren una
opció de reintentar. No hi ha dades de demostració ni cap fallback simulat.

Els tests del calendari fan servir el repositori real amb un client HTTP
simulat; no necessiten backend, comptes reals ni connexió a serveis externs.

## Estructura (`lib/`)

```
lib/
├── main.dart
├── config.dart              # API_BASE_URL (dart-define)
├── map_view.dart
├── search_screen.dart
├── profile_screen.dart      # compte autenticat i estat API (GET /health)
├── login_screen.dart        # inici de sessió (POST /auth/login)
├── register_screen.dart     # registre d'usuari (POST /auth/register)
├── event_detail_screen.dart
├── data/                    # auth_api.dart i auth_session.dart (JWT segur)
├── theme/
├── widgets/
└── scripts/run-mobil.ps1    # adb reverse + flutter run
```

## Estat (Sprint 1)

| Funcionalitat | Estat |
|---------------|--------|
| Mapa + markers | Fet |
| Fitxa d’esdeveniment | Fet |
| Cerca / filtres / chips | Fet |
| Registre, inici de sessió i perfil | Formularis, sessió JWT segura, consulta/edició del perfil i tancament de sessió |
| Desplegament públic + APK release | API a Render; APK pendents de compartir |

El nom d’usuari és únic sense distingir majúscules (el backend respon `409` si
ja està en ús) i es pot editar des del perfil. Les preferències només poden
incloure categories del catàleg del backend. La foto i el correu no formen part
dels camps editables de `PATCH /users/me`.

Les validacions del client exigeixen usernames de 3–30 caràcters Unicode i
contrasenyes d'almenys 8 caràcters Unicode, fins a 72 bytes UTF-8, sense controls
ni valor buit o només d'espais. El servidor continua sent qui valida la
unicitat i el contracte final.

## Com treballem

- Branques `main` / `development` i `feature/<id>-<nom>` → PR (vegeu [CONTRIBUTING.md](CONTRIBUTING.md))
- Commits: `task #<id>: resum en imperatiu` (≤ 50 caràcters el resum)
- Contracte API: no inventar camps; seguir [`docs/openapi.yaml` de `development`](https://github.com/pes2627q1-11-gei-upc/Caliu-Backend/blob/development/docs/openapi.yaml)

## Equip

**Cultura't · Caliu** — PES 2026-27 Q1 · FIB-UPC · grup 11.

Gestió de tasques a **Taiga** (projecte *Cultura't - Caliu*; enllaç intern de l’equip).
