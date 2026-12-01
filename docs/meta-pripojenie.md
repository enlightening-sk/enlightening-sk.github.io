# Meta — pripojenie a plán

Interný plán z 30. novembra 2026. Zdroj je oficiálna dokumentácia Meta z toho dňa a stav funnelu v tomto repozitári. Texty a rozhodnutia kampane ostávajú v `docs/software-funnel-brainstorm.md`. Pixel, CAPI a súhlas ostávajú v `docs/software-funnel-implementation.md`.

Cieľ je maximálny: z tohto chatu v Cursore ovládať všetko, čo Meta pre enlightening.sk s.r.o. na diaľku ponúka. Poradie je záväzné. Rozsah áno, predbehnutie merania nie.

Neoficiálne MCP servery tretích strán nepripájame. Tokeny, App Secret a CAPI token do gitu nepatria.

## Stav v deň plánu

- `enlightening.sk` beží na alwaysdata. Prázdny `POST /api/lead` vracia HTTP 400, databáza teda odpovedá a neúplný brief neuloží.
- Na `/software/contact/` je Pixel `1511318060811213`, Turnstile a odoslanie na `/api/lead`.
- Conversions API token v `.env` eventy posiela. Čítanie datasetu aj štatistík ním končí na `Missing Permission`. Jeden konkrétny Lead, `event_id` a deduplikácia sa ním pozrieť nedajú.
- `META_TEST_EVENT_CODE` na produkcii ostáva prázdny. Inak ostrý lead neučí reklamu.
- 30. 11. 2026 o 16:44 Cursor načítal `.cursor/mcp.json` a Meta vrátila `Dynamic registration is not available for this client`. Cesta bez vlastnej appky je uzavretá.
- 1. 12. 2026: `.cursor/mcp.json` má `type: http` a `auth.CLIENT_ID` `1798399204774404`. App Secret v súbore nie je. Čítanie účtov prešlo.
- Dataset `1511318060811213` sa volá Enlightening Funnel Pixel, je aktívny a patrí firme `532493102257108`. Prehliadač naposledy 30. 11. o 16:14, server o 16:17 (SEČ). V tom hodinovom okne sú 2 Lead a 1 serverový event. EMQ Lead je 6,9. Pokrytie e-mailu, mena, priezviska, `fbp` a user agent je 100 %. Report neukazuje `fbc` ani IP. Automatic matching je vypnutý. Rules z tohto chatu nastaviť nejdú.
- Skripty troch videí ešte nie sú. Témy áno: existing software, AI / LLM, backend / integrations.
- QualifiedLead sa z kódu zatiaľ neposiela. Stĺpec `qualified` sa nastavuje ručne.

## Čo Meta ponúka na diaľku

Cursor je na spoločnom zozname overených klientov Meta. Server ho naozaj podporuje až vtedy, keď to povie jeho vlastná stránka. WhatsApp Business Tools MCP tam Cursor nemá.

### Živé oficiálne MCP servery

| Server | URL | Čo vie | Cursor |
| --- | --- | --- | --- |
| Meta Ads MCP | `https://mcp.facebook.com/ads` | Kampane, sady, reklamy, kreatívy, publika, katalógy, signály, experimenty, activity log, Help Center | Áno, cez `mcp.json`. Vlastná appka nie je povinná; cesta s vlastnou appkou vyžaduje App ID |
| Meta Social Technologies MCP | `https://mcp.facebook.com/devtools` | Appky na developers.facebook.com: nastavenia, App Review, compliance, rate limity, webhooky, dokumentácia. Beta | Áno. Client ID netreba |
| WhatsApp Business Tools MCP | `https://mcp.facebook.com/whatsapp_business_tools` | Účty, čísla, šablóny, webhooky, odoslanie správy. Beta | Nie. Stránka uvádza Claude, ChatGPT a Codex |

Instagram Business MCP má v indexe dokumentácie prázdnu stránku a nie je v zozname živých serverov. Organické príspevky, komentáre a správy cez oficiálny MCP zatiaľ nejdú. Ads MCP vie z Instagramu len tri veci: účty napojené na reklamný účet, médiá vhodné na boost a boost existujúceho príspevku.

