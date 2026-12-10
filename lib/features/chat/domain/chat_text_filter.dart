/// Filtro dei messaggi di chat: un elenco chiuso di insulti pesanti, minacce,
/// violenza sessuale e richieste di nudi, nelle sei lingue dell'app.
///
/// Per l'utente: il messaggio non parte e vede subito perché
/// (`ObjectionableMessageFailure`, regola in `SendMessageUseCase`). Il
/// **server** ripete lo stesso controllo (`server/lib/src/chat_text_filter.dart`:
/// non si aggira con un client modificato) e risponde `rejected`
/// `objectionableText`.
///
/// **Questo file e quello del server devono restare identici** da
/// `class ChatTextFilter` in poi: lo verifica `chat_text_filter_test.dart`.
/// Cambiare l'elenco = cambiarlo in entrambi.
///
/// È un filtro **prudente**, non un moderatore: confronta parole intere
/// (mai pezzi di parola) dopo aver tolto accenti, trucchi con numeri e
/// simboli (`f0ck`, `p*tta`), lettere ripetute e punti o spazi tra le
/// lettere (`f.u.c.k`). Il resto lo fanno Blocca e Segnala.
library;

/// Esito del controllo su un testo.
class ChatTextFilter {
  ChatTextFilter._();

  /// `true` se [text] contiene un termine dell'elenco.
  ///
  /// Cifre e simboli sono ambigui (`0` può essere "o" o "u", `*` una vocale
  /// qualunque): il testo si controlla con ogni lettura alternativa.
  static bool isObjectionable(String text) {
    // Le letture alternative servono solo se c'è un simbolo ambiguo: negli
    // altri casi (quasi tutti) basta un solo confronto.
    final readings = _ambiguous.hasMatch(text) ? _readings : _baseReading;
    for (final overrides in readings) {
      if (_matches(text, overrides)) return true;
    }
    return false;
  }

  static bool _matches(String text, Map<String, String> overrides) {
    final tokens = _tokens(text, overrides);
    if (tokens.isEmpty) return false;
    for (final token in tokens) {
      if (_blockedWords.contains(token)) return true;
      if (_allowedWords.contains(token)) continue;
      // Parole attaccate ("troiabuttano"): per poche radici lunghe, che non
      // compaiono in parole innocenti, basta che il pezzo ci sia.
      for (final stem in _blockedStems) {
        if (token.contains(stem)) return true;
      }
    }
    // Frasi: confronto sul testo normalizzato, con spazi ai bordi.
    final spaced = ' ${tokens.join(' ')} ';
    for (final phrase in _blockedPhrases) {
      if (spaced.contains(' $phrase ')) return true;
    }
    return false;
  }

  static final RegExp _ambiguous = RegExp(r'[01*]');

  static const List<Map<String, String>> _baseReading = [{}];

  /// Letture alternative dei simboli ambigui, oltre a quella di base.
  static const List<Map<String, String>> _readings = [
    {},
    {'0': 'u'},
    {'1': 'l'},
    {'*': 'a'},
    {'*': 'i'},
    {'*': 'o'},
    {'*': 'e'},
  ];

  /// Parole del testo, normalizzate. Le lettere isolate di fila
  /// (`f u c k`, `f.u.c.k`) vengono riunite in una sola parola.
  static List<String> _tokens(
    String text, [
    Map<String, String> overrides = const {},
  ]) {
    final normalized = _normalize(text, overrides);
    final raw = normalized.split(RegExp(r'[^a-z؀-ۿ]+'))
      ..removeWhere((t) => t.isEmpty);
    final tokens = <String>[];
    final run = StringBuffer();
    void flushRun() {
      if (run.isNotEmpty) {
        tokens.add(_collapse(run.toString()));
        run.clear();
      }
    }

    for (final token in raw) {
      if (token.length == 1) {
        run.write(token);
      } else {
        flushRun();
        tokens.add(_collapse(token));
      }
    }
    flushRun();
    return tokens;
  }

  static String _normalize(String text, Map<String, String> overrides) {
    final out = StringBuffer();
    for (final rune in text.toLowerCase().runes) {
      final char = String.fromCharCode(rune);
      out.write(overrides[char] ?? _substitutions[char] ?? char);
    }
    return out.toString();
  }

  /// Riduce le lettere ripetute a una (`fuuuck` → `fuck`), sia nel testo sia
  /// nell'elenco, così "puttana" e "putana" coincidono.
  static String _collapse(String word) {
    final out = StringBuffer();
    String? last;
    for (final rune in word.runes) {
      final char = String.fromCharCode(rune);
      if (char != last) out.write(char);
      last = char;
    }
    return out.toString();
  }

