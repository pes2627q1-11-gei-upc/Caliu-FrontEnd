# Guió de la sessió guiada amb usuaris reals

Tasca #318 (HU «Fer enquestes a amics/família per provar RNF», stakeholders reals).

L'objectiu és provar Caliu amb persones que no la coneixen. Volem validar els requisits no funcionals amb dades objectives i trobar problemes d'usabilitat. Les sessions es fan a la tasca #319 i l'anàlisi, a la #320.

## Què es valida

| RNF | Què es mira a la sessió | Com es mesura |
|---|---|---|
| RNF-05 Facilitat d'ús | Trobar un esdeveniment i marcar-lo com a preferit | Temps (< 60 s) i tocs (≤ 3 per acció principal), sense ajuda |
| RNF-04 Idiomes | Canviar l'idioma de l'app | Ho aconsegueix sense ajuda; textos traduïts |
| RNF-01 Velocitat | Esdeveniments propers al mapa | Segons des que s'obre el mapa fins que surten els marcadors (< 2 s) |
| RNF-06 Accessibilitat | Lletra gran del sistema i contrast | La interfície s'adapta i es llegeix bé (observació + formulari) |
| RNF-07 Aparença | Coherència visual | Formulari (escala 1–5) |
| RNF-08 Robustesa | Secció de mobilitat (WayGo) a la fitxa | Si WayGo falla, la fitxa funciona igual |
| RNF-10 Entorn físic | Mòbil de la persona (si és Android) | Model, versió d'Android i mida de pantalla |

## Perfils

Almenys 5 persones alienes a l'equip, de perfils i edats diferents. Intentem cobrir:

- 18–25 anys, molt habituat al mòbil.
- 26–45 anys, usuari habitual d'apps d'oci.
- 46–65 anys.
- Més de 65 anys o algú poc habituat a les apps.
- Una persona que consulti l'agenda cultural en castellà o anglès, si pot ser.

## Preparació (abans de cada sessió)