### Ads MCP, inventár nástrojov

Server nástroje objaví pri pripojení. Nižšie je inventár zo stránok Available tools k 30. novembru 2026. Zápisové nástroje zakladajú kampaň, sadu a reklamu ako pozastavené a klient sa pred aktiváciou pýta. Ads MCP server rules v Business Suite vedia čítanie a zápis ešte zúžiť, po reklamnom účte aj po katalógu. Pravidlá idú nastaviť aj cez Marketing API.

Reporting:

| Nástroj | Na čo |
| --- | --- |
| `ads_get_ad_entities` | Kampane, sady a reklamy so spend, impressions, CTR, CPC, CPM a konverziami |
| `ads_get_opportunity_score` | Skóre účtu 0–100 a odporúčania |
| `ads_insights_advertiser_context` | Kontext firmy a návrh optimalizačného cieľa |
| `ads_insights_anomaly_signal` | Nezvyčajné výkyvy |
| `ads_insights_auction_ranking_benchmarks` | Ako reklamy dopadli v aukcii |
| `ads_insights_industry_benchmark` | Porovnanie s podobnými inzerentmi |
| `ads_insights_performance_trend` | Vývoj CPC, CPM, cost per result, ROAS, CTR a conversion rate |

Účet, stránky a životný cyklus reklamy:

| Nástroj | Na čo |
| --- | --- |
| `ads_get_ad_accounts` | Reklamné účty, mena, časová zóna, stav |
| `ads_get_ad_account_pages` | Pages použité na danom účte |
| `ads_get_pages_for_business` | Pages firmy |
| `ads_get_user_pages` | Pages, z ktorých používateľ smie inzerovať |
| `ads_get_field_context` | Typy polí a enumy pred dotazom na entity |
| `ads_create_campaign` | Nová kampaň, pozastavená |
| `ads_create_ad_set` | Sada s cieľom, rozpočtom a targetingom, pozastavená |
| `ads_create_ad` | Reklama pod sadou, pozastavená |
| `ads_update_entity` | Úprava kampane, sady alebo reklamy |
| `ads_activate_entity` | Zapnutie. Od tohto kroku účet míňa peniaze |
| `ads_library_search` | Verejná Ad Library |

Kreatíva a náhľad:

| Nástroj | Na čo |
| --- | --- |
| `ads_create_creative` | Jedna obrázková link reklama. Placement customization a viac médií je obmedzené |
| `ads_get_creatives` | Kreatívy na účte |
| `ads_get_creative_ads` | Ktoré reklamy kreatívu používajú |
| `ads_get_ad_images` | Nahraté obrázky |
| `ads_get_ad_videos` | Nahraté videá |
| `ads_get_ad_preview` | Náhľad vo Feede, Stories, Reels a ďalších umiestneniach |

Instagram v rámci reklám:

| Nástroj | Na čo |
| --- | --- |
| `ads_get_ig_accounts` | Instagram Business alebo Creator účty napojené na reklamný účet |
| `ads_get_ig_media` | Médiá vhodné na boost |
| `ads_boost_ig_post` | Z organického príspevku spraví reklamu |

Vlastné publika:

| Nástroj | Na čo |
| --- | --- |
| `ads_get_ad_account_custom_audiences` | Zoznam publík |
| `ads_get_custom_audience` | Veľkosť, stav, typ |
| `ads_get_custom_audience_adsets` | Sady, ktoré publikum používajú |
| `ads_create_custom_audience` | Súbor zákazníkov, web, lookalike, app, engagement, offline |
| `ads_update_custom_audience` | Názov, popis, pravidlo |
| `ads_update_custom_audience_users` | Pridanie alebo odobratie hashovaných ľudí zo súboru |
| `ads_delete_custom_audience` | Zmazanie publika |

Signály a dataset. Toto nahrádza ručné klikanie v Events Manageri pre objemy a kvalitu. Jednotlivú testovaciu udalosť s deduplikáciou tento zoznam nevracia.