  /// Accenti, trucchi con cifre e simboli, varianti arabe.
  static const Map<String, String> _substitutions = {
    'à': 'a', 'á': 'a', 'â': 'a', 'ä': 'a', 'ã': 'a', 'å': 'a',
    'è': 'e', 'é': 'e', 'ê': 'e', 'ë': 'e',
    'ì': 'i', 'í': 'i', 'î': 'i', 'ï': 'i',
    'ò': 'o', 'ó': 'o', 'ô': 'o', 'ö': 'o', 'õ': 'o',
    'ù': 'u', 'ú': 'u', 'û': 'u', 'ü': 'u',
    'ñ': 'n', 'ç': 'c', 'ß': 's',
    '0': 'o', '1': 'i', '3': 'e', '4': 'a', '5': 's', '7': 't',
    '@': 'a', r'$': 's', '!': 'i', '*': 'u',
    // Arabo: tā marbūṭa → hā, alif maqṣūra → yā, alif con segni → alif.
    'ة': 'ه', 'ى': 'ي', 'أ': 'ا', 'إ': 'ا', 'آ': 'ا',
  };

  static final Set<String> _blockedWords = {
    ..._english,
    ..._italian,
    ..._german,
    ..._spanish,
    ..._french,
    ..._arabic,
  }.map(_collapse).toSet();

  /// Radici bloccate anche dentro una parola più lunga o attaccata ad altre.
  static final List<String> _blockedStems = _stems.map(_collapse).toList();

  /// Parole innocenti che contengono una radice (cognomi, piatti): passano.
  static final Set<String> _allowedWords = _allowed.map(_collapse).toSet();

  static final List<String> _blockedPhrases = _phrases
      .map((phrase) => _tokens(phrase).join(' '))
      .toList();

  static const _english = [
    'fuck',
    'fucker',
    'fucking',
    'motherfucker',
    'cunt',
    'bitch',
    'whore',
    'slut',
    'cocksucker',
    'nigger',
    'nigga',
    'faggot',
    'fag',
    'retard',
    'retarded',
    'rape',
    'rapist',
    'raping',
    'pedo',
    'pedophile',
    'nudes',
    'kys',
    'fuc',
    'fck',
    'fuk',
    'fuq',
    'fucc',
  ];

  static const _italian = [
    'puttana',
    'troia',
    'zoccola',
    'frocio',
    'ricchione',
    'mongoloide',
    'stupro',
    'stuprare',
    'stupratore',
    'pedofilo',
    'fottiti',
    'ammazzati',
    'merdoso',
  ];

  static const _german = [
    'hurensohn',
    'fotze',
    'wichser',
    'schlampe',
    'missgeburt',
    'vergewaltigen',
    'vergewaltiger',
    'vergewaltigung',
    'pedophil',
    'arschloch',
    'ficken',
  ];

  static const _spanish = [
    'puta',
    'putas',
    'hijoputa',
    'hijodeputa',
    'maricon',
    'zorra',
    'violador',
    'violar',
    'violacion',
    'pedofilo',
    'matate',
    'cabron',
  ];

  static const _french = [
    'pute',
    'putain',
    'salope',
    'encule',
    'enculer',
    'connard',
    'connasse',
    'violeur',
    'violer',
    'pedophile',
    'pedo',
    'nique',
  ];

  static const _arabic = [
    'شرموطه',
    'عاهره',
    'قحبه',
    'اغتصاب',
    'مغتصب',
    'انتحر',
    'sharmouta',
    'sharmuta',
    'kahba',
    'ibnelkalb',
  ];

  static const _stems = [
    'puttan',
    'buttana',
    'troia',
    'fuck',
    'nigger',
    'pedofil',
    'pedophil',
    'hurensohn',
    'wichser',
    'encul',
    'connard',
    'putain',
    'vergewaltig',
  ];

  static const _allowed = [
    'troiano',
    'troiani',
    'troiana',
    'troiane',
    'puttanesca',
  ];

  static const _phrases = [
    'kill yourself',
    'kill you',
    'i will kill',
    'send nudes',
    'go die',
    'ti uccido',
    'ti ammazzo',
    'vaffanculo',
    'va fan culo',
    'ich bring dich um',
    'ich töte dich',
    'geh sterben',
    'te voy a matar',
    'hijo de puta',
    'vete a morir',
    'va te faire foutre',
    'nique ta mere',
    'je vais te tuer',
    'ابن الكلب',
    'سأقتلك',
  ];
}
