# Lemani: testi pronti per store e tester

Testi da copiare e incollare. Se cambia l'app, **aggiornali prima di riusarli** (soprattutto le frasi su privacy, sicurezza e lingue: devono essere vere). Il link del test interno è quello di Play Console → Test interni → Tester → "Copia link": controllalo prima di inviare.

## Indice
1. [Scheda su Google Play (in inglese)](#1-scheda-su-google-play-in-inglese)
2. [Dichiarazioni di Play Console](#2-dichiarazioni-di-play-console)
3. [Email e messaggi ai tester](#3-email-e-messaggi-ai-tester)
4. [Note di rilascio](#4-note-di-rilascio)
5. [App Store (iOS)](#5-app-store-ios)

---

## 1. Scheda su Google Play (in inglese)

**Titolo** (massimo 30 caratteri):
```
Lemani: meet people nearby
```
Alternative: `Lemani` · `Lemani – People near you`.

**Descrizione breve** (massimo 80 caratteri, 70 usati):
```
See who is nearby right now and meet new people. 18+ only, no account.
```

**Descrizione completa** (massimo 4000 caratteri, circa 2.570 usati):
```
Lemani shows you who is physically near you right now, so you can meet new people in real life. No account, no sign-up, no login. For adults only (18+).

HOW IT WORKS
1. Create a short profile once: your gender, who you would like to meet, your languages. It stays encrypted on your phone.
2. Tap Start, take a selfie and, if you like, say where you are (bar, coffee shop, club, event, outdoors...).
3. Stay still for about a minute. Lemani then shows the people within about 100 m (or in the same crowded place) who are online at the same time and compatible with you.
4. Tap a photo and choose a friendly proposal: a coffee and a chat, friendship, getting to know each other, a drink or a dance. If the other person says yes, you are matched and can chat.
5. Tap End when you are done. Your session disappears.

BUILT FOR PRIVACY
- No account and no phone number. Nothing identifies you between one session and the next.
- Your exact location is used only to find people nearby. It is never shown to anyone: no names, no distances, no map.
- Chats are only relayed, never saved on our server. Your session lives in memory and is deleted when you tap End.
- The selfie face check runs on your phone.
- No ads, no tracking, no analytics.

BUILT FOR SAFETY
- Adults only. You must confirm you are 18 or older and accept the terms to go online.
- Block or report anyone from the "..." menu. Reporting also blocks. Reports are reviewed and sessions reported by several people are closed automatically.
- Meeting proposals come from a closed list: no free text and nothing romantic or sexual. Chat opens only after both people have said yes.
- One meeting at a time, so you can focus on the person in front of you.
- A Safety and reports page and a contact email are always in the menu.

GOOD TO KNOW
- Lemani needs your location, your camera for the selfie and an internet connection. On Android, while you are online a notification reminds you that your location is in use, and it stops when you tap End.
- The list of people starts empty and fills after about a minute standing still, to keep everyone's position private.
- Try the built-in demo ("How does it work? Try the demo") to see how everything looks without needing other people nearby. Demo people are always labelled and are never shown to real users.
- Available in English, Italian, German, Spanish, French and Arabic.

Lemani is a social app to meet people near you in person. Meet in public places, and stay safe: you can leave, block or report at any time.

Questions or feedback? Write to amini.sep@gmail.com
```

**Tag:** Social, Conoscere persone / fare amicizia, Chat. Evita "Dating". **Categoria:** Social.

---

## 2. Dichiarazioni di Play Console

**Accesso all'app → istruzioni** (massimo 500 caratteri, 423 usati). Nome: `No account – demo mode`. Nome utente e password: vuoti oppure `N/A`.
```
No account or login: no credentials needed. Seeing other people needs a 2nd phone nearby, so use the built-in DEMO (no server, location or camera): on the first screen tap "How does it work? Try the demo", fill the short profile (18+, accept terms), then see nearby demo people, send/accept requests, chat, block/report via the "⋯" menu. A "Demo" banner marks every screen; "Exit demo" returns. Contact: amini.sep@gmail.com
```

**Servizio in primo piano (posizione).** Attività: "Condivisione della posizione avviata dall'utente". Video: un link YouTube "non in elenco" che mostra avviso sulla posizione, permesso di sistema, notifica "Lemani è online", app in background con la notifica presente, End e la notifica che sparisce. Se in futuro Google chiede una descrizione scritta:
```
Lemani shows people who are physically near each other at the same moment (within 100 m) so they can meet in person. When the user taps Start and goes online, a location foreground service runs with a persistent notification ("Lemani is online"), so the user stays visible to people nearby and keeps seeing them with the screen locked or the app in the background. It stops as soon as the user taps End. Location is sent only to our server, which never shares coordinates or distances.
```
Impatto se interrotto:
```
Without the service the user would disappear from the nearby list and stop seeing people as soon as the screen locks, and a pending meeting request or match could be lost. It cannot be deferred: the feature only makes sense in real time, while the person is physically there.
```

Tutte le altre risposte (classificazione, Data safety, pubblico di destinazione) sono nel manuale operativo, §14, e in `docs/privacy/store_privacy.md`.

---

## 3. Email e messaggi ai tester

**Oggetto email:** `Prova Lemani: installa la versione di test`
(oppure con l'inglese: `Prova Lemani: installa la versione di test / Try Lemani: install the test version`)

Metti i destinatari in **Ccn**, e il tuo indirizzo in "A".

```
Ciao,
grazie per aver accettato di provare Lemani, un'app per vedere e conoscere le persone che sono vicine a te in questo momento. È una versione di prova, solo per Android e solo per maggiorenni (18+).

COME INSTALLARLA (2 minuti)
1. Apri questo link dal telefono:
   https://play.google.com/apps/internaltest/4701343762188481277
2. Accedi con lo stesso account Google con cui ricevi questa email. Con un altro account non funziona.
3. Tocca "Diventa tester", poi "Scarica da Google Play" e installa.

COME PROVARLA
- Non serve nessun account. Fai il profilo, scatta un selfie e tocca "Vai online". Servono il permesso di posizione e una connessione internet.
- Per vedere altre persone servono almeno due telefoni vicini (entro circa 100 m), fermi per circa 1 minuto: all'inizio la lista è vuota.
- Se vuoi solo dare un'occhiata, tocca "Come funziona? Prova la demo": mostra l'app con persone di esempio.
- In Play Store il nome può comparire come "com.lemani.app (unreviewed)": è normale finché l'app non è approvata.

COSA MI SERVE DA TE
- Se qualcosa non funziona o non è chiaro, rispondi a questa email con il modello del telefono e cosa è successo.
- Se ti è piaciuto qualcosa, scrivimelo.

Se non trovi l'email nella posta in arrivo, controlla lo spam.
Grazie mille!
Sepehr

---

Hi,
thank you for agreeing to try Lemani, an app to see and meet the people who are near you right now. This is a test version, for Android only and for adults only (18+).

HOW TO INSTALL IT (2 minutes)
1. Open this link on your phone:
   https://play.google.com/apps/internaltest/4701343762188481277
2. Sign in with the same Google account that received this email. It won't work with another account.
3. Tap "Become a tester", then "Download it on Google Play" and install.

HOW TO TRY IT
- No account is needed. Create your profile, take a selfie and tap "Go online". It needs location permission and an internet connection.
- To see other people you need at least two phones near each other (within about 100 m), standing still for about a minute: the list starts empty.
- If you just want a quick look, tap "How does it work? Try the demo": it shows the app with sample people.
- In the Play Store the name may appear as "com.lemani.app (unreviewed)": this is normal until the app is approved.

WHAT I NEED FROM YOU
- If something doesn't work or isn't clear, reply to this email with your phone model and what happened.
- If you liked something, tell me.

If you don't see this email in your inbox, check your spam folder.
Thank you so much!
Sepehr
```

**WhatsApp, italiano**
```
Ciao! Ti va di provare Lemani? È un'app per vedere le persone vicine a te in questo momento, per ora in versione di prova (solo Android, solo maggiorenni).

Per installarla:
1. Apri questo link dal telefono: https://play.google.com/apps/internaltest/4701343762188481277
2. Accedi con lo stesso account Google con cui ti ho scritto (con un altro non funziona)
3. Tocca "Diventa tester" e poi "Scarica da Google Play"

Per vedere altre persone servono almeno due telefoni vicini e fermi per circa 1 minuto. Se vuoi solo dare un'occhiata, c'è "Prova la demo".

Se qualcosa non va, scrivimi il modello del telefono e cosa è successo. Grazie!
```

**WhatsApp, inglese**
```
Hi! Would you like to try Lemani? It's an app to see people who are near you right now. This is a test version for now (Android only, adults only).

To install it:
1. Open this link on your phone: https://play.google.com/apps/internaltest/4701343762188481277
2. Sign in with the same Google account I wrote to (it won't work with another one)
3. Tap "Become a tester", then "Download it on Google Play"

To see other people you need at least two phones near each other, standing still for about a minute. If you just want a quick look, there's "Try the demo".

If anything doesn't work, send me your phone model and what happened. Thank you!
```

---

## 4. Note di rilascio

Massimo 500 caratteri, nel formato richiesto da Play Console. Cambia solo la riga centrale:

```
<en-US>
Test build [numero]: [cosa è cambiato in una riga]. Please report any issue to amini.sep@gmail.com
</en-US>
```

Per la prima release usata nei test:
```
<en-US>
First test version of Lemani.
- See people nearby in real time (stay still for about a minute to appear)
- Send a meeting request and chat once it is accepted
- Block and report anyone from the "⋯" menu
- Adults only (18+), no account needed
Thanks for testing! Please send feedback to amini.sep@gmail.com
</en-US>
```

---

## 5. App Store (iOS)

Valori da inserire in App Store Connect. I limiti sono quelli di Apple (controllali al momento: possono cambiare). Se il testo cambia sull'app, aggiornalo.

| Campo | Valore |
|---|---|
| **Nome** (max 30) | `Lemani: meet people nearby` (26) |
| **Sottotitolo** (max 30) | `Meet people near you, now` (25) |
| **Testo promozionale** (max 170) | vedi sotto (128) |
| **Parole chiave** (max 100, separate da virgola, senza spazi; niente parole già nel Nome o nel Sottotitolo, che Apple indicizza già) | `friends,local,social,chat,around,new,real-time,community,city,coffee,strangers,hangout,going out` (96) |
| **URL di supporto** | `https://jsepehr.github.io/lemani/` (contiene l'email di contatto) |
| **URL di marketing** | facoltativo, lo stesso |
| **URL informativa privacy** | `https://jsepehr.github.io/lemani/privacy.html` |
| **Copyright** | `2026 Sepehr Amini` |
| **Categoria principale** | Social Networking |
| **Classificazione d'età** | **18+** (rispondi con sincerità al questionario: contenuti generati dagli utenti sì, messaggi tra utenti sì, nessun contenuto sessuale né violento. Se il calcolo dà una fascia più bassa, scegli comunque 18+) |
| **Accesso richiesto** (App Review) | No, non serve account (vedi note) |
| **Contatto per la revisione** | nome, email `amini.sep@gmail.com` e **numero di telefono** (Apple lo chiede) |
| **Crittografia** | già dichiarata esente nell'app (`ITSAppUsesNonExemptEncryption = false`): non chiederà altro a ogni invio |
| **Pubblicità / tracking** | No |

**Testo promozionale** (modificabile in qualsiasi momento senza nuova revisione):
```
See who is near you right now and meet new people in real life. No account, adults only. Your location is never shown to anyone.
```

**Descrizione** (massimo 4000 caratteri, 2500 usati; identica a quella di Play, senza la parte su Android e con "solo mentre Lemani è aperta"):
```
Lemani shows you who is physically near you right now, so you can meet new people in real life. No account, no sign-up, no login. For adults only (18+).

HOW IT WORKS
1. Create a short profile once: your gender, who you would like to meet, your languages. It stays encrypted on your phone.
2. Tap Start, take a selfie and, if you like, say where you are (bar, coffee shop, club, event, outdoors...).
3. Stay still for about a minute. Lemani then shows the people within about 100 m (or in the same crowded place) who are online at the same time and compatible with you.
4. Tap a photo and choose a friendly proposal: a coffee and a chat, friendship, getting to know each other, a drink or a dance. If the other person says yes, you are matched and can chat.
5. Tap End when you are done. Your session disappears.

BUILT FOR PRIVACY
- No account and no phone number. Nothing identifies you between one session and the next.
- Your exact location is used only to find people nearby, and only while Lemani is open on your screen. It is never shown to anyone: no names, no distances, no map.
- Chats are only relayed, never saved on our server. Your session lives in memory and is deleted when you tap End.
- The selfie face check runs on your iPhone.
- No ads, no tracking, no analytics.

BUILT FOR SAFETY
- Adults only. You must confirm you are 18 or older and accept the terms to go online.
- Block or report anyone from the "..." menu. Reporting also blocks. Reports are reviewed and sessions reported by several people are closed automatically.
- Meeting proposals come from a closed list: no free text and nothing romantic or sexual. Chat opens only after both people have said yes.
- One meeting at a time, so you can focus on the person in front of you.
- A Safety and reports page and a contact email are always in the menu.

GOOD TO KNOW
- Lemani needs your location, your camera for the selfie and an internet connection.
- The list of people starts empty and fills after about a minute standing still, to keep everyone's position private.
- Try the built-in demo ("How does it work? Try the demo") to see how everything looks without needing other people nearby. Demo people are always labelled and are never shown to real users.
- Available in English, Italian, German, Spanish, French and Arabic.

Lemani is a social app to meet people near you in person. Meet in public places, and stay safe: you can leave, block or report at any time.

Questions or feedback? Write to amini.sep@gmail.com
```

**Note per la revisione** (campo "Notes" di App Review, 3510 caratteri):
```
No account needed. Lemani has no sign-up and no login: tap Start, read the short notice about location and tap Continue, allow location "While Using the App", take a selfie (front camera; the app checks on-device that there is a face), optionally pick where you are from the dropdown under the selfie, and you are online. Tap End (red, top right) to go offline: everything about the session is deleted from our server.

TRY IT WITH ONE DEVICE: THE BUILT-IN, DECLARED DEMO
Lemani only shows people who are physically near you, so with a single device the real list is empty by design. To see the whole flow in a few minutes, tap "How does it work? Try the demo" under the Start button (also in the Menu > Try the demo, and on the first profile page). The demo:
- is always labelled: a fixed banner on every demo screen says "Demo - demo people, not real" with an Exit demo button, and every demo person, request and chat carries a "Demo" badge;
- shows illustrated avatars generated on the device (gradients and a stylised silhouette, never photos of real people);
- lets you try everything: tap a photo > choose a proposal > match > chat with simple automatic replies; accept a demo request; Block and Report work locally (the dialogs say "In the demo nothing is sent");
- runs entirely on the phone: it never contacts our server, never uses location, camera or any permission, and writes nothing to the device. Demo people are never shown to real users. Tap Exit demo to wipe everything and return to the real app.

HOW TO SEE REAL PEOPLE
Lemani only shows people who are physically within 100 m, online at the same time, compatible both ways (gender / who they want to meet, set once in the profile) and who have both stayed still for at least one minute. To test the real service: use two devices side by side, with compatible profiles (for example both "Everyone"), tap Start on both and wait about one minute without moving. You will then see each other, can send a meeting request (tap the photo > choose a proposal), accept it on the other device and chat.

USER-GENERATED CONTENT AND SAFETY (Guideline 1.2)
Users must accept the Terms of Use (zero tolerance for objectionable content and abusive users) before going online. Content is limited: a selfie (front camera only, must contain a face), choices from closed lists (place, languages, meeting proposals: no free text, nothing romantic or sexual), and chat text that is only possible after both people accepted a meeting. Every person, request and match has a "..." menu with Block (immediate, both ways) and Report (closed list of reasons, including "Seems to be under 18"; reporting also blocks). Sessions reported by several people are closed automatically; each reported session creates an encrypted moderation record (photo, reasons, time) kept for 30 days and reviewed by our team. Contact: amini.sep@gmail.com, also shown in Menu > Safety and reports.

18+ ONLY
Users must confirm they are at least 18 to create a profile; the age rating is 18+.

PURCHASES
This version has no in-app purchases: everything is free. The built-in demo also simulates an optional 2-hour unlock that may be introduced in a future version: in the real app of this version it is not available, nothing is locked and nothing can be bought.

PRIVACY
Location is used only while the app is open and online, and is never shown to other users (no distances). Gender and "who you want to meet" require explicit consent; "who you want to meet" is never shown to anyone, and gender only if the user chooses. Chats are relayed, never stored. The face check runs on-device (Apple Vision). No tracking, no ads, no analytics.
```

**App Privacy** (le "etichette"): risposte in `docs/privacy/store_privacy.md` §A. In sintesi: raccogli posizione precisa, foto, informazioni sensibili (genere e chi vuoi incontrare) e messaggi, tutti "Linked to you", finalità "App Functionality"; **nessun tracking**. "Cronologia acquisti" compare nel file `PrivacyInfo.xcprivacy` perché il codice del pagamento è già nell'app: dichiararla anche in App Store Connect va bene (dichiarare di più non danneggia), ma finché gli acquisti sono spenti puoi omettere la voce. Se la dichiari, tienila uguale al file.

**Screenshot:** Apple chiede dimensioni precise per ogni gruppo di iPhone (verificale in App Store Connect). Si fanno dalla demo, come per Play. Il banner "Demo" deve restare visibile nelle schermate con persone. Sull'iPhone gli screenshot si fanno con tasto laterale + volume su, **senza bisogno di build speciali**: su iOS gli screenshot non si possono bloccare, e l'app copia solo l'anteprima nel selettore delle app (`PrivacyCover` in `AppDelegate.swift`).

**Prima di inviare:** il manuale (§15.6) ha la sequenza completa.