| Nástroj | Na čo |
| --- | --- |
| `ads_get_datasets` | Datasety firmy alebo účtu |
| `ads_get_dataset_details` | Konfigurácia vrátane Conversions API |
| `ads_get_dataset_stats` | Objemy eventov, okno až 28 dní, web alebo server |
| `ads_get_dataset_quality` | Event Match Quality, pokrytie kľúčov, čerstvosť |
| `ads_pixel_event_read` | Pravidlá eventov na pixeli |
| `ads_pixel_event_create` | Nové pravidlo, začína neaktívne |
| `ads_pixel_event_update` | Zapnúť alebo vypnúť pravidlo |
| `ads_pixel_event_delete` | Zmazať pravidlo |
| `ads_pixel_parameter_read` | Parametre, ktoré pixel z webu ťahá |
| `ads_pixel_parameter_create` | Nový parameter |
| `ads_pixel_parameter_update` | Úprava parametra |
| `ads_pixel_parameter_delete` | Zmazanie parametra |
| `ads_get_customconversions` | Custom conversions na účte |

Pravidlá z Event Setup Tool na pixeli nezakladáme. PageView, ViewContent a Lead už posiela kód funnelu. Ďalšie pravidlo v Events Manageri by ten istý úkon počítalo druhýkrát.

Katalóg a Advantage+ catalog. Pre hodinový software kontrakt sa nepoužije. Inventár ostáva, lebo Meta ho cez ten istý server dáva a firma má aj iné produkty.

Nástroje: `ads_catalog_create`, `ads_catalog_update_catalog`, `ads_catalog_list_catalogs`, `ads_catalog_list_dpa_eligible_catalogs`, `ads_catalog_get_diagnostics`, `ads_catalog_get_dynamic_ads_health`, `ads_catalog_get_data_sources`, `ads_catalog_list_products`, `ads_catalog_product_create`, `ads_catalog_update_product`, `ads_catalog_delete_product`, `ads_catalog_get_suggested_filter`, `ads_catalog_create_product_set`, `ads_catalog_update_product_set`, `ads_catalog_list_product_sets`, `ads_catalog_product_set_delete`, `ads_catalog_list_guidance`, `ads_catalog_create_product_feed`, `ads_catalog_update_product_feed`, `ads_catalog_list_product_feeds`, `ads_catalog_create_product_feed_upload_session`, `ads_catalog_get_product_feed_upload_sessions`, `ads_catalog_product_feed_delete`, `ads_catalog_create_feed_rule`, `ads_catalog_get_feed_rules`, `ads_catalog_product_feed_delete_rule`, `ads_create_upload_url`, `ads_catalog_event_source_get`, `ads_catalog_event_source_get_catalogs`, `ads_catalog_event_source_get_health`, `ads_catalog_event_source_get_recommendations`, `ads_catalog_event_source_connect`, `ads_catalog_event_source_disconnect`, `ads_catalog_list_video_template_assets`, `ads_catalog_create_video_template`, `ads_catalog_list_video_templates`.

Experimenty:

| Nástroj | Na čo |
| --- | --- |
| `ads_experiment_list_tests` | Existujúce štúdie |
| `ads_experiment_check_eligibility` | Či účet alebo entity smú ísť do A/B |
| `ads_experiment_abtest_create_test` | Nový A/B test |
| `ads_experiment_abtest_get_test` | Stav a výsledok |
| `ads_experiment_abtest_update_test` | Úprava alebo zrušenie |
| `ads_experiment_lift_create_test` | Conversion lift, či reklama pridala konverzie nad organiku |
| `ads_experiment_lift_get_test` | Stav a výsledok lift štúdie |

Prevádzka:

| Nástroj | Na čo |
| --- | --- |
| `ads_account_get_activity_logs` | História zmien, ako campaign history v Ads Manageri |
| `ads_get_errors` | Chyby, ktoré blokujú doručovanie |
| `ads_get_help_article` | Meta Business Help Center |

