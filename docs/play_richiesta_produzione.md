# Lemani: risposte per la richiesta di accesso alla produzione (Google Play)

Da usare dalla **Dashboard di Play Console → Richiedi per la produzione**, quando il test chiuso arriva a 14 giorni (dal 10 dicembre 2026). Il modulo ha tre parti (come descritto nella guida di Google): **Informazioni sul test chiuso**, **Informazioni sulla tua app**, **Informazioni sull'idoneità alla produzione**. Le risposte vanno in inglese, non vengono pubblicate e non influiscono sulla visibilità dell'app.

**Prima di incollare, controlla le parti tra `[ ]`**: sono cose che solo tu sai (i feedback veri dei tester). Il resto è ricavato da dati verificabili (Play Console, repository, test automatici).

Dati verificati il 9 dicembre 2026:
- test chiuso "Alpha", versione 3 (1.0.0), disponibile per i tester dal 16 novembre, implementazione completa;
- 12 tester per 13 giorni di fila (14 dal 10 dicembre);
- Play Console, ultimi 28 giorni: 18 acquisizioni di dispositivi, 20 prime aperture, 21 dispositivi attivi mensili;
- 13 dichiarazioni di "Contenuti dell'app", tutte complete (l'ultima, sulla posizione, inviata il 9 dicembre);
- 500 test automatici dell'app e 404 del server, tutti verdi.

---

## Parte 1: informazioni sul test chiuso

**Facilità di reclutamento dei tester** — scegli tu l'opzione. Suggerimento: *neutra / abbastanza facile*, perché i 12 tester sono arrivati dalla tua rete di contatti e da un post su LinkedIn, ma ci è voluto qualche giorno.

**Coinvolgimento dei tester** (risposta alle due domande: hanno usato tutte le funzioni? L'uso corrisponde alla produzione?):

> Testers installed the closed-test build (1.0.0, version code 3) from Google Play and stayed enrolled in the closed test for the whole 14-day period. Play Console shows 18 device acquisitions, 20 first opens and 21 monthly active devices. Testers were asked to create a profile, take a selfie and go online (location permission required) and, where two phones were available, to see nearby people, send a meeting proposal, accept it and chat. The core feature only lists people who are physically within about 100 m, online at the same time and standing still for about a minute, so not every tester could see a real nearby list: that needs two phones close together. For this reason testers were also given the built-in, clearly labelled demo ("How does it work? Try the demo"), which shows the same screens with illustrated demo people and sends nothing to our server. In production the nearby list will fill naturally with the density of users in a place; in the test it only filled when testers met in person, which is the main difference we observed.

**Riepilogo dei feedback e come sono stati raccolti:**

> Feedback was collected in three ways: (1) testers replied by email to the invitation, with their phone model and what happened; (2) Play Console statistics and Android vitals (installs, active devices, crashes, ANRs); (3) our own server counters (sessions started with Start), which contain no names or identifiers. Summary of what we learned: [INSERISCI QUI I FEEDBACK VERI: per esempio quanti tester hanno risposto, cosa non era chiaro, eventuali problemi su modelli di telefono, cosa è piaciuto]. Crashes/ANRs reported by Android vitals during the period: [INSERISCI IL NUMERO DA ANDROID VITALS, anche "0"].

---

## Parte 2: informazioni sulla tua app

**Pubblico di destinazione:**

> Adults aged 18 and over who want to meet new people in person in the place where they are right now: in bars, cafés, clubs, at events or outdoors. The app is not for minors: users must confirm they are at least 18 and accept the terms before going online, the store age rating is 18+, and the target audience declared in Play Console is 18+ only. Early adopters are people in the same venue or area at the same time (for example a night out or an event), so we plan to launch city by city and venue by venue.

**Proposta di valore** (per le app: come offre valore agli utenti):

> Lemani shows who is physically near you at this moment (within about 100 m) so you can meet people in real life instead of chatting with strangers far away. It needs no account and no login: tap Start, take a selfie, optionally say where you are from a closed list (bar, café, club, event, outdoors), and you are online; tap End and your session disappears. Meeting requests use a closed list of friendly proposals (a coffee and a chat, friendship, getting to know each other, a drink, a dance): there is no free text and nothing romantic or sexual, and chat only opens after both people say yes. Privacy by design: location is used only while the user is online and is never shown to anyone (no names, no distances, no map); gender and "who you want to meet" need explicit consent and the second one is never shown; chats are only relayed and never stored; the face check on the selfie runs on the device; no ads, no tracking, no analytics. Safety: every person, request and match has Block and Report (closed list of reasons, reporting also blocks); sessions reported by several people are closed automatically; reports are reviewed with a written moderation procedure and a contact email shown in the app.

**Installazioni stimate nel primo anno:** scegli tu. Suggerimento: **l'intervallo più basso** (fino a 10.000), coerente con un lancio locale città per città, dove l'app serve solo se c'è altra gente vicina. Non influisce sull'esito.

---

## Parte 3: informazioni sull'idoneità alla produzione

**Modifiche fatte in base a quanto appreso dal test chiuso:**

> The same build (1.0.0, version code 3) stayed live in the closed track for the whole period without needing a hotfix, so the test period was used to complete and tighten everything around the app: we completed the Play declarations for foreground services (location, with the persistent "Lemani is online" notification), Child Safety Standards, data safety, target audience, content rating and, on 9 December, the precise-location permission declaration; we published the privacy policy and a public child-safety page with a real contact address; we wrote and tested a moderation procedure and scripts to review reports (encrypted records kept 30 days); we aligned the in-app demo texts with the free version; and we prepared the server for production (it refuses to start in production mode if a defence is missing). [AGGIUNGI QUI eventuali bug o miglioramenti nati dai feedback dei tester, se ce ne sono stati.]

**Come hai stabilito che l'app è pronta per la produzione:**

> We consider the app ready because: (1) the closed test ran with 12 testers for at least 14 consecutive days with the same build and no crash-driven hotfix [CONFERMA CON ANDROID VITALS]; (2) all Play Console declarations are complete and the policy checks (privacy policy, data safety, 18+ audience, child safety standards, foreground service and location permissions) have no open items; (3) the app has an automated test suite (about 500 app tests and 400 server tests, all passing) and runs against a server whose production mode enforces its protections (rate limits, body and connection limits, no access logs, TLS only); (4) safety features required for a social app are in place and verified: Block, Report, automatic session closure after repeated reports, moderation procedure and contact; (5) the release will be staged (for example 10% → 50% → 100%) so we can stop and fix issues quickly.

---

## Cose da ricordare

- Dopo "Applica" Google risponde per email al proprietario dell'account, di solito entro 7 giorni.
- Se Google chiede altri test, i motivi compaiono nella Dashboard.
- Il rilascio in produzione a scaglioni (10 % → 50 % → 100 %) si imposta alla creazione della release di produzione, non in questo modulo.
