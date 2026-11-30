/// Textos del flux d'ubicació al mapa (fàcils de moure a ARB més endavant).
abstract final class MapLocationStrings {
  static const rationaleTitle = 'Ubicació';
  static const rationaleBody =
      'Caliu fa servir la teva ubicació per centrar el mapa i mostrar-te esdeveniments a prop. '
      'No la compartim amb tercers.';
  static const rationaleContinue = 'Continuar';
  static const rationaleNotNow = 'Ara no';

  static const bannerDenied =
      'Sense ubicació: explora Catalunya o cerca per comarca i municipi.';
  static const bannerDeniedForever =
      'Permís d\'ubicació bloquejat. Obre la configuració per activar-lo.';
  static const bannerServiceOff = 'Els serveis d\'ubicació estan desactivats.';
  static const bannerGpsFailed = 'No s\'ha pogut obtenir el GPS.';

  static const settings = 'Configuració';
  static const retry = 'Reintentar';
  static const openSettingsTitle = 'Permís d\'ubicació';
  static const openSettingsBody =
      'Has bloquejat l\'accés a la ubicació. Sense aquest permís no podem centrar el mapa a la teva posició.\n\n'
      'Vols obrir la configuració de l\'app per activar-lo?';
  static const openSettingsConfirm = 'Obrir configuració';

  static const comarcaLabel = 'Comarca';
  static const municipalityLabel = 'Municipi';
  static const allComarques = 'Totes les comarques';
  static const allMunicipalities = 'Tots els municipis';
  static const locationsLoadError =
      'No s\'han pogut carregar les comarques i els municipis.';
  static const noEventsForPlace =
      'Cap esdeveniment amb ubicació per a aquesta localitat.';
  static const eventsLoadError =
      'No s\'han pogut carregar els esdeveniments.';
}