Minimálne oprávnenia tokenu sú `ads_mcp_management` a buď `ads_read`, alebo `ads_management`. Ďalšie nástroje otvárajú `ads_management`, `catalog_management`, `business_management`, `pages_show_list` a `instagram_basic`. System user smie mať rolu Employee. Admin system user Ads MCP odmieta. App Review a Advanced Access treba len vtedy, keď appka spravuje cudzie firmy. Vlastný účet ich nepotrebuje.

Pripojenie v Cursore ide do `~/.cursor/mcp.json` alebo do `.cursor/mcp.json` v projekte:

```json
{
  "mcpServers": {
    "meta-ads": {
      "type": "streamable-http",
      "url": "https://mcp.facebook.com/ads"
    }
  }
}
```

Keď server vyžaduje vlastnú appku, do záznamu pribudne `"auth": { "CLIENT_ID": "<META_APP_ID>" }` a na appke sa zaregistrujú obe redirect URI:

```text
https://www.cursor.com/agents/mcp/oauth/callback
http://localhost:8787/callback
```

`CLIENT_SECRET` sa nezadáva. Appka dostane use case Create & manage ads with ads MCP server. Overenie spojenia je read-only otázka „List my ad accounts.“ a potom `ads_get_datasets` na pixeli `1511318060811213`.

### Social Technologies MCP

Nástroje majú prefix `devtools_`. Read stačí na diagnostiku. Manage pridáva webhooky, testovací payload, založenie appky a pridanie use case.

Čítanie a prevádzka: `devtools_discovery`, `devtools_app_list`, `devtools_app`, `devtools_app_review`, `devtools_compliance`, `devtools_api_usage`, `devtools_webhook_list`, `devtools_api_changelog`.

Zápis: `devtools_webhook_manage`, `devtools_webhook_test`, `devtools_app_create`, `devtools_app_use_cases`, `devtools_app_use_cases_manage`, `devtools_business_list`, `devtools_business_create`, `devtools_app_business_manage`.

`devtools_skill_invocation` len meria dokončenie skillu a na účet nesiahá. App secret server nevracia. Založenie appky a Business Portfólia má strop 15 pokusov za deň. Use case, ktorý sa pridá, server nevie odobrať.

URL je `https://mcp.facebook.com/devtools`. Client ID netreba. Voliteľný scope `business_management` treba na zoznam a prepojenie portfólií.

### WhatsApp Business Tools MCP

Prefix `whatsapp_biz_`. Discovery: `whatsapp_biz_businesses`, `whatsapp_biz_accounts`, `whatsapp_biz_phone_numbers`. Onboarding čísla: `whatsapp_biz_add_phone_number`, `whatsapp_biz_send_verification_code`, `whatsapp_biz_verify_phone_number`, `whatsapp_biz_register_phone_number`. Šablóny: `whatsapp_biz_list_templates`, `whatsapp_biz_get_template`, `whatsapp_biz_create_template`, `whatsapp_biz_update_template`, `whatsapp_biz_delete_template`. Správy: `whatsapp_biz_send_message`. Webhooky: `whatsapp_biz_configure_webhooks`, `whatsapp_biz_subscribe_webhook`. Účet: `whatsapp_biz_configure_payments`, `whatsapp_biz_verify_business`, `whatsapp_biz_system_user_token`.

Scopes: `business_management`, `whatsapp_business_management`, `whatsapp_business_messaging`. Pred správami treba prijať WhatsApp Business Cloud API Terms a overenie firmy. Cursor tento server vo svojej stránke nemá, takže do tohto chatu ho teraz nepripájame.

### Ads CLI

Druhý oficiálny konektor, nie MCP. Príkaz `meta ads <resource> <action>` volá Marketing API tokenom system usera s rolou Employee. Vie kampane, sady, reklamy, kreatívy, insights, katalóg, položky, product sety, feedy, datasety (`list`, `create`, `get`, `connect`, `disconnect`, `assign-user`), reklamné účty, Facebook Pages, guidance a ad studies.

Hodí sa na opakovateľný skript a na rozdiel `status` oproti `effective_status`, keď reklama vyzerá zapnutá a nedoručuje sa. MCP ostáva rozhranie pre tento chat. CLI je záloha, keď treba JSON do skriptu alebo keď MCP nástroj chýba.

