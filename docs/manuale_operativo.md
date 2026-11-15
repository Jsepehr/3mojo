# Manuale operativo di Lemani

Per Sepehr: cosa fare, passo per passo, per gestire Lemani da solo. Fotografia dello stato al **15 novembre 2026** (aggiornata con la parte iOS e gli strumenti per store e tester). Quello che segue è ciò che è stato fatto e verificato; dove un dato è da controllare, c'è scritto.

Le guide di dettaglio restano valide: [guida_play_console.md](guida_play_console.md), [testi_store_e_tester.md](testi_store_e_tester.md) (testi pronti), [guida_primo_server.md](guida_primo_server.md), [../server/deploy/README.md](../server/deploy/README.md), [privacy/](privacy/).

## Indice

1. [La mappa: dove sta cosa](#1-la-mappa-dove-sta-cosa)
2. [Accessi e chiavi: cosa custodire](#2-accessi-e-chiavi-cosa-custodire)
3. [Ogni giorno: controllare che vada tutto bene](#3-ogni-giorno-controllare-che-vada-tutto-bene)
4. [Lavorare sull'app](#4-lavorare-sullapp)
5. [Pubblicare una nuova versione su Play](#5-pubblicare-una-nuova-versione-su-play)
6. [Aggiornare il server](#6-aggiornare-il-server)
7. [Manutenzione periodica e costi](#7-manutenzione-periodica-e-costi)
8. [Se qualcosa non va](#8-se-qualcosa-non-va)
9. [Cambiare le impostazioni](#9-cambiare-le-impostazioni)
10. [Le pagine pubbliche (privacy e minori)](#10-le-pagine-pubbliche-privacy-e-minori)
11. [Segnalazioni e moderazione](#11-segnalazioni-e-moderazione)
12. [Git: cosa committare e cosa no](#12-git-cosa-committare-e-cosa-no)
13. [Cosa resta da fare prima del lancio pubblico](#13-cosa-resta-da-fare-prima-del-lancio-pubblico)
14. [Le risposte date a Play Console](#14-le-risposte-date-a-play-console)
15. [iPhone e iOS](#15-iphone-e-ios)
16. [Collegare il telefono Android](#16-collegare-il-telefono-android)
17. [Materiali dello store: rifarli da soli](#17-materiali-dello-store-rifarli-da-soli)
18. [Tester: raccogliere, invitare, controllare](#18-tester-raccogliere-invitare-controllare)
19. [Rigenerare questo manuale in PDF](#19-rigenerare-questo-manuale-in-pdf)
20. [Quando conviene farsi aiutare](#20-quando-conviene-farsi-aiutare)

---

## 1. La mappa: dove sta cosa

| Cosa | Dove | Note |
|---|---|---|
| **Codice dell'app e del server** | Mac: `/Users/amini/flutter_apps/3mojo` | App in `lib/`, server in `server/`. Repository GitHub `Jsepehr/3mojo` (privato o no: controlla) |
| **Server vero** | VPS IONOS, IP `31.70.170.144` | Indirizzo `https://0kopjen.cserverhost.cloud` (nome dato da IONOS, legato a questo VPS) |
| **Configurazione e segreti del server** | sul VPS: `~/raen/server/deploy/.env` | Non è in git. **Va salvata** (vedi §2) |
| **Chiave di firma Android** | `/Users/amini/lemani-upload-keystore.jks` + `android/key.properties` | Non sono in git. **Vanno salvate** |
| **Chiave SSH** | `~/.ssh/id_ed25519` (e `.pub`) | Serve per entrare nel VPS |
| **Play Console** | play.google.com/console, app `com.lemani.app` | Account sviluppatore personale |
| **Pagine pubbliche** | `https://jsepehr.github.io/lemani/` (repo `Jsepehr/jsepehr.github.io`, cartella `lemani/`) | Sorgente: `docs/sito_pubblico/lemani/` |
| **Simboli per i crash** | `symbols/<versione>/android` | Fuori da git. Da conservare per ogni versione pubblicata |
| **File pronti per Play** | `build/release/release_lemani_<versione>_<build>.aab` | Si ricreano con la build |

**Nomi da ricordare:** per l'utente l'app è **Lemani**; gli identificatori tecnici restano `raen` (cartella sul VPS `~/raen`, utente `raen`, container `raen-raen-1`). Le variabili del server sono `LEMANI_ENV` e `LEMANI_DOMAIN`.

---

## 2. Accessi e chiavi: cosa custodire

Se perdi queste cose, alcune non si recuperano. **Fai una copia di ognuna in due posti diversi** (per esempio un gestore di password e un disco esterno).

| Cosa | Perché è importante | Come copiarla |
|---|---|---|
| **`lemani-upload-keystore.jks` e la sua password** | Senza non puoi caricare nuove versioni su Play (Google può reimpostarla, ma serve l'account e un po' di giorni) | Copia il file; la password è in `android/key.properties` (righe `storePassword` e `keyPassword`, sono uguali) |
| **`.env` del VPS** | Contiene `MODERATION_KEY`, `PAYMENTS_TRANSACTION_HASH_KEY`, `ADMIN_TOKEN`, `METRICS_TOKEN`. Le prime due **non vanno perse né cambiate**: i dati cifrati già scritti non sarebbero più leggibili | `scp raen@0kopjen.cserverhost.cloud:~/raen/server/deploy/.env ~/Documents/lemani-env-BACKUP` poi nel gestore di password |
| **Chiave SSH** `~/.ssh/id_ed25519` | Entri nel VPS solo con questa (l'accesso con password è spento). Se la perdi, entri dalla console web di IONOS e ne installi una nuova | Copia il file `id_ed25519` (la parte **privata**) in un posto sicuro |
| **Account Google (`amini.sep@gmail.com`)** | È l'account di Play Console | Attiva la verifica in due passaggi |
| **Account IONOS** | Gestisce il VPS | Attiva la verifica in due passaggi, se c'è |
| **Account GitHub** | Repo del codice e del sito | Verifica in due passaggi |

**Regola:** nessuna di queste cose va in chat, in email o in git.

---

## 3. Ogni giorno: controllare che vada tutto bene

### Quanta gente usa l'app

Da **qualsiasi cartella**, con il comando corto:

```bash
lemani-stats
```

(Funziona dopo aver aperto un terminale nuovo; è un alias in `~/.zshrc` che lancia lo script. Se non lo trova: `source ~/.zshrc`.)

Oppure, dalla **cartella del progetto** (`~/flutter_apps/3mojo`; se sei dentro `scripts/`, usa `./server_stats.sh`):

```bash
scripts/server_stats.sh
```

> Attenzione: scrivendo solo `server_stats.sh` dà "command not found". Serve il percorso (`scripts/…` o `./…`) oppure `lemani-stats`.

Mostra in italiano le persone online adesso e i totali (Start, End, richieste, chat, blocchi, segnalazioni salvate), con le **novità dall'ultima lettura**. Il numero più utile è **"Sessioni avviate con Start"**.

- `scripts/server_stats.sh --reset` riparte da zero.
- I contatori sono totali dall'avvio del server: se il server si riavvia, ripartono da 0 e lo script lo dice.

### Il server è vivo?

```bash
curl https://0kopjen.cserverhost.cloud/
```

Deve rispondere `{"service":"3mojo","status":"ok"}`. Se non risponde, vai al §8.

### Log in tempo reale (senza IP né nomi)

```bash
ssh raen@0kopjen.cserverhost.cloud 'cd ~/raen/server/deploy && docker compose logs -f raen'
```

Si ferma con **Ctrl+C**. Per vedere solo gli errori:

```bash
ssh raen@0kopjen.cserverhost.cloud 'cd ~/raen/server/deploy && docker compose logs raen | grep "\"level\":\"error\""'
```

### Stato dei container

```bash
ssh raen@0kopjen.cserverhost.cloud 'cd ~/raen/server/deploy && docker compose ps'
```

Devono esserci `raen-raen-1` (`healthy`) e `raen-caddy-1` (`Up`).

---

## 4. Lavorare sull'app

**Aprire il progetto:** VS Code → cartella `3mojo`. Se VS Code dice che non trova Flutter o Java, i percorsi sono in `.vscode/settings.json`, che sul tuo Mac punta a `/opt/homebrew/share/flutter` e `~/.jdks/azul-17.0.20` (il file è escluso dai commit con `skip-worktree`: vedi §12).

**Controllare che il codice sia a posto**

```bash
flutter analyze          # niente errori
flutter test             # test dell'app
cd server && dart test   # test del server (404 al 10 novembre)
```

**Provare l'app su un telefono (debug)**

```bash
flutter devices                      # elenca i telefoni collegati
flutter run -d <ID> --dart-define=API_BASE_URL=https://0kopjen.cserverhost.cloud
```

Col **cavo USB** è più stabile del debug wireless. Sul telefono: Opzioni sviluppatore → Debug USB acceso; alla finestra "Consentire il debug USB?" tocca Consenti.

**Installare la build di release su un telefono (per provarla come i tester)**

```bash
flutter build apk --release --dart-define=API_BASE_URL=https://0kopjen.cserverhost.cloud
adb install -r build/app/outputs/flutter-apk/app-release.apk
```

Se dà `INSTALL_FAILED_UPDATE_INCOMPATIBLE`, sul telefono c'è una versione firmata con un'altra chiave (per esempio quella di debug): `adb uninstall com.lemani.app` e riprova (si perdono i dati dell'app).

**Per far funzionare l'app col server vero** serve sempre `--dart-define=API_BASE_URL=https://…`. In release l'indirizzo deve iniziare con `https://`.

**iPhone:** richiede il cavo, Xcode e `flutter run`. L'app iOS non è ancora pubblicata (serve un account Apple Developer, che non hai ancora).

---

## 5. Pubblicare una nuova versione su Play

1. **Alza il numero di versione** in `pubspec.yaml`, riga `version: 1.0.0+3`: il numero **dopo il `+`** deve aumentare a ogni caricamento (`+4`, `+5`…). Play rifiuta un numero già usato.
2. **Costruisci l'AAB firmato** (dalla cartella del progetto):

   ```bash
   scripts/build_android.sh aab --api-url https://0kopjen.cserverhost.cloud
   ```

   Crea `build/release/release_lemani_1.0.0_<build>.aab` (per esempio `release_lemani_1.0.0_4.aab`). Il nome non ha il `+`, perché può dare problemi nei caricamenti da browser. I simboli per i crash vanno in `symbols/<versione>/android`: **conservali**.
   - Serve `android/key.properties` (esiste) e il file `.jks` nel percorso indicato lì.
   - Per `apk` o `both` al posto di `aab`, stessa cosa.
   - La versione con i controlli sui pagamenti è `scripts/build_release.sh` e richiede `config/release.json` completo: per ora non serve (pagamenti spenti).
3. **Verifica** che il file sia firmato (facoltativo): `~/.jdks/azul-17.0.20/Contents/Home/bin/jarsigner -verify build/release/release_lemani_1.0.0_4.aab | grep verified`.
4. **Carica su Play Console:** Test → **Test interno** → **Crea nuova release** → carica l'AAB → scrivi le note (vedi sotto) → **Salva** → **Rivedi release** → **Avvia il lancio**.
5. **Note di rilascio** (massimo 500 caratteri, nel formato `<en-US>…</en-US>`; esempio):

   ```
   <en-US>
   Test build 4: [cosa è cambiato in una riga]. Please report any issue to amini.sep@gmail.com
   </en-US>
   ```
6. **Dopo la pubblicazione** la nuova versione arriva ai tester come aggiornamento da Play Store, di solito entro pochi minuti.
7. **Salva le info:** committa il cambio di versione (`git add pubspec.yaml && git commit`).

**Se cambi il server in modo che le vecchie app non funzionino più** (cambio di protocollo): pubblica prima l'app nuova, aspetta che si diffonda e solo dopo aggiorna il server (vedi `server/deploy/README.md` §4).

---

## 6. Aggiornare il server

Il VPS non ha una copia di git: il server si copia dal Mac con `rsync` e si ricostruisce con Docker.

**Quando:** di notte o quando non c'è nessuno online. Un riavvio **chiude tutte le sessioni** (stato in memoria): chi è collegato vede "Server in riavvio" e rifà Start.

**Passi, dal Mac, nella cartella del progetto:**

```bash
# 1. Copia il codice (non tocca .env, i segreti e i dati)
rsync -av --exclude build --exclude .dart_tool --exclude data --exclude .env --exclude secrets \
  server/ raen@0kopjen.cserverhost.cloud:~/raen/server/

# 2. Salva l'immagine attuale (per tornare indietro), costruisci la nuova e riavvia
ssh raen@0kopjen.cserverhost.cloud 'cd ~/raen/server/deploy && \
  docker tag raen-server:latest raen-server:previous && \
  docker compose build raen && \
  docker compose up -d --no-deps raen && \
  sleep 15 && docker compose ps'

# 3. Controlla
curl https://0kopjen.cserverhost.cloud/
scripts/server_stats.sh
```

**Tornare indietro (rollback), se la nuova versione non funziona:**

```bash
ssh raen@0kopjen.cserverhost.cloud 'cd ~/raen/server/deploy && \
  docker tag raen-server:previous raen-server:latest && \
  docker compose up -d --no-deps raen'
```

**Se modifichi `docker-compose.yml` o il `Caddyfile`**, aggiungi `docker compose up -d` (senza `--no-deps raen`) e controlla che siano compatibili con 1 vCPU e 2 GB di RAM (il VPS attuale): il compose è già impostato a `cpus: "1.0"` e `memory: 1024M`.

---

## 7. Manutenzione periodica e costi

### Ogni mese circa

```bash
# aggiornamenti di sicurezza di Ubuntu (dal Mac, entri con la chiave come root)
ssh root@0kopjen.cserverhost.cloud 'apt update && apt -y upgrade'
```

Se dice che serve un riavvio (`/var/run/reboot-required`): `ssh root@0kopjen.cserverhost.cloud reboot`. I container ripartono da soli (`restart: unless-stopped`) e le sessioni online si chiudono. Fallo di notte.

### Cose che si rinnovano da sole
- **Certificato HTTPS:** lo rinnova Caddy (Let's Encrypt), non devi fare nulla. Se un giorno l'app non si collega e `curl` dà un errore di certificato, guarda i log di Caddy: `docker compose logs caddy`.
- **Record di moderazione:** il server li cancella da solo dopo 30 giorni.

### Costi e scadenze (da verificare nel pannello IONOS)
- **VPS S+:** promo di **2 €/mese per i primi 3 mesi**, più **10 € di attivazione**, IVA esclusa (22 %). Dopo la promo il prezzo sale (sulla pagina era barrato **5 €/mese**): controlla nel contratto la data esatta (circa metà febbraio 2027).
- **Rimborso completo** entro 30 giorni dall'ordine (fino a circa il 10 dicembre 2026).
- **Dominio:** non ne hai ancora uno tuo. L'indirizzo `0kopjen.cserverhost.cloud` è di IONOS e legato a questo VPS: se cambi o cancelli il VPS, l'indirizzo cambia e l'app va ricostruita. Per la versione pubblica conviene un dominio (circa 10 €/anno), per esempio `api.tuodominio.it`.
- **Account Play (una tantum):** già pagato.

### Se vuoi più potenza
Da pannello IONOS puoi passare a **VPS M+** (2 vCPU, 4 GB). Cambia solo l'hardware: la procedura è nella guida IONOS, e poi in `.env` puoi alzare `MAX_WS_CONNECTIONS`.

---

## 8. Se qualcosa non va

| Sintomo | Cosa controllare |
|---|---|
| **L'app dice "Nessuna connessione"** | 1) `curl https://0kopjen.cserverhost.cloud/` risponde? 2) Il telefono ha internet? 3) Chiudi l'app del tutto e riaprila, poi Start. 4) VPN o risparmio dati attivi? Il server tiene la sessione solo 45 s: dopo un cambio di rete l'app deve riconnettersi |
| **`curl` non risponde** | `ssh raen@0kopjen.cserverhost.cloud 'cd ~/raen/server/deploy && docker compose ps'`. Se un container è fermo: `docker compose up -d`. Se il VPS non risponde nemmeno a ssh: pannello IONOS → riavvia il server |
| **`raen-raen-1` si riavvia in loop** | `docker compose logs raen`: dice quale controllo di sicurezza è fallito (manca una chiave in `.env`, un token troppo corto, ecc.) |
| **Errore di certificato** | Il nome non punta all'IP, oppure le porte 80/443 sono chiuse. `docker compose logs caddy` mostra il motivo. Il firewall (`ufw`) deve avere OpenSSH, 80 e 443 aperte |
| **I tester non vedono l'app** | Il link del test interno va aperto con **lo stesso account Google** della lista; la release deve essere avviata; aspetta qualche minuto |
| **I telefoni non si vedono** | Servono almeno due telefoni vicini (circa 100 m), fermi da circa 1 minuto, con profili compatibili (per esempio entrambi "Everyone"). Un telefono solo vede la lista vuota |
| **`adb` non vede il telefono** | Col cavo: `adb devices`; debug USB acceso; accetta la finestra sul telefono. Senza cavo: Debug wireless acceso (la porta cambia ogni volta) |
| **Play rifiuta l'AAB** | Di solito il numero dopo il `+` non è aumentato, oppure è firmato con la chiave sbagliata |
| **Non entri più nel VPS** | Hai perso la chiave SSH: pannello IONOS → console del server (web), accedi come root e reinstalla la chiave pubblica in `~/.ssh/authorized_keys` |
| **Il server sembra lento** | `scripts/server_stats.sh` e `ssh root@... 'uptime; free -m'`. Con molta gente la CPU (1 vCPU) è il primo limite: passa a VPS M+ |

---

## 9. Cambiare le impostazioni

Le impostazioni del server stanno in **`~/raen/server/deploy/.env`** sul VPS. Dopo ogni modifica si riavvia:

```bash
ssh raen@0kopjen.cserverhost.cloud
cd ~/raen/server/deploy
nano .env                                  # modifica, Ctrl+O per salvare, Ctrl+X per uscire
docker compose up -d --no-deps raen        # riavvio (chiude le sessioni online)
docker compose logs --since 1m raen        # controlla l'avvio
```

| Cosa vuoi | Come |
|---|---|
| **Tutto gratis** (oggi) | Nel `.env`: `PAYWALL_MODE=free`. Nessuna foto è bloccata |
| **Tornare allo sblocco a pagamento** | Togli la riga `PAYWALL_MODE` (o scrivi `paid`) e riavvia. Per far funzionare gli acquisti servono prima gli account degli store e le credenziali (`guida_per_sviluppatori.md` §3.6) |
| **Più connessioni contemporanee** | `MAX_WS_CONNECTIONS` (oggi 300). Non alzarlo troppo sul VPS attuale (2 GB) |
| **Cambiare la mail dei certificati** | `ACME_EMAIL` |
| **Accendere la verifica del dispositivo** | `ATTESTATION_MODE` (`off`, `log`, `enforce`); procedura in `guida_per_sviluppatori.md` §3.9. Oggi è `off` |

**Non toccare** `MODERATION_KEY` e `PAYMENTS_TRANSACTION_HASH_KEY` dopo il primo uso.

---

## 10. Le pagine pubbliche (privacy e minori)

Sono due pagine statiche, servite da GitHub Pages:
- Informativa privacy: `https://jsepehr.github.io/lemani/privacy.html`
- Standard di sicurezza per i minori: `https://jsepehr.github.io/lemani/child-safety.html`

**Il testo in app e quello sul sito devono dire la stessa cosa.** Il testo dell'informativa in app sta negli ARB (`lib/l10n/app_*.arb`, chiavi `privacy_*`) e nei dati in `lib/core/config/privacy_policy_info.dart`.

**Come aggiornare il sito** (esempio, dopo aver cambiato `docs/sito_pubblico/lemani/privacy.html`):

```bash
cd /tmp && rm -rf sito && git clone https://github.com/Jsepehr/jsepehr.github.io.git sito
cp /Users/amini/flutter_apps/3mojo/docs/sito_pubblico/lemani/privacy.html sito/lemani/privacy.html
cd sito && git add lemani && git commit -m "Lemani: aggiorna privacy" && git push
```

(Se `git push` chiede le credenziali, usa il tuo account GitHub: sul Mac sono già nel portachiavi.) Dopo uno o due minuti la pagina cambia. Controllala in una finestra anonima.

**Quando aggiornarle:** se cambia ciò che l'app raccoglie, mostra o conserva; se cambi hosting; se cambia il contatto. In quel caso aggiorna anche `docs/privacy/` (informativa, registro dei trattamenti, risposte Data safety) e `ios/Runner/PrivacyInfo.xcprivacy`.

---

## 11. Segnalazioni e moderazione

- Quando un utente segnala una persona, il server salva un **record cifrato** (selfie, motivo, ora) per 30 giorni, solo se la sessione è stata segnalata. Se 3 sessioni diverse segnalano la stessa, la sessione viene chiusa.
- **Dichiarazione pubblica:** sul sito hai scritto che controlli le segnalazioni "di norma entro 24 ore", con priorità per quelle sui minori. **È un impegno da rispettare**: se non puoi, cambia il testo del sito (§10) e dell'app.
- **Procedura scritta:** [procedura_moderazione.md](procedura_moderazione.md) (cadenza, cosa fare caso per caso, minori e reati, ricorsi). **Comando di ogni giorno:**
  ```bash
  scripts/moderazione.sh                 # elenco (prima i minorenni, poi i più vecchi)
  scripts/moderazione.sh selfie <id>     # guarda il selfie, file temporaneo
  scripts/moderazione.sh chiudi <id>     # caso chiuso: cancella il record
  ```
  Lo script legge il token sul server via SSH: non lo copi mai.
- **A mano, senza lo script:** gli endpoint `/admin/reports` (token `ADMIN_TOKEN` nel `.env`, solo via HTTPS). Esempi in `server/README.md`:
  ```bash
  # prendi il token dal VPS e usalo qui
  curl -H "Authorization: Bearer <ADMIN_TOKEN>" https://0kopjen.cserverhost.cloud/admin/reports
  curl -H "Authorization: Bearer <ADMIN_TOKEN>" -o selfie.jpg https://0kopjen.cserverhost.cloud/admin/reports/<id>/selfie
  curl -X DELETE -H "Authorization: Bearer <ADMIN_TOKEN>" https://0kopjen.cserverhost.cloud/admin/reports/<id>
  ```
- **Materiale su minori:** non va conservato né diffuso. Va segnalato alle autorità (in Italia, per esempio, la Polizia Postale e delle Comunicazioni). Se hai dubbi, fermati e chiedi aiuto a un legale.
- **Mancano ancora:** far rivedere a un legale la parte su minori e reati; un secondo moderatore di fiducia per quando non puoi controllare; valutare un dispositivo dedicato per vedere i selfie.
- Le mail alla casella `amini.sep@gmail.com` (contatto di sicurezza, privacy e referente minori) vanno lette **regolarmente**.

---

## 12. Git: cosa committare e cosa no

```bash
git status                # cosa è cambiato
git add <file>            # aggiungi file precisi (non "git add .")
git commit -m "Messaggio chiaro"
git push                  # solo quando vuoi inviare i commit a GitHub
```

- **Non committare mai:** `android/key.properties`, i file `.jks`, i file `.env`, i selfie, le email dei tester. Sono già esclusi da `.gitignore`.
- **`ios/Runner.xcodeproj/project.pbxproj`:** oggi nel tuo Mac è modificato da Xcode con il tuo team personale. **Non committarlo così com'è** (rompe la build sull'altro computer). Se vuoi tornare al file del repo: `git checkout -- ios/Runner.xcodeproj/project.pbxproj` (perdi le impostazioni di firma di Xcode, poi vanno rifatte).
- **`.vscode/settings.json`** contiene i percorsi del tuo Mac e non compare nei commit: è marcato con `git update-index --skip-worktree`. Per rimetterlo normale: `git update-index --no-skip-worktree .vscode/settings.json`.
- **Commit non ancora inviati:** i commit fatti in questa sessione sono **locali**, cioè GitHub non li ha. Quando sei pronto: `git push`.

---

## 13. Cosa resta da fare prima del lancio pubblico

**Su Play Console**
- [ ] Completare le sezioni rimaste (scheda dello store, pubblico di destinazione, ecc.) finché la dashboard non mostra tutto completo.
- [ ] Test chiuso con **almeno 12 tester per 14 giorni** (richiesto agli account personali nuovi; verifica la regola nella tua Play Console prima di fidarti). Il Google Group semplifica la raccolta dei tester.
- [ ] Richiedere l'accesso alla produzione.
- [ ] Rileggere le **Notifiche** di Play Console: Google segnala le scadenze delle dichiarazioni.

**Server e infrastruttura**
- [ ] Un **dominio tuo** (e ricostruire l'app con il nuovo indirizzo).
- [ ] **Accettare/verificare il DPA di IONOS** (scrivi a `server@ionos.it`: "il mio contratto include il DPA art. 28 GDPR?" e conserva la risposta). Nota: per i contratti nuovi dovrebbe essere già nelle condizioni generali.
- [ ] Rendere vera la frase "log tecnici del fornitore: fino a 7 giorni" in `privacy_policy_info.dart` e nella pagina, oppure cambiarla.
- [ ] Un **backup** di `.env` e della chiave SSH (§2) se non l'hai già fatto.

**Legale e privacy**
- [ ] Rileggere `docs/privacy/` con un consulente (informativa, DPIA, registro). Sono bozze tecniche, non consulenza legale.
- [ ] Decidere come verificare l'età (oggi è una dichiarazione "ho 18 anni").
- [ ] Controllare nel Play SDK Index se la Play Billing Library raccoglie diagnostica (cambia una risposta del Data safety).

**Pagamenti (quando vuoi attivarli)**
- [ ] Creare il prodotto in-app `com.lemani.app.unlock_2h` in Play Console (guida §4).
- [ ] ID prodotto in `lib/core/config/store_config.dart`, `REAL_PAYMENTS=true`, credenziali nel `.env` (guida §3.6).
- [ ] Aggiornare Data safety (aggiungi "Cronologia acquisti") e il questionario di classificazione (acquisti digitali: Sì).

**Prodotto e testi**
- [ ] Revisione madrelingua di tedesco, spagnolo, francese e arabo (oggi dichiarate nella scheda).
- [ ] `lib/core/config/app_update_config.dart` e `app_store_links.dart`: i link alla scheda su Play (si sa solo dopo la pubblicazione).
- [ ] iPhone: serve un account Apple Developer (circa 99 USD/anno, verifica il prezzo attuale) per pubblicare su App Store.

---

## 14. Le risposte date a Play Console

Serve se devi rifare o correggere un modulo.

| Sezione | Risposta |
|---|---|
| **Accesso all'app** | Parti limitate: sì. Nessun account: istruzioni "No account – demo mode" (usare "How does it work? Try the demo") |
| **Pubblico di destinazione** | Solo 18 anni e oltre. Limita l'accesso ai minori identificati da Google: attivo |
| **Classificazione dei contenuti (IARC)** | Categoria: Social network. Posizione condivisa: **Sì** (consigliato). Acquisti digitali: No (oggi). Blocca/Segnala: Sì. Moderazione della chat: No |
| **Data safety** | Raccolta: sì. Cifrati in transito: sì. Account: no. Cancellazione: sì. **Dati dichiarati:** posizione precisa, orientamento sessuale (facoltativo), foto, messaggi in-app (effimeri), altre azioni, ID dispositivo (Play Integrity), diagnostica. **Non dichiarati:** informazioni finanziarie (finché gli acquisti sono spenti), account, contatti, nome, email, telefono |
| **Funzionalità finanziarie** | Nessuna |
| **Servizi in primo piano (posizione)** | Tipo "Posizione", attività: "Condivisione della posizione avviata dall'utente"; video su YouTube (non in elenco) |
| **Dichiarazione asset AI** | Dipende da come è stata fatta l'icona; vedi la sezione corrispondente |
| **URL informativa privacy** | `https://jsepehr.github.io/lemani/privacy.html` |
| **Scheda dello store** | Titolo ≤ 30 caratteri; descrizione breve ≤ 80 (in inglese); descrizione completa ≤ 4000; icona 512×512; immagine in primo piano 1024×500; 6 screenshot 1080×2160 |

I file grafici pronti sono in `~/Downloads`: `lemani_icona_512.png`, `lemani_immagine_primo_piano_1024x500.png`, `lemani_screenshot/lemani_screenshot_1..6.png`. Se li perdi, si possono rifare: l'icona dal file iOS da 1024 px, l'immagine con HTML renderizzato da Chrome, gli screenshot dalla demo (serve una build senza `FLAG_SECURE`, vedi sotto).

**Fare screenshot o video dallo schermo:** l'app blocca di proposito screenshot e registrazione (`FLAG_SECURE`, in `android/app/src/main/kotlin/com/lemani/app/MainActivity.kt`). Per fare gli screenshot si toglie **temporaneamente** quel blocco, si costruisce l'APK di prova e poi si **ripristina il file** con `git checkout -- android/app/src/main/kotlin/com/lemani/app/MainActivity.kt`. Non pubblicare mai una versione senza il blocco.

---

## 15. iPhone e iOS

**Stato:** l'app gira sul tuo iPhone SE (iOS 26.6.1) come build di **debug lanciata dal Mac**. **Non è mai stata pubblicata su App Store né su TestFlight**: i passi della pubblicazione (§15.7) non sono stati provati su questo progetto, vanno seguiti con attenzione.

### 15.1 Cosa serve
- Il Mac con **Xcode** installato e l'accesso con il tuo Apple ID (Xcode → Impostazioni → Accounts).
- L'iPhone e un **cavo USB** che trasferisce dati.
- Server vero acceso (`curl https://0kopjen.cserverhost.cloud/`).

### 15.2 Preparare l'iPhone (una volta sola)
1. **Modalità sviluppatore:** Impostazioni → Privacy e sicurezza → **Modalità sviluppatore** → attiva e riavvia il telefono. Alla domanda dopo il riavvio, conferma.
2. Collega il cavo; quando compare "Registrare questo computer?" tocca **Registra** e inserisci il codice del telefono.
3. Il telefono deve essere **sbloccato** quando lanci l'app dal Mac.

### 15.3 Provare l'app sull'iPhone (il comando)

```bash
flutter devices                      # cerca la riga "iPhone (mobile)" e copia l'ID (es. 00008110-001019A91AFA201E)
flutter run -d <ID> --debug --dart-define=API_BASE_URL=https://0kopjen.cserverhost.cloud
```

Il primo avvio costruisce l'app (alcuni minuti), la installa e la apre. Con il comando attivo puoi premere nel terminale: `r` (hot reload), `R` (riavvio), `q` (chiudi l'app), `d` (stacca il cavo lasciando l'app aperta).

**Al primo avvio dopo una firma nuova** compare l'errore *"Developer App Certificate is not trusted"*: sull'iPhone vai in **Impostazioni → Generali → VPN e gestione dispositivo → App sviluppatore → il tuo Apple ID → Autorizza**, poi rilancia il comando.

**Schermata nera "In iOS 14+ debug mode Flutter apps can only be launched from Flutter tooling, IDEs or Xcode":** succede se apri l'app **dall'icona** dopo che il comando si è fermato. È normale per le build di debug. Rilancia `flutter run` dal Mac.

**Se il comando resta fermo** su *"Xcode is taking longer than expected"* o *"The Dart VM Service was not discovered after 60 seconds"*: fermalo e rilancialo.

```bash
pkill -f "flutter_tools.snapshot run"     # chiude i lanci rimasti appesi
flutter run -d <ID> --debug --dart-define=API_BASE_URL=https://0kopjen.cserverhost.cloud
```

Se dopo il nuovo lancio non cambia nulla: iPhone sbloccato, cavo diverso, Xcode chiuso (a volte litiga con Flutter).

### 15.4 Limiti del team gratuito ("Personal Team")
Oggi firmi con il team **personale gratuito** di Xcode. Per quello che ho visto e verificato nel progetto:
- Le build di **release** non si possono installare: il progetto dichiara l'entitlement **App Attest** (`ios/Runner/Runner.entitlements`, `production`) e il team gratuito non può averlo. Le build di debug non lo usano.
- Le app firmate col team gratuito di solito **scadono dopo 7 giorni** (poi serve ricostruirle). Non l'ho verificato su questo telefono.
- Niente TestFlight né App Store: per quelli serve il programma sviluppatori a pagamento (§15.7).

### 15.5 Problemi di firma (portachiavi)
Se la build dice `errSecInternalComponent`, *"Command PhaseScriptExecution failed"* o Xcode non accetta la password del portachiavi, di solito il **portachiavi "login"** non è coerente con la tua password attuale (a te è successo dopo aver spostato i dati dal vecchio Mac). Rimedio, **da ultima risorsa** perché cancella password salvate nel portachiavi:

1. Chiudi Xcode.
2. In Terminale: `mv ~/Library/Keychains/login.keychain-db ~/Library/Keychains/login.keychain-db.backup`
3. Riavvia il Mac. Il sistema ricrea un portachiavi nuovo.
4. Apri Xcode: ricrea da solo il certificato di sviluppo con il tuo Apple ID (Xcode → Impostazioni → Accounts → Gestisci certificati).
5. Rilancia `flutter run` (o `flutter build ios --debug`). Il primo avvio ti richiede di nuovo di autorizzare il certificato sull'iPhone (§15.3).

Il file `.backup` resta lì: puoi cancellarlo quando sei sicuro che non ti serva.

**`ios/Runner.xcodeproj/project.pbxproj`** risulta sempre modificato (Xcode scrive il tuo team di sviluppo, `J9PQ68T3KH`). **Non committarlo** così com'è (§12).

### 15.6 Cosa succede se esci dall'app (provato il 15 novembre)
Provato sull'iPhone con build di debug lanciata dal Mac e il server vero:
- Esci con **Home**: iOS tiene vivo il collegamento per circa **30 secondi**, poi cade. Il server tiene la sessione ancora **45 secondi** (periodo di grazia), poi la chiude (non conta come End).
- Torni **entro circa 70 secondi in tutto**: sei ancora online, nessuna differenza.
- Torni **dopo**: l'app si ricollega da sola con lo stesso selfie, il server segna una sessione nuova, compare l'avviso *"The connection was down for too long: your session started over. Requests and chat have been reset."* e si perdono richieste e chat in corso; la lista riparte vuota per circa un minuto.
- Per questo su iPhone non serve il background in questa versione. Se un giorno vuoi più tolleranza, l'opzione semplice è allungare `defaultGracePeriod` (45 s) in `server/lib/src/session_lifecycle.dart` e aggiornare il server (§6).
- Il test con 3 minuti non è stato fatto; per come funziona il server dovrebbe essere uguale. Da ripetere in TestFlight.

### 15.7 Pubblicare su App Store (da fare, mai provato)
Ordine consigliato, in sintesi. I testi e le risposte sono già pronti in [docs/privacy/store_privacy.md](privacy/store_privacy.md) §A (App Privacy) e §D (note per la revisione), e nella checklist [docs/privacy/checklist_prima_del_lancio.md](privacy/checklist_prima_del_lancio.md) §5 (Apple).

1. **Iscrizione al programma sviluppatori Apple** (developer.apple.com/programs, circa 99 USD/anno: verifica il prezzo). Con l'Apple ID che usi in Xcode, verifica in due passaggi attiva, nome legale come "venditore". L'approvazione può richiedere uno o più giorni.
2. **App ID** `com.lemani.app` (lo stesso di Android) registrato su developer.apple.com → Certificates, Identifiers & Profiles, con la capability **App Attest** attiva (il progetto già dichiara l'entitlement).
3. **Crea l'app su App Store Connect** (appstoreconnect.apple.com → App → +): nome Lemani, lingua, bundle `com.lemani.app`.
4. **Compila la scheda:** tutti i valori sono già pronti in [testi_store_e_tester.md](testi_store_e_tester.md) §5 (nome, sottotitolo, testo promozionale, parole chiave, descrizione, URL, categoria, età **18+**, note per la revisione). Sono in inglese: se vuoi le altre lingue vanno aggiunte. Screenshot: Apple chiede dimensioni precise per ogni gruppo di iPhone, controllale in App Store Connect al momento; si fanno dalla demo, direttamente sull'iPhone (senza build speciali).
5. **App Privacy** (le etichette sulla privacy): segui [store_privacy.md](privacy/store_privacy.md) §A. Tutti i dati sono "Linked to you"; nessun tracking.
6. **Note per la revisione:** il testo aggiornato (senza acquisti in questa versione) è in [testi_store_e_tester.md](testi_store_e_tester.md) §5. La demo è il punto più importante: un revisore con un solo iPhone vedrebbe la lista vuota. Apple chiede anche un **numero di telefono** di contatto.
7. **Costruire e caricare la build:**
   - `scripts/build_release.sh ios` richiede `config/release.json` completo (modello `config/release.example.json`) e rifiuta configurazioni con segnaposto, senza pagamenti reali o senza ID prodotto. Per un primo test **senza pagamenti** serve la build a mano: `flutter build ipa --release --obfuscate --split-debug-info=symbols/<versione>/ios --dart-define=API_BASE_URL=https://…` (il paywall resta "Non disponibile"; con il server in `PAYWALL_MODE=free` non serve).
   - Poi carica l'archivio con Xcode: Window → Organizer → l'archivio → **Distribute App → App Store Connect → Upload**.
8. **TestFlight:** la build compare dopo l'elaborazione. Aggiungi i tester (anche qui email, o un link pubblico di TestFlight) e prova su un iPhone vero, **anche con la verifica del dispositivo** se la accendi (`ATTESTATION_MODE`).
9. **Invia per la revisione** quando tutto è a posto. I tempi di Apple variano.

Prima di inviare, rileggi la checklist Apple in [checklist_prima_del_lancio.md](privacy/checklist_prima_del_lancio.md): Privacy Report di Xcode (Window → Organizer → archivio → Generate Privacy Report), modalità demo, classificazione 18+, e se vuoi gli acquisti anche il prodotto in-app consumabile.

---

## 16. Collegare il telefono Android

**Col cavo (consigliato):** debug USB acceso (Impostazioni → Opzioni sviluppatore), cavo che trasferisce dati, tocca **Consenti** alla finestra sul telefono, poi:

```bash
adb devices          # deve apparire una riga con "device"
flutter devices
```

**Senza cavo (debug wireless):** Opzioni sviluppatore → **Debug wireless** acceso. La porta **cambia ogni volta** e quella di abbinamento è diversa da quella di connessione.

```bash
adb mdns services                    # elenca i telefoni visibili e le porte (connect e pairing)
adb pair <ip>:<porta_abbinamento>    # solo la prima volta; chiede il codice mostrato sul telefono
adb connect <ip>:<porta_connessione>
adb devices
```

Se il telefono non compare: spegni e riaccendi il Debug wireless, controlla che telefono e Mac siano sulla stessa rete Wi-Fi.

**Installare un APK costruito da te:**

```bash
adb -s <ID> install -r build/release/release_lemani_1.0.0_<build>.apk
adb -s <ID> shell monkey -p com.lemani.app -c android.intent.category.LAUNCHER 1    # lo apre
```

Se dice `INSTALL_FAILED_UPDATE_INCOMPATIBLE`: `adb -s <ID> uninstall com.lemani.app` e riprova (si perdono i dati dell'app).

---

## 17. Materiali dello store: rifarli da soli

Un solo script, che salva in `~/Downloads` (cambia cartella con `LEMANI_OUT=/percorso`):

```bash
scripts/store_assets.sh icon                       # icona 512x512
scripts/store_assets.sh feature                    # immagine in primo piano 1024x500
scripts/store_assets.sh crop <cartella_screenshot> # ritaglia gli screenshot a 1080x2160
```

- **Icona:** parte dal file iOS da 1024 px (`ios/Runner/Assets.xcassets/AppIcon.appiconset/`). Per cambiare l'icona dell'app, sostituisci quel file (e le altre icone) e rilancia.
- **Immagine in primo piano:** l'aspetto sta in `docs/store_assets/feature_graphic.html`. Per cambiare testo o colori modifica quel file e rilancia lo script; usa Google Chrome senza interfaccia.
- **Screenshot:** Play accetta da 2 a 8, con lati tra 320 e 3.840 px e **un lato non più del doppio dell'altro**. Il Pixel fa 1080×2400, quindi lo script ritaglia 160 px in alto (barra di stato e fascetta rossa DEBUG) e 80 in basso, ottenendo 1080×2160. Funziona solo con file 1080×2400.
- **Icona e screenshot per tablet:** facoltativi, per Lemani (solo verticale) non servono.

### Fare screenshot o video dallo schermo
L'app blocca di proposito screenshot e registrazione (`FLAG_SECURE`): senza cambiare nulla vengono neri. Procedura:

1. Apri `android/app/src/main/kotlin/com/lemani/app/MainActivity.kt` e **commenta o togli** il blocco `window.setFlags(... FLAG_SECURE ...)`. Non committare questa modifica.
2. Costruisci e installa l'APK di prova: `flutter build apk --release --dart-define=API_BASE_URL=https://0kopjen.cserverhost.cloud` e `adb install -r build/app/outputs/flutter-apk/app-release.apk`.
3. Sul telefono apri la demo ("How does it work? Try the demo") e fai gli screenshot (pulsanti volume + accensione). Il banner "Demo" deve restare visibile nelle schermate con persone.
4. Copia gli screenshot sul Mac: `adb pull /sdcard/Pictures/Screenshots/<file>.png <cartella_nuova>/`.
5. **Ripristina il file**: `git checkout -- android/app/src/main/kotlin/com/lemani/app/MainActivity.kt` e controlla con `git status` che non risulti modificato.
6. `scripts/store_assets.sh crop <cartella_nuova>`.

**Non pubblicare mai su Play una versione costruita senza il blocco.** Se hai dubbi su quale AAB hai caricato, ricostruiscilo dopo il ripristino (§5).

Per il **video del servizio in primo piano**: registra lo schermo con la build di prova (o filma il telefono con un altro telefono), caricalo su YouTube come **non in elenco**, apri il link in una finestra anonima per controllare che non chieda login, e incollalo in Play Console. Cosa far vedere: avviso sulla posizione, permesso di sistema, notifica "Lemani è online", app in background con la notifica presente, End e la notifica che sparisce.

---

## 18. Tester: raccogliere, invitare, controllare

**Email dei tester (da Play Console):** Test interni → Tester → apri la lista → **Dettagli**. Per copiare tutte le email: tasto destro sulla tabella → Ispeziona → tasto destro sull'elemento della tabella → **Copia → Copia elemento**, incolla in un file (per esempio `emails.txt`) e poi:

```bash
grep -o "Rimuovi l'indirizzo email [^\" ]*" emails.txt | sed "s/Rimuovi l'indirizzo email //" | sort -fu | paste -sd, - | sed 's/,/, /g' | pbcopy
```

Le email, separate da virgola, finiscono negli appunti: incollale nel campo **Ccn** di Gmail. Se una lista ha molti tester, la tabella può mostrarne solo una parte: scorri per caricarli tutti prima di copiare.

**Invito:** i testi in italiano e inglese (email e WhatsApp) sono in [testi_store_e_tester.md](testi_store_e_tester.md) §3. Il link è quello di Play Console → Test interni → Tester → "Copia link". I destinatari in **Ccn**, tu in "A". Chi riceve deve usare **lo stesso account Google** della lista. Con molti destinatari, Gmail ha limiti giornalieri e una parte può finire nello spam: se rifiuta, dividi in due invii.

**Senza raccogliere le email a mano:** un **Google Group** (crea il gruppo su groups.google.com, impostalo con "chiunque può iscriversi" e aggiungi l'indirizzo del gruppo come lista tester in Play Console). I membri diventano tester appena si iscrivono. Il test interno è limitato a 100 tester. Per produzione, un account personale nuovo deve avere un test chiuso con almeno 12 tester per 14 giorni (verifica la regola in Play Console).

**Controllare se hanno installato e provato:**
```bash
lemani-stats        # o scripts/server_stats.sh dalla cartella del progetto
```
"Sessioni avviate con Start" cresce a ogni tester che va online. Play Console → **Statistiche** mostra installazioni e utenti, con un ritardo di uno o due giorni e numeri piccoli arrotondati. Il server non conosce i nomi dei tester.

---

## 19. Rigenerare questo manuale in PDF

```bash
scripts/make_manual_pdf.sh
```

Crea `~/Documents/Lemani/Manuale_operativo_Lemani.pdf`, fuori dal progetto (o dove indichi: `scripts/make_manual_pdf.sh /percorso/file.pdf`). Serve Google Chrome. La prima volta scarica una libreria Python in `~/.cache/lemani_pdf`. Il PDF non si aggiorna da solo: va rigenerato dopo ogni modifica al manuale. Non contiene password né chiavi.

---

## 20. Quando conviene farsi aiutare

Puoi gestire da solo l'uso quotidiano (§3), le build (§4-5), gli aggiornamenti (§6) e le impostazioni (§9). Fermati e chiedi aiuto (a un collega esperto, a un consulente o a Claude) quando:

- **cambi i dati raccolti** o come sono conservati: serve aggiornare privacy, Data safety e dichiarazioni insieme;
- **tocchi la sicurezza o i pagamenti** (verifica ricevute, chiavi, attestazione);
- **cambi il protocollo** tra app e server (un errore lascia le app vecchie senza server);
- **hai un contenuto sui minori** o una richiesta delle autorità: prima il legale;
- **il server sembra compromesso** (log strani, accessi non tuoi): spegni il VPS dal pannello IONOS e cambia le chiavi.

**Come chiedere aiuto bene:** di' cosa volevi fare, cosa hai fatto, cosa hai visto (copia l'errore intero, **senza** password o token) e a che punto di questo manuale sei.
