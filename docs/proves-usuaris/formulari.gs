/**
 * Crea el formulari de Google de les proves amb usuaris reals (tasca #318).
 *
 * Ús: a https://script.google.com, projecte nou, enganxar aquest fitxer i
 * executar `crearFormulari`. El formulari es crea al Drive de qui l'executa
 * i no recull correus (respostes anònimes). Les preguntes són les de
 * docs/proves-usuaris/guio-sessio.md.
 *
 * Serveix tant per a les sessions guiades com per a la prova a distància
 * (tasca #319): la secció «Prova l'app» porta l'enllaç a la versió web i les
 * tasques perquè la persona les faci sola i apunti si les ha aconseguit i quant
 * ha trigat.
 */
const APP_URL = 'https://pes2627q1-11-gei-upc.github.io/Caliu-FrontEnd/';

function crearFormulari() {
  const form = FormApp.create('Caliu: prova amb usuaris');
  form
    .setDescription(
      'Gràcies per provar Caliu. Aquest formulari és anònim i dura uns 5 minuts. ' +
        'Avaluem l’app, no a tu.'
    )
    .setCollectEmail(false)
    .setProgressBar(true);

  const scale = (title) =>
    form
      .addScaleItem()
      .setTitle(title)
      .setBounds(1, 5)
      .setLabels('Gens d’acord', 'Molt d’acord')
      .setRequired(true);
  const choice = (title, options) =>
    form.addMultipleChoiceItem().setTitle(title).setChoiceValues(options).setRequired(true);

  form.addSectionHeaderItem().setTitle('Perfil');
  choice('Franja d’edat', ['18–25', '26–45', '46–65', 'Més de 65']);
  choice('Amb quina freqüència fas servir apps al mòbil?', [
    'Cada dia',
    'Alguns cops per setmana',
    'Poc',
  ]);
  choice('Amb quina freqüència vas a activitats culturals?', [
    'Cada setmana',
    'Cada mes',
    'Poques vegades',
  ]);
  choice('Com has fet la prova?', ['Sessió guiada', 'A distància, sense observador']);
  choice('On has provat l’app?', ['Mòbil Android', 'iPhone', 'Ordinador']);

  form
    .addPageBreakItem()
    .setTitle('Prova l’app')
    .setHelpText(
      'Obre ' + APP_URL + ' (millor al mòbil). Abans de començar, crea un compte ' +
        '(pot ser de prova): sense compte no es poden guardar preferits. Després fes ' +
        'aquestes tasques una a una, sense ajuda, i mira el rellotge quan comencis ' +
        'cada tasca. Si en una tasca passes de 3 minuts, deixa-la i passa a la ' +
        'següent. Els codis (T1, T2…) són els del guió de les sessions guiades.'
    );
  const tasca = (title, help) => {
    form.addSectionHeaderItem().setTitle(title).setHelpText(help);
    choice('Ho has aconseguit? (' + title + ')', [
      'Sí, sense problemes',
      'Sí, però m’ha costat',
      'No ho he aconseguit',
    ]);
    choice('Quant has trigat? (' + title + ')', [
      'Menys de 30 segons',
      'Entre 30 i 60 segons',
      'Entre 1 i 2 minuts',
      'Més de 2 minuts',
    ]);
  };
  tasca('T1', 'Busca un concert que es faci aquest cap de setmana i guarda’l com a preferit.');
  choice('Quants tocs has fet a la T1, aproximadament?', ['3 o menys', 'Entre 4 i 6', 'Més de 6']);
  tasca('T2', 'Posa l’app en castellà o en anglès. Després torna-la al català.');
  tasca('T3', 'Mira al mapa quins plans hi ha a prop d’on ets ara.');
  tasca(
    'T6',
    'Abans de començar a cronometrar, guarda un altre esdeveniment com a preferit ' +
      '(així en tindràs dos). Després, envia a algú un enllaç amb aquests dos ' +
      'preferits (no cal que l’enviïs de debò).'
  );
  tasca('T7', 'Demana al xat un pla per a aquest dissabte a la tarda.');

  form.addPageBreakItem().setTitle('La teva opinió');

  form.addSectionHeaderItem().setTitle('Facilitat d’ús');
  scale('He trobat fàcilment un esdeveniment que m’interessava.');
  scale('Guardar un esdeveniment com a preferit ha estat ràpid.');
  scale('Sabia en tot moment on era dins l’app i com tornar enrere.');
  form.addParagraphTextItem().setTitle('Quina tasca t’ha costat més? Per què?');

  form.addSectionHeaderItem().setTitle('Idioma');
  scale('Canviar l’idioma ha estat fàcil.');
  form
    .addParagraphTextItem()
    .setTitle('Has vist algun text sense traduir o mal traduït? On?');

  form.addSectionHeaderItem().setTitle('Aparença i accessibilitat');
  scale('L’app té un aspecte agradable.');
  scale('Totes les pantalles semblen de la mateixa app.');
  scale('Els textos es llegeixen bé (mida i contrast).');
  choice('Fas servir lletra gran o el lector de pantalla al mòbil?', ['Sí', 'No']);

  form.addSectionHeaderItem().setTitle('Valoració general');
  form
    .addScaleItem()
    .setTitle('Recomanaries Caliu a un amic?')
    .setBounds(0, 10)
    .setLabels('Gens probable', 'Molt probable')
    .setRequired(true);
  form.addParagraphTextItem().setTitle('Què és el que més t’ha agradat?');
  form.addParagraphTextItem().setTitle('Què canviaries o t’ha molestat?');

  Logger.log('Per respondre: ' + form.getPublishedUrl());
  Logger.log('Per editar: ' + form.getEditUrl());
}