### API, ktoré držíme my

| Rozhranie | Stav | Čo pridá nad MCP |
| --- | --- | --- |
| Meta Pixel v prehliadači | Beží na troch funnel stránkach | PageView a ViewContent. Lead v prehliadači až po HTTP 2xx |
| Conversions API | Beží z `src/meta.ts` | Serverový Lead so spoločným `event_id`. Neskôr QualifiedLead a Won |
| Marketing API priamo | Nepoužívame | To isté čo Ads MCP a Ads CLI, len vo vlastnom kóde. Vlastný klient nestaviame, kým MCP alebo CLI stačí |
| Webhooky reklám | Nie sú | Zmena stavu reklamy a review pushnuté na alwaysdata |
| Offline conversions | Nie sú | Výhra na Upwork ako serverový event, bez návštevy webu |
| Lead Ads webhook | Nie je | Instant form Meta by posielal lead na náš endpoint a obišiel by brief na `/software/contact/` |
| Instagram Content Publishing | Nie je | Organický príspevok, Reel, Story. Oficiálny MCP na to zatiaľ nie je |
| Messenger a Page inbox | Nie sú | Odpovede na správy stránky. Funnel dnes odpovedá e-mailom |
| Signals Gateway | Nie je | Vlastná pipeline eventov do Meta aj inam. Na jeden web s Pixelom a CAPI je to ďalšia prevádzka |
| App events | Nedávajú zmysel | Firma neposiela mobilnú appku tohto funnelu |

### Čo ostane v účte Meta aj pri maximálnom pripojení

Platobná metóda, faktúry, dvojfaktorové overenie, overenie firmy a identita, prijatie podmienok WhatsApp, vygenerovanie system user tokenu a časť odvolaní proti zamietnutej reklame. `ads_get_errors` a activity log povedia, že review reklamu zastavil. Odvolanie môže ostať v Ads Manageri.

Agent s `ads_management` vie minúť rozpočet aj na pokyn, ktorý prišiel z cudzieho textu v nástroji. Pravidlá na účte a veta nižšie sú hranica.

Aktivácia kampane, sady alebo reklamy ide až po vete v chate, ktorá povie aktivuj a uvedie denný strop. Dovtedy objekty ostávajú pozastavené. Cena v reklame nie je. Tento funnel ostáva na pixeli `1511318060811213`. Pixel iného projektu sa sem nepripája.

## Krátkodobý plán

Hranica je prvá kampaň pripravená na zapnutie a jeden overený ostrý Lead. Utrácanie peňazí je až rozhodnutie po tomto pláne.

1. Pripojiť Meta Ads MCP do Cursoru. Najprv URL bez App ID. Keď server vráti, že dynamická registrácia pre Cursor nie je, založiť vlastnú appku s use case ads MCP a doplniť `CLIENT_ID` aj obe redirect URI.
2. V Business Suite nastaviť ads MCP server rules na čítanie. Zápis rozpočtu a aktivácia ostanú vypnuté, kým neprejde bod 4.
3. Overiť spojenie: zoznam účtov, potom dataset `1511318060811213`, jeho štatistiky a EMQ. CAPI token na toto nestačí a Events Manager kvôli tomuto kroku netreba.
4. Jeden formulár z `https://enlightening.sk/software/contact/` so súhlasom Accept. V štatistikách datasetu má pribudnúť Lead zo servera aj z webu. Test events sa nepoužijú.
5. Rozšíriť rules o vytváranie pozastavených objektov. Aktivácia ostáva zakázaná pravidlom, kým nepríde veta s stropom.
6. Napísať tri videá podľa kostry v brainstorme. Nahrať ich ako `ads_get_ad_videos` až po schválení textu. Náhľad cez `ads_get_ad_preview` vo Feede a Reels.
7. Založiť jednu pozastavenú kampaň, tri pozastavené sady podľa uhlov a reklamy na `https://enlightening.sk/software/`. Cieľ optimalizácie je Lead. Pixel je `1511318060811213`. URL nesie `utm_source=meta`, `utm_medium=paid` a `utm_content` s názvom uhla. Cena v texte reklamy nie je. MVP sada nie je.
8. Skontrolovať `ads_get_errors` a `effective_status`. Kampaň ostane pozastavená.

