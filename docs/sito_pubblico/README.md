# Pagine pubbliche di Lemani

Pagine statiche (HTML + un CSS, nessuna risorsa esterna) da pubblicare nel sito
`https://jsepehr.github.io/`, nella cartella `lemani/`:

| File | Indirizzo dopo la pubblicazione | Serve a |
|---|---|---|
| `lemani/privacy.html` | https://jsepehr.github.io/lemani/privacy.html | Informativa privacy (Play Console, App Store Connect, `PrivacyPolicyInfo.publicUrl`) |
| `lemani/child-safety.html` | https://jsepehr.github.io/lemani/child-safety.html | Standard di sicurezza per i minori (Play Console, norme "Child Safety Standards"; `PrivacyPolicyInfo.childSafetyUrl`) |
| `lemani/index.html`, `lemani/style.css` | https://jsepehr.github.io/lemani/ | Pagina di ingresso e stile |

Sono in italiano e inglese nello stesso file (`#it`, `#en`).

## Pubblicare

Dalla cartella del repository del sito (`jsepehr.github.io`):

```bash
cp -R /Users/amini/flutter_apps/3mojo/docs/sito_pubblico/lemani ./lemani
git add lemani
git commit -m "Lemani: informativa privacy e standard di sicurezza per i minori"
git push
```

GitHub Pages pubblica in 1-2 minuti. Controllare che i tre indirizzi sopra si aprano senza
errori, da un browser senza accesso al tuo account (Google chiede un URL pubblico, non
geolimitato, che non sia un PDF).

## Tenerle allineate

Queste pagine e il testo nell'app (`lib/l10n/app_*.arb`, chiavi `privacy_*`) devono dire le
**stesse cose**. Se cambia ciò che l'app raccoglie, mostra o conserva: aggiornare ARB, queste
pagine, `PrivacyPolicyInfo` (`version`, data) e i documenti in `docs/privacy/`.

## Da confermare prima della produzione

- **Hosting**: oggi dice "un fornitore con sede nell'UE", con log "fino a 7 giorni". Quando si sceglie
  il fornitore, scrivere il nome (pagina e `PrivacyPolicyInfo.hostingProvider`) e impostare davvero i log.
- **Impegni scritti nella pagina dei minori**: revisione delle segnalazioni "di norma entro 24 ore"
  e segnalazione alle autorità. Sono impegni veri: tienili o cambiali.
- **Titolare senza indirizzo**: è indicata solo la persona e l'email. Se il consulente lo richiede,
  aggiungere residenza o sede.
- Far rivedere i testi a un consulente legale (sono bozze tecniche, non consulenza).
