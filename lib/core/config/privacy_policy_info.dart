/// L'unico posto con i dati dell'**informativa privacy** che dipendono dal
/// titolare: chi è, come lo si contatta, dove è pubblicata. Li mostra la
/// pagina `UiPrivacyPolicy`; [publicUrl] va anche nelle schede degli store
/// (App Store Connect → Privacy Policy URL, Play Console → Contenuti
/// dell'app → Norme sulla privacy). Il contatto di sicurezza resta in
/// `SafetyContact`.
///
/// Titolare, contatto e URL sono quelli veri (titolare: persona fisica).
/// Restano da **confermare** hosting, durata dei log e garanzie per gli Stati
/// Uniti (`TODO(privacy)` sotto), perché dipendono dal fornitore che si
/// sceglierà per il server. Le pagine pubbliche (`docs/sito_pubblico/`) devono
/// dire le stesse cose. Il testo dell'informativa è negli ARB (`privacy_*`): se cambia
/// nella sostanza si alzano [version] e [lastUpdated], e lo si dice
/// nell'app (sezione "Modifiche").
class PrivacyPolicyInfo {
  const PrivacyPolicyInfo._();

  /// Versione del testo dell'informativa mostrato nell'app.
  static const version = 1;

  /// Data dell'ultimo aggiornamento del testo (mese da 1 a 12): uguale a
  /// quella delle pagine pubbliche.
  static const lastUpdatedYear = 2026;
  static const lastUpdatedMonth = 11;
  static const lastUpdatedDay = 6;

  static DateTime get lastUpdated =>
      DateTime(lastUpdatedYear, lastUpdatedMonth, lastUpdatedDay);

  /// Titolare del trattamento: una persona fisica, a titolo personale.
  /// TODO(privacy): se serve (consulente), aggiungere residenza o sede.
  static const controller = 'Sepehr Amini';

  /// Casella per le richieste privacy (diritti, consenso, reclami): la
  /// stessa del contatto di sicurezza (`SafetyContact`).
  static const privacyEmail = 'amini.sep@gmail.com';

  /// Contatto del Responsabile della protezione dei dati, se nominato
  /// (`null` = non nominato: la riga non si mostra).
  /// TODO(privacy): decidere (DPIA §8, punto 1).
  static const String? dpoContact = null;

  /// Il fornitore di hosting dei server e il Paese (responsabile art. 28).
  /// Deve restare uguale nella pagina pubblica (`docs/sito_pubblico/`).
  /// TODO(privacy): verificare con l'assistenza IONOS (server@ionos.it) che il
  /// contratto includa il DPA dell'art. 28 GDPR e conservare la risposta.
  static const hostingProvider =
      'IONOS SE (Germania), con i server in un data center nell\'Unione europea';

  /// Per quanto il fornitore di hosting tiene i log tecnici (IP e orari).
  /// TODO(privacy): impostarlo davvero sul server (raccomandazione DPIA:
  /// ≤ 7 giorni) prima di pubblicare.
  static const hostingLogRetention = 'fino a 7 giorni';

  /// Le garanzie per i trasferimenti verso gli Stati Uniti (Apple, Google).
  /// TODO(privacy): verificare con il consulente.
  static const transferSafeguards =
      'Data Privacy Framework UE-USA o clausole contrattuali tipo';

  /// Indirizzo web stabile dell'informativa pubblicata (richiesto dagli
  /// store). Pagine in `docs/sito_pubblico/lemani/`, da copiare nel sito.
  static const publicUrl = 'https://jsepehr.github.io/lemani/privacy.html';

  /// Pagina pubblica degli standard di sicurezza per i minori (Play Console,
  /// norme "Child Safety Standards" per le app Social e Dating).
  static const childSafetyUrl =
      'https://jsepehr.github.io/lemani/child-safety.html';
}