### Otvorené otázky, krátkodobé

1. Účet funnelu je **Enlightening.sk**, `act_1821601144891540`, firma **Enlightening.sk sro** (`532493102257108`). Je aktívny, dá sa čítať a má platobnú metódu. Druhý účet `89031931` nemá firmu ani platobnú metódu a do tohto funnelu nepatrí.
2. Vlastná appka. Prvý pokus bez App ID Meta odmietla. App ID `1798399204774404` je v `.cursor/mcp.json` ako `auth.CLIENT_ID`. Táto verzia Cursoru berie vzdialený server podľa `url` a typ `http`. `CLIENT_SECRET` sa nezadáva. Redirect URI, ktoré klient posiela, sú `https://www.cursor.com/agents/mcp/oauth/callback` a `http://localhost:8787/callback`.
3. Prvé rules: čisto čítanie až do bodu 4, potom zápis pozastavených objektov. Aktiváciu pravidlo nepustí, kým nepríde denný strop. Sedí tento prah?
4. Aký je denný strop v USD a koľko dní má bežať prvý test, kým sa smie povedať aktivuj?
5. Ktorá Facebook Page a ktorý Instagram účet smú niesť reklamu? Ak žiadny nie je Business alebo Creator, treba ho založiť pred kreatívou.
6. Kde budú súbory troch videí a kto schvaľuje anglický text pred nahratím?
7. Aký je kill prah prvého testu: maximálna cena za lead, minimálny počet leadov a po koľkých dňoch sa sada vypne?

## Strednodobý plán

Hranica je prevádzka bežiacej kampane z tohto chatu a učenie na QualifiedLead. Začína v deň aktivácie.

1. Každý kontrolný deň: spend, Lead, cost per lead, breakdown podľa uhla (`utm_content` aj názov sady), `ads_insights_anomaly_signal`, `ads_get_errors`, activity log. Výsledok sa zapisuje sem, nie do Ads Managera.
2. EMQ a pokrytie `em`, `fbp`, `fbc`, IP a user agent cez `ads_get_dataset_quality`. Diera v zhode sa opravuje v `src/meta.ts`, nie novým pixelom.
3. Website custom audience z pixela: návšteva `/software/`, ViewContent, Lead. Vylúčenie ľudí, ktorí už poslali Lead, zo studených sád.
4. QualifiedLead. Keď je `qualified = 1` a `marketing_consent = 1`, server pošle CAPI event QualifiedLead s novým `event_id`. Lead sa znova neposiela. Admin UI sa nestavia. Označenie ostáva SQL, kým ho niekto neurobí vedome.
5. Optimalizácia sadieb ostáva na Lead, kým QualifiedLead nemá objem, na ktorom sa Meta naučí. Prah je otvorená otázka nižšie.
6. A/B až medzi dvoma kreatívami jedného uhla, keď `ads_experiment_check_eligibility` povie, že účet smie. Nový uhol sa nepridáva skôr, ako jeden z troch prehrá.
7. Social Technologies MCP, len Read, na appku ktorá vlastní CAPI. Sledovať rate limit, compliance a deprecations Graph API.
8. Ads CLI ako voliteľný skript na `effective_status` a insights v JSON. Vlastný Marketing API klient v repozitári nie je cieľ tohto obdobia.
9. Message-matched URL (`/software/ai` a podobne) ostávajú podmienkou z brainstormu: až keď dáta ukážu, že jeden landing trom uhlom nestačí.

### Otvorené otázky, strednodobé

