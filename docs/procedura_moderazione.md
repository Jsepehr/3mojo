# Lemani: procedura di moderazione

Come si trattano le segnalazioni degli utenti. È l'impegno che Apple (guideline 1.2) e Google si aspettano, e che sul sito è scritto così: *"controlliamo le segnalazioni il prima possibile, di norma entro 24 ore, con priorità per quelle che riguardano i minori"* (`docs/sito_pubblico/lemani/child-safety.html`). **Se non riesci a rispettarlo, cambia prima il testo del sito**, non il contrario.

> Bozza operativa, non consulenza legale. Le parti su minori e reati vanno riviste con un legale (checklist prima del lancio, §1).

## 1. Cosa succede da solo (non devi fare niente)

- Chi segnala **blocca** subito la persona, nei due sensi, per tutta la sua sessione.
- Il server crea un **record cifrato** per la sessione segnalata: selfie, motivi (lista chiusa), numero di segnalazioni, ora al minuto. Niente posizione, chat, IP o altri identificativi. Si cancella da solo dopo **30 giorni**.
- Con **3 sessioni diverse da 2 reti (IP)** la sessione segnalata viene chiusa e quell'IP ha un periodo di attesa prima di un nuovo Start.
- Non esiste un account da sospendere: dopo End la persona non ha identificativi permanenti. Per questo la moderazione umana serve soprattutto a **riconoscere i casi gravi** e a **non tenere dati inutili**.

## 2. Quando e come controllare

**Cadenza: una volta al giorno**, sempre alla stessa ora (per esempio la mattina). Le 24 ore partono dall'ora della segnalazione, che l'elenco mostra.

```bash
scripts/moderazione.sh                 # elenco: prima i minorenni, poi i più vecchi
scripts/moderazione.sh selfie <id>     # guarda il selfie (file temporaneo, cancellato dopo)
scripts/moderazione.sh chiudi <id>     # fatto: cancella il record
```

Lo script entra in SSH sul server e legge il token da lì: sul Mac non lo copi e non resta in giro. Serve solo che la chiave SSH funzioni (`ssh raen@0kopjen.cserverhost.cloud`).

- Se **non puoi controllare per più di un giorno** (viaggio, malattia): chiedi a una persona di fiducia di farlo (le serve la tua chiave SSH: vedi §5), oppure scrivi sul sito e in App Store Connect/Play che i tempi sono più lunghi per quel periodo.
- Dopo ogni controllo non serve annotare niente: i record spariscono o si cancellano. Se vuoi tenere traccia, scrivi solo **data e numero di casi** (mai id, selfie o descrizioni di persone).
- Guarda i selfie **solo sul tuo Mac**, a schermo non condiviso. Non fare screenshot, non inoltrarli, non salvarli.

## 3. Cosa fare per ogni caso

Guarda il record (motivi, numero di segnalazioni, se la sessione è stata chiusa) e, se serve, il selfie.

| Situazione | Cosa fai | Poi |
|---|---|---|
| **Nessun problema evidente** (foto normale, una sola segnalazione, motivo "altro"/"spam" vago) | Niente | `chiudi <id>` |
| **Foto inappropriata / molestie / spam, ripetuto** (più segnalazioni, `autoClosed`) | La sessione è già chiusa dal server: non c'è altro da fare sulla persona | `chiudi <id>` |
| **"Sembra minorenne"** | Guarda il selfie. Se sembra davvero una persona minore: il server ha già fatto tutto ciò che può (blocco e, con più segnalazioni, chiusura). Non conservare la foto oltre il necessario. Annota di aver visto il caso | `chiudi <id>` entro 24 ore |
| **Possibile reato** (materiale sessuale che coinvolge minori, minacce, sfruttamento) | **Non copiare né inoltrare l'immagine.** Lascia il record sul server, non cancellarlo. Contatta subito le autorità (§4) e conserva solo l'id e l'ora dell'elenco | Cancella il record solo dopo aver sentito le autorità |
| **Record illeggibile / selfie assente** (`hasSelfie: no`) | Guarda solo motivi e conteggio | `chiudi <id>` |

Regola generale: **cancella il record appena il caso è chiuso**. Meno dati tieni, meno rischi e meno obblighi hai (DPIA, registro dei trattamenti).

## 4. Minori e reati

- Il materiale che coinvolge minori **non si conserva e non si diffonde**, nemmeno "per dimostrare" a qualcuno cosa hai visto.
- In Italia: **Polizia Postale e delle Comunicazioni** (commissariatodips.it, sezione "Segnala"; in emergenza 112). Per i minori in difficoltà esiste anche il **114 Emergenza Infanzia** e il Telefono Azzurro (19696).
- Se hai dubbi su cosa fare, **fermati e chiedi a un legale** prima di cancellare o di inoltrare qualcosa.
- Nessun utente è identificabile da noi (non abbiamo nome, telefono o account): alle autorità si può dire solo ciò che il server ha davvero (ora al minuto e record). Non promettere a nessuno cose che non puoi dare.

## 5. Chi può accedere

- Oggi **solo tu** (titolare). Il token `ADMIN_TOKEN` e la chiave `MODERATION_KEY` stanno solo nel `.env` del server e nel tuo gestore di password: **non a voce, non per email, non in chat**.
- Se in futuro qualcun altro fa moderazione: dagli un accesso SSH **suo** (una chiave sua nel server, non la tua) e **istruzioni scritte** (art. 29 GDPR): niente screenshot, niente inoltro, cancellazione a caso chiuso. Se se ne va, togli la sua chiave dal server.

## 6. Ricorsi e richieste delle persone

- Chi scrive a `amini.sep@gmail.com` perché la sua sessione è stata chiusa o si sente segnalato **ingiustamente**: rispondi entro pochi giorni, dicendo che non esiste un account da sbloccare, che la chiusura vale solo per quella sessione e che può rifare Start dopo il periodo di attesa dell'IP. Non dare mai dettagli su chi ha segnalato.
- Richieste di accesso, cancellazione o opposizione (GDPR): se esiste ancora un record, lo cancelli; se è già scaduto o la sessione è finita, rispondi che **non abbiamo più dati** (modello da scrivere con il legale, checklist §1).
- Segnalazioni dalle email (non dall'app): trattale come le altre, nelle stesse 24 ore.

## 7. Se qualcosa non funziona

- `scripts/moderazione.sh` dà errore: controlla la rete e `ssh raen@0kopjen.cserverhost.cloud`. Se il server è giù, vedi il manuale operativo §8.
- L'elenco dice **"il server non salva i record"**: manca `MODERATION_KEY` nel `.env`. In produzione il server non parte senza, quindi è un problema di configurazione: guarda il manuale §9.
- Se la chiave `MODERATION_KEY` viene cambiata o persa, i record già scritti diventano illeggibili: non cambiarla alla leggera.

## 8. Cosa NON puoi fare (e non serve)

- Non puoi bannare una persona per sempre: non c'è un id permanente (è una scelta di privacy). Le difese sono il blocco di chi segnala, la chiusura automatica e il periodo di attesa per IP.
- Non vedi chat, posizioni o nomi: il server non li ha.
