/**
 * Crea el formulari de Google de les proves amb usuaris reals (tasca #318).
 *
 * Ús: a https://script.google.com, projecte nou, enganxar aquest fitxer i
 * executar `crearFormulari`. El formulari es crea al Drive de qui l'executa
 * i no recull correus (respostes anònimes). Les preguntes són les de
 * docs/proves-usuaris/guio-sessio.md.
 */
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