8. Kto a ako často nastaví `qualified`? SQL z tohto chatu po tvojej vete nad konkrétnym `id`, alebo dávka raz za deň?
9. Pri akom počte QualifiedLead za 7 dní sa optimalizácia smie prepnúť z Lead na QualifiedLead? Návrh na potvrdenie: 50.
10. Website publikum z pixela áno. Súbor zákazníkov z e-mailov v databáze nie. Privacy hovorí o hashi e-mailu pri meraní, nie o nahratí zoznamu. Zostáva zákaz, kým sa text privacy nezmení?
11. Social Technologies MCP pripojiť hneď s Read, alebo až keď CAPI začne vracať chyby?
12. Ads CLI na tomto počítači áno, alebo stačí Ads MCP?
13. Webhook review a zmeny stavu na alwaysdata. Oplatí sa vlastný endpoint, alebo stačí denný dotaz cez MCP?

## Dlhodobý plán

Hranica je učenie na hodnotu zákazky a len tie povrchy Meta, ktoré po strednodobom pláne stále chýbajú. Nič z tohto sa nezapína skôr, ako QualifiedLead beží v produkcii.

1. Won. Keď `status` prejde na `won`, CAPI pošle samostatný event s hodnotou. Brainstorm ho volá Contract / Won. Potrebuje nové `event_id`, súhlas a definíciu sumy. Až potom má zmysel ROAS a value optimization.
2. Lookalike z QualifiedLead a neskôr z Won. Nie z všetkých Leadov. Studené sady ostanú, kým lookalike nedokáže nižší cost per qualified lead.
3. Conversion lift cez `ads_experiment_lift_create_test`, keď týždenný rozpočet unesie kontrolnú skupinu. Skôr by štúdia len znížila doručovanie.
4. Hodnota v ad sete: po Won evente skúsiť optimalizáciu na hodnotu namiesto počtu qualified. Len ak EMQ a počet Won držia.
5. Organický Instagram a Facebook. Počkať na živý Instagram Business MCP. Dovtedy Content Publishing API len ak organický obsah má vlastný kalendár a niekoho, kto ho píše. Boost hotového príspevku cez `ads_boost_ig_post` je skratka, nie náhrada troch uhlov.
6. WhatsApp ako druhý kanál odpovede na brief. Dnes ide e-mail cez Resend. WhatsApp MCP v Cursore nie je podporovaný. Zapnúť ho znamená iný klient, číslo, šablóny, platbu a zmenu privacy.
7. Lead Ads. Instant form vie webhookom poslať kontakt na náš server. Obíde stránkový brief, Turnstile a dnešnú kvalifikáciu. Ako paralelný experiment až po tom, čo webový Lead má známy cost per qualified lead. Ako náhrada `/software/contact/` nie.
8. Katalóg, product sety a Advantage+ catalog. Pre hodinový kontrakt nie. Otvorené sú pre iný produkt firmy, ak má položky, ceny a vlastný pixel.
9. Ostatné projekty (SwingPuzzles, Cítim, teda som, Rodinný sebarozvoj) dostanú vlastný dataset v tom istom Business Manageri, keď pôjdu do reklamy. Tento pixel a tieto kampane sa s nimi nemiešajú.
10. Signals Gateway až keď Pixel plus CAPI prestanú stačiť na EMQ alebo na posielanie Won. Je to samostatná prevádzka, nie krok kampane.
11. Priamy Marketing API klient v repozitári až keď sa opakuje úkon, ktorý MCP ani CLI nepokryjú. Dovtedy je to druhá implementácia toho istého.

### Otvorené otázky, dlhodobé

14. Čo je suma eventu Won: prvá dohodnutá hodinovka, prvý mesiac, alebo celá zákazka? Ktorá mena?
15. Organický obsah čaká na Instagram Business MCP, alebo sa skôr oplatí Content Publishing API?
16. WhatsApp ostáva mimo funnelu?
17. Lead Ads ako neskorší paralelný test, alebo trvalý zákaz?
18. Katalóg niekedy pre SwingPuzzles alebo iný produkt, alebo firma katalóg nechce vôbec?
19. Ostatné projekty firmy majú ísť do toho istého Cursor pripojenia s oddelenými datasetmi, alebo ostanú v Ads Manageri?
20. Od akého týždenného rozpočtu v USD má zmysel conversion lift?
21. Signals Gateway je predbežne nie. Pri akom EMQ alebo akom objeme Won sa tá veta otvorí znova?
