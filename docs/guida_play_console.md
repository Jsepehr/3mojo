# Guida: pubblicare Lemani su Google Play

Cosa fare, nell'ordine, per portare l'app su Play Console. Lo stato tecnico è questo (verificato
con una build di release): `com.lemani.app`, versione `1.0.0+1`, `minSdk 24`, `targetSdk 36`,
`bundleRelease` riuscita (AAB di circa 62 MB). Per la checklist legale completa vedi
[privacy/checklist_prima_del_lancio.md](privacy/checklist_prima_del_lancio.md); per il server
[guida_primo_server.md](guida_primo_server.md).

## 0. Cosa deve esistere prima

| Cosa | Perché |
|---|---|
| **Account sviluppatore Google Play** (25 $ una tantum, per organizzazione se si può) | Senza non si carica nulla. L'organizzazione richiede il numero D-U-N-S e tempi di verifica più lunghi. |
| **Server vero con HTTPS** | La release accetta solo `API_BASE_URL=https://…`. Vedi [guida_primo_server.md](guida_primo_server.md). |
| **Informativa privacy pubblicata** a un URL stabile | Play Console la chiede. Pagine pronte in [sito_pubblico/](sito_pubblico/README.md), da copiare nel sito `jsepehr.github.io`: informativa `https://jsepehr.github.io/lemani/privacy.html`. |
| **Standard di sicurezza per i minori** (app Social e Dating) | Stessa cartella: `https://jsepehr.github.io/lemani/child-safety.html`. In Play Console si indicano questo URL, il referente (Sepehr Amini, `amini.sep@gmail.com`) e si autocertifica il meccanismo di segnalazione nell'app. |
| **Email di sicurezza** | Fatta: `amini.sep@gmail.com` in `lib/core/config/safety_contact.dart`. |

## 1. Segnaposto da compilare nell'app

| File | Stato |
|---|---|
| `lib/core/config/safety_contact.dart` | Fatto (`amini.sep@gmail.com`) |
| `lib/core/config/privacy_policy_info.dart` | Titolare, email e URL fatti. Restano da confermare nome dell'hosting, durata dei log e garanzie USA (`TODO(privacy)`) |
| `lib/core/config/app_store_links.dart`, `app_update_config.dart` | Link alla scheda Play (si sa solo dopo aver creato l'app) |
| `lib/core/config/store_config.dart` | ID prodotto Android (vedi §4) |
| `lib/core/config/attestation_config.dart` | Numero del progetto Google Cloud, solo se si accende Play Integrity |

## 2. Chiave di firma (una volta sola)

Passi completi in [privacy/checklist_prima_del_lancio.md](privacy/checklist_prima_del_lancio.md) §2.1.
In breve:

```bash
~/.jdks/azul-17.0.20/Contents/Home/bin/keytool -genkeypair -v \
  -keystore ~/lemani-upload-keystore.jks -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload
cp android/key.properties.example android/key.properties   # poi compilarlo
```

Il `.jks` e le password vanno custoditi in due posti separati: con Play App Signing, se si perde
la chiave di upload Google la può reimpostare, ma serve l'account. `key.properties` è escluso da git.

## 3. Costruire il bundle

```bash
cp config/release.example.json config/release.json     # compilare i valori veri
scripts/build_release.sh android --check               # controlla la configurazione
scripts/build_release.sh android                       # crea l'AAB firmato e offuscato
```

Il file finale è `build/release/release_lemani_<versione>_<build>.aab` (per esempio `release_lemani_1.0.0_3.aab`: senza `+`, che in un nome di file può dare problemi nei caricamenti da browser). Lo crea `scripts/name_release.sh`, chiamato da `build_release.sh`; per un test senza i controlli sui pagamenti: `scripts/build_android.sh aab --api-url https://…` (anche `apk` o `both`). I simboli di Dart vanno in
`symbols/<versione>/android` (non in git): **conservarli**, servono a leggere i crash.
Ad ogni nuovo caricamento alzare il numero dopo il `+` in `pubspec.yaml` (`1.0.0+2`).

Se `scripts/build_release.sh` si ferma perché `REAL_PAYMENTS` non è `true` o mancano gli ID dei
prodotti, vuol dire che i pagamenti non sono ancora configurati: per un **primo test interno**
senza pagamenti si può costruire a mano
`flutter build appbundle --release --obfuscate --split-debug-info=symbols/test --dart-define=API_BASE_URL=https://…`
(il paywall resta "Non disponibile", e col server in `PAYWALL_MODE=free` non serve).

## 4. Prodotto in-app (solo quando si accendono i pagamenti)

Play Console → Monetizza → Prodotti → Prodotti in-app: un prodotto **gestito (consumabile)**,
ID per esempio `com.lemani.app.unlock_2h`, prezzo 0,99/1 €. Poi ID in `StoreConfig`,
`GOOGLE_PACKAGE_NAME=com.lemani.app` e le credenziali sul server: `guida_per_sviluppatori.md` §3.6.

## 5. Scheda dello store e dichiarazioni

1. **Crea l'app** (nome Lemani, lingua predefinita, app gratuita, dichiarazioni sui contenuti).
2. **Sicurezza dei dati (Data safety)**: le risposte pronte sono in
   [privacy/store_privacy.md](privacy/store_privacy.md). Se cambia ciò che l'app raccoglie, aggiornale.
3. **Posizione in primo piano**: l'app usa il permesso `FOREGROUND_SERVICE_LOCATION` (servizio in
   primo piano con notifica), **non** `ACCESS_BACKGROUND_LOCATION`. Play Console chiede la
   **dichiarazione dei servizi in primo piano** (tipo "posizione", motivo: restare visibili alle
   persone vicine mentre si è online) e di solito un **breve video** che mostra la funzione e la
   notifica. Il testo di spiegazione si ricava da `UiLocationDisclosure`.
4. **Classificazione dei contenuti**: app di incontri, solo adulti (18+).
5. **Pubblico di destinazione**: solo adulti, non rivolta ai minori.
6. **App di incontri / contenuti generati dagli utenti**: indicare i meccanismi di sicurezza già
   presenti, cioè Blocca e Segnala, moderazione lato server, contatto di sicurezza ([Safety] nel
   drawer).
7. **Screenshot** (almeno 2 per telefono) e **icona** 512×512: usare la **demo dichiarata**
   ("Prova la demo"), perché sul telefono vero `FLAG_SECURE` impedisce gli screenshot.
8. **Accesso per i revisori**: nelle note scrivere "Nessun account: toccare *Prova la demo* nella
   schermata iniziale per vedere persone e chat dimostrative senza server né posizione".

## 6. Percorso di rilascio consigliato

1. **Test interno** (fino a 100 tester, senza revisione lunga): carica l'AAB, aggiungi le email,
   prova l'installazione dal link.
2. **Test chiuso**: gli account personali nuovi devono avere almeno 12 tester per 14 giorni prima
   della produzione (non vale per gli account di organizzazione).
3. **Produzione** con rilascio a scaglioni (per esempio 10 % → 50 % → 100 %).

## 7. Prima del primo caricamento: controlli

- [ ] `flutter analyze` e `flutter test` senza errori.
- [ ] Prova su **telefoni Android veri**: controllo del volto (`android.media.FaceDetector`),
      posizione in primo piano, notifica del servizio, riconnessione.
- [ ] `git status` pulito: `android/key.properties` e `*.jks` non devono comparire.
- [ ] Traduzioni de/es/fr/ar riviste da un madrelingua.