- [ ] APK de l'última versió de `development` instal·lada al mòbil de prova (o al de la persona, si és Android 8.0 o superior).
- [ ] Sessió tancada i idioma per defecte (català), amb la ubicació activada.
- [ ] Un compte de prova creat per a la persona (o que en creï un a la tasca 7, si es vol provar el registre).
- [ ] Cronòmetre i el [full de l'observador](full-observador.csv) a punt.
- [ ] Formulari de Google preparat (vegeu [Formulari](#formulari)).

## Desenvolupament (uns 20 minuts)

### 1. Benvinguda (2 min)

Llegir a la persona, amb les nostres paraules:

> Gràcies per ajudar-nos. Estem provant Caliu, una app per trobar plans culturals a Catalunya. Avaluem l'app, no a tu: si alguna cosa costa, és culpa de l'app. Et demanarem unes tasques curtes i que ens diguis en veu alta què penses mentre les fas. No t'ajudarem durant les tasques, però pots dir «em rendeixo» en qualsevol moment. No guardem el teu nom ni cap dada personal: només l'edat aproximada i el teu mòbil.

Demanar el consentiment verbal per prendre notes (sense gravar la pantalla si no ho accepta).

### 2. Tasques (12 min)

Per a cada tasca: llegir l'enunciat, posar en marxa el cronòmetre quan la persona toca la pantalla i aturar-lo quan acaba o es rendeix. Apuntar el temps, els tocs, si ho ha aconseguit sense ajuda i on ha dubtat. No donar pistes; si passa de 3 minuts, es dona per no completada i se segueix.

Totes les tasques comencen a la pantalla inicial (pestanya **Inici**).

| # | Enunciat per a la persona | Èxit | Objectiu (RNF) |
|---|---|---|---|
| T1 | «Busca un concert que es faci aquest cap de setmana i guarda'l per no perdre'l.» | El concert surt a **Perfil › Preferits** | < 60 s i ≤ 3 tocs per acció (RNF-05) |
| T2 | «Posa l'app en castellà.» (o en anglès, si la persona ho prefereix) | L'app mostra els textos en el nou idioma | Sense ajuda (RNF-04, RNF-05) |
| T3 | «Mira quins plans hi ha a prop d'on som ara.» | Veu el mapa amb marcadors al voltant | Marcadors en < 2 s (RNF-01); ≤ 3 tocs |
| T4 | «Obre un dels esdeveniments del mapa i mira com hi podries arribar en bici o cotxe elèctric.» | Veu la secció de mobilitat (o el missatge si no n'hi ha) | La fitxa funciona encara que WayGo falli (RNF-08) |
| T5 | «Afegeix aquest esdeveniment al teu calendari.» | S'obre l'afegir a Google Calendar | ≤ 3 tocs des de la fitxa |
| T6 | «Envia a un amic un enllaç amb dos dels teus preferits.» | Es crea l'enllaç i s'obre el full de compartir | Sense ajuda |
| T7 | «Demana al xat un pla per a aquest dissabte a la tarda.» | El xat respon amb esdeveniments | Sense ajuda |
| T8 | (Observador) Posar la lletra del sistema al màxim i tornar a fer T1 ràpid | Els textos no es tallen ni se solapen | RNF-06 |

La T6 necessita la selecció múltiple dels preferits (tasca #345). Si l'APK encara no la porta, se salta.

Si queda temps: «Torna l'app al català» (comprovar que troba el mateix camí que a T2).

### 3. Formulari (5 min)

Passar el mòbil o un ordinador amb el formulari. La persona el respon sola.

### 4. Tancament (1 min)

Agrair-li la participació i preguntar si vol afegir alguna cosa. Tornar el mòbil a l'estat inicial (tancar la sessió, català, lletra normal).

## Què apuntar (full de l'observador)

Una fila per persona i tasca a [`full-observador.csv`](full-observador.csv). Es pot importar a un full de càlcul de Google:

- `participant`: P1, P2… (mai el nom).
- `perfil`: franja d'edat i hàbit amb el mòbil.
- `mobil`: model, versió d'Android i polzades (RNF-10).
- `tasca`: T1–T8.
- `temps_s` i `tocs`.
- `completada`: `si`, `amb_ajuda` o `no`.
- `observacions`: on ha dubtat, què ha dit en veu alta, errors.

Per a la T1 i la T3 es comprova directament l'RNF:

- **RNF-05:** T1 en menys de 60 s, sense ajuda, i cap acció principal de més de 3 tocs.
- **RNF-01:** a la T3, els marcadors apareixen en menys de 2 s des que es veu el mapa.

## Prova a distància

Si no es pot quedar amb la persona, se li envien dos enllaços: el de la versió web de l'app (<https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/>) i el del formulari. La secció «Prova l'app» del formulari li explica les tasques i recull si les ha aconseguit i quant ha trigat. A distància no es poden mesurar els tocs exactes ni el temps del mapa (RNF-01), ni provar la lletra gran (T8) ni les notificacions: aquestes dades surten només de les sessions guiades. Es pot fer servir el mateix formulari a les dues modalitats; la pregunta «Com has fet la prova?» permet separar-les.

Si el formulari es crea amb un compte de la UPC, per defecte només el poden respondre usuaris de la UPC. Cal canviar-ho a **Publicat › Enquestats › Gestiona › Visualització d'enquestat: Tothom que tingui l'enllaç**.

## Formulari

Es crea a Google Forms amb l'script [`formulari.gs`](formulari.gs):

1. Obrir <https://script.google.com>, crear un projecte nou i enganxar-hi el contingut de `formulari.gs`.
2. Executar la funció `crearFormulari` i acceptar els permisos (només crea el formulari al Drive de qui l'executa).
3. Al registre d'execució surten l'enllaç per respondre i el d'edició. Les respostes es poden enllaçar a un full de càlcul des de la pestanya **Respostes**.

El formulari és anònim (no recull correus) i té aquestes preguntes (a la sessió guiada, l'observador ja apunta el temps de cada tasca i la secció «Prova l'app» es pot omplir amb ell):

**Perfil**
1. Franja d'edat (18–25, 26–45, 46–65, més de 65).
2. Amb quina freqüència fas servir apps al mòbil? (cada dia, alguns cops per setmana, poc).
3. Amb quina freqüència vas a activitats culturals? (cada setmana, cada mes, poques vegades).
4. Com has fet la prova? (sessió guiada, a distància sense observador).
5. On has provat l'app? (mòbil Android, iPhone, ordinador).

**Prova l'app** (secció pròpia, amb l'enllaç a la versió web)
Una selecció de les tasques del guió, amb els mateixos codis: T1 (concert del cap de setmana a preferits), T2 (canviar l'idioma i tornar al català), T3 (mapa a prop), T6 (enllaç amb dos preferits; abans en guarda un segon) i T7 (xat per dissabte a la tarda). Per a cadascuna: si ho ha aconseguit (sense problemes, li ha costat, no) i quant ha trigat (< 30 s, 30–60 s, 1–2 min, > 2 min). A la T1 també els tocs aproximats (≤ 3, 4–6, > 6). El compte es crea abans de començar a cronometrar.

**Facilitat d'ús (RNF-05)** — escala 1 (gens d'acord) a 5 (molt d'acord)
6. He trobat fàcilment un esdeveniment que m'interessava.
7. Guardar un esdeveniment com a preferit ha estat ràpid.
8. Sabia en tot moment on era dins l'app i com tornar enrere.
9. Quina tasca t'ha costat més? (resposta oberta)

**Idioma (RNF-04)**
10. Canviar l'idioma ha estat fàcil (1–5).
11. Has vist algun text sense traduir o mal traduït? (sí/no i on)

**Aparença i accessibilitat (RNF-06, RNF-07)**
12. L'app té un aspecte agradable (1–5).
13. Totes les pantalles semblen de la mateixa app (1–5).
14. Els textos es llegeixen bé (mida i contrast) (1–5).
15. Fas servir lletra gran o el lector de pantalla al mòbil? (sí/no)

**Valoració general**
16. Recomanaries Caliu a un amic? (0–10)
17. Què és el que més t'ha agradat?
18. Què canviaries o t'ha molestat?

## Després de les sessions (tasca #320)

- Calcular, per a cada tasca, la mitjana i el màxim de temps i tocs, i el percentatge de persones que la completen sense ajuda.
- Indicar si es compleixen l'RNF-05 i l'RNF-01 amb les dades del full de l'observador.
- Resumir les respostes del formulari (mitjana de cada pregunta de l'1 al 5 i comentaris repetits).
- Registrar cada problema detectat com a issue de GitHub (o història nova al backlog), amb la tasca i el participant on ha sortit.
- Deixar el resum a `docs/proves-usuaris/resultats.md` i a la memòria.
