/// Il contatto pubblicato per sicurezza e segnalazioni (Apple, guideline
/// 1.2: un'app con contenuti generati dagli utenti deve pubblicare un modo
/// per contattare chi la gestisce). È **l'unico** posto in cui è scritto:
/// lo mostra la pagina "Sicurezza e segnalazioni" (`UiSafety`).
///
/// Deve restare una casella **presidiata**: la stessa dell'informativa
/// (`PrivacyPolicyInfo.privacyEmail`) e delle pagine pubbliche
/// (`docs/sito_pubblico/`).
class SafetyContact {
  const SafetyContact._();

  static const email = 'amini.sep@gmail.com';
}
