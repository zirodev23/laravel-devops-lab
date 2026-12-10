# Laravel lietotnes izstrāde: "Pasākumu plānotājs"

Šie uzdevumi turpina [laboratorijas uzdevumus](lv.md). Pirms sāc, tev jābūt
izpildītiem **0.–16. uzdevumam**: lokālā vide strādā (`make up`), CI ir zaļš,
un tu proti izvietot (deploy) lietotni VPS.

Soli pa solim tu uzbūvēsi lietotni, kurā lietotāji reģistrējas, veido
pasākumus un piesakās uz citu lietotāju pasākumiem. Pa ceļam tu apgūsi Laravel
pamatus **un** to, kā katra jauna funkcija ietekmē serveri un konveijeru.

> Šis nav "kopē un ielīmē" kurss. Katrā solī ir **mērķis**, **prasības** un
> **mājieni**. Kodu raksti pats, izmantojot [Laravel dokumentāciju](https://laravel.com/docs).

---

## Kā strādāt katrā solī

Katrs solis ir viena funkcija, un katrai funkcijai ir viens zars un viens PR:

```bash
git switch main && git pull
git switch -c feature/<soļa-nosaukums>
# ... raksti kodu un testus ...
make test && make lint && make stan      # vai visu uzreiz: make ci
git add -A && git commit -m "..."
git push -u origin feature/<soļa-nosaukums>
```
Tad: **PR Gitea → zaļš CI → Merge → Actions → Deploy → pārbaudi http://localhost:8080**

**Solis ir pabeigts (Definition of Done), kad:**
- ✅ visas soļa prasības strādā pārlūkā lokāli (http://localhost:8000)
- ✅ ir **testi** jaunajai funkcionalitātei, un `make ci` iziet
- ✅ PR ir apvienots, un CI zarā `main` ir zaļš
- ✅ jaunā versija ir izvietota, un tā strādā adresē http://localhost:8080

Noderīgas komandas:
```bash
make shell                                  # čaula lietotnes konteinerī
php artisan make:model Event -mfs           # modelis + migrācija + factory + seeder
php artisan make:controller EventController --resource --model=Event
php artisan make:request StoreEventRequest
php artisan make:policy EventPolicy --model=Event
php artisan make:test EventTest
php artisan route:list --except-vendor
make fresh                                  # dzēš DB, migrē no jauna un palaiž seederus
```

> 💡 Testi izmanto SQLite atmiņā (`phpunit.xml`), tāpēc katrā testu klasē,
> kas strādā ar datubāzi, pievieno `use RefreshDatabase;`.

---

## Pārskats

| # | Solis | Laravel tēmas | DevOps tēmas |
|---|---|---|---|
| 1 | Izkārtojums | Blade komponentes, Tailwind, Vite | assets būvēšana `prod` attēlā |
| 2 | Reģistrācija | maršruti, kontrolieri, validācija, hash | migrācijas produkcijā |
| 3 | Pieteikšanās | `Auth`, sesijas, CSRF, middleware | sesijas datubāzē |
| 4 | Pasākumu modelis | migrācijas, Eloquent, factory, seeder | migrācija + deploy |
| 5 | Saraksts un skats | resursu kontrolieris, lapošana | - |
| 6 | Izveide | Form Request, `old()`, flash ziņas | - |
| 7 | Labošana un dzēšana | politikas (Policy), `@can`, 403 | - |
| 8 | Meklēšana un filtri | query scopes, `when()` | - |
| 9 | Pieteikšanās pasākumam | daudzi-pret-daudziem, biznesa noteikumi | - |
| 10 | E-pasta paziņojums | Notifications, Mailpit, `Notification::fake` | - |
| 11 | Gaidīšanas saraksts | biznesa loģika, transakcijas, TDD | migrācija tabulai ar datiem |
| 12 | Rinda (queue) | `ShouldQueue`, `queue:work` | **jauns serviss `worker`** |
| 13 | Attēla augšupielāde | Storage, validācija, `storage:link` | **sējums (volume) failiem** |
| 14 | Atgādinājumi | Artisan komanda, plānotājs | **jauns serviss `scheduler`** |
| 15 | Eksports | CSV, `.ics` kalendāra fails | - |
| 16 | JSON API | Sanctum, API Resources, rate limit | API tests ar `curl` |
| 17 | Panelis | `withCount`, N+1 problēma | - |
| ★ | Papilduzdevumi | paroles atjaunošana, lomas, LV valoda... | ... |

**Datu modelis**, ko izveidosi:

```
users ──1:N──▶ events            (organizators)
users ◀──N:M──▶ events           (dalībnieki, tabula event_user)
```

---

## 1. solis: Izkārtojums (layout)

🎯 Kopīgs lapas "rāmis" visām lapām.

**Prasības**
- Blade komponente `resources/views/components/layout.blade.php` ar `<head>`,
  `@vite([...])`, navigācijas joslu un `{{ $slot }}`.
- Navigācijā ir lietotnes nosaukums (saite uz `/`) un vieta saitēm "Pieteikties"
  un "Reģistrēties" (tās vēl var nestrādāt).
- Sākumlapa `/` izmanto izkārtojumu (`<x-layout>...</x-layout>`), nevis noklusēto
  `welcome.blade.php`.

**Testi**: `GET /` atgriež 200 un satur lietotnes nosaukumu.

**Mājieni**: Blade → *Components*. Tailwind jau ir pieslēgts failā `resources/css/app.css`.

❓ Kā `prod` attēlā nonāk nokompilētais CSS, ja tajā nav Node.js? (Atceries Dockerfile posmu `assets`.)

---

## 2. solis: Reģistrācija

🎯 Lietotājs var izveidot kontu.

**Prasības**
- `GET /register` parāda formu (vārds, e-pasts, parole, paroles apstiprinājums).
- `POST /register` validē datus: visi lauki obligāti, e-pasts unikāls, parole vismaz
  8 simboli un sakrīt ar apstiprinājumu.
- Pēc veiksmīgas reģistrācijas lietotājs ir **pieteicies** un tiek novirzīts uz `/`.
- Kļūdas tiek rādītas pie laukiem, un ievadītās vērtības saglabājas (`old()`).

**Testi**
- reģistrācija ar derīgiem datiem izveido lietotāju (`assertDatabaseHas`) un piesaka to (`assertAuthenticated`)
- reģistrācija ar aizņemtu e-pastu atgriež kļūdu (`assertSessionHasErrors('email')`)
- parole datubāzē **nav** saglabāta atklātā tekstā

**Mājieni**: *Validation*, *Authentication → Manually Authenticating Users*,
`Auth::login($user)`. Modelī `User` paroli jau automātiski šifrē (`'password' => 'hashed'`).
Neaizmirsti `@csrf` formā.

❓ Kāpēc paroles glabā kā *hash*, nevis šifrētas ar atslēgu?

---

## 3. solis: Pieteikšanās un izrakstīšanās

🎯 Esošs lietotājs var pieteikties un iziet.

**Prasības**
- `GET /login` + `POST /login` (e-pasts, parole, "Atcerēties mani").
- Pēc veiksmīgas pieteikšanās: `session()->regenerate()` un novirzīšana uz iepriekš prasīto lapu (`redirect()->intended()`).
- `POST /logout` izraksta lietotāju, anulē sesiju un novirza uz `/`.
- Viesiem (`guest`) ir pieejamas tikai login/register lapas, bet pieteikušies lietotāji
  no tām tiek novirzīti prom. Navigācijā redzams lietotāja vārds un poga "Iziet"
  (`@auth` / `@guest`).
- **Drošība**: ne vairāk kā 5 pieteikšanās mēģinājumi minūtē (`throttle` middleware).

**Testi**: pareiza parole piesaka lietotāju; nepareiza nepiesaka; logout izraksta;
6. mēģinājums minūtes laikā atgriež 429.

**Mājieni**: `Auth::attempt()`, middleware `auth` un `guest`, *Rate Limiting*.

❓ Kāpēc izrakstīšanās ir `POST`, nevis `GET` saite?
❓ Kur šobrīd glabājas sesijas? (Apskati `SESSION_DRIVER` un migrāciju tabulas.)

---

## 4. solis: Pasākuma modelis

🎯 Datubāzes tabula un Eloquent modelis pasākumiem.

**Prasības**
- Migrācija `events`: `id`, `user_id` (ārējā atslēga uz `users`, `cascadeOnDelete`),
  `title`, `description` (text), `location`, `starts_at` (datetime),
  `capacity` (vesels skaitlis, var būt `null` = neierobežots), `timestamps`.
- Modelis `Event` ar `#[Fillable([...])]`, `casts` priekš `starts_at`, un sakarībām
  `Event::organizer()` (belongsTo User) un `User::events()` (hasMany).
- `EventFactory` ģenerē ticamus datus, un `DatabaseSeeder` izveido 3 lietotājus ar 5 pasākumiem katram.
  Viens lietotājs ir zināms: `test@example.com` / `password`.

**Testi**: lietotājam var izveidot pasākumu caur factory; `$event->organizer` atgriež lietotāju.

**Pārbaude**: `make fresh`, tad `docker compose exec db psql -U laravel -c 'select title, starts_at from events limit 5'`.

**DevOps**: pēc izvietošanas pārbaudi VPS datubāzi (kā laboratorijas 17. uzdevumā). Vai seeders
izpildījās arī produkcijā? Vai tam tā vajadzētu būt?

---

## 5. solis: Pasākumu saraksts un detaļas (Read)

🎯 Ikviens var redzēt gaidāmos pasākumus.

**Prasības**
- `GET /events`: tikai **nākotnes** pasākumi, sakārtoti pēc `starts_at`, 10 vienā lapā (lapošana).
- `GET /events/{event}`: detaļas un organizatora vārds.
- Sākumlapā saite uz sarakstu.
- Maršrutiem izmanto `Route::resource('events', EventController::class)`.

**Testi**: saraksts rāda nākotnes pasākumu un nerāda pagājušu; detaļu lapa atgriež 200;
neeksistējošs pasākums atgriež 404.

**Mājieni**: *Route Model Binding*, `->paginate(10)`, `{{ $events->links() }}`.

---

## 6. solis: Pasākuma izveide (Create)

🎯 Pieteicies lietotājs var izveidot pasākumu.

**Prasības**
- `GET /events/create` un `POST /events` ir pieejami tikai pieteikušamies lietotājiem (`auth`).
- Validācija ar `StoreEventRequest`: `title` obligāts, līdz 255 simboliem; `starts_at` obligāts un nākotnē;
  `capacity` vesels skaitlis ≥ 1 vai tukšs.
- `user_id` tiek ņemts no pieteikušā lietotāja, **nekad** no formas.
- Pēc saglabāšanas novirza uz pasākuma lapu ar paziņojumu "Pasākums izveidots" (flash ziņa).

**Testi**: viesis tiek novirzīts uz `/login`; lietotājs var izveidot pasākumu; pasākums
pagātnē tiek noraidīts; `user_id` no formas tiek ignorēts.

❓ Kas notiktu, ja `user_id` ņemtu no formas? (Mass assignment.)

---

## 7. solis: Labošana un dzēšana (Update, Delete) + tiesības

🎯 Tikai organizators var labot vai dzēst savu pasākumu.

**Prasības**
- `GET /events/{event}/edit`, `PUT /events/{event}`, `DELETE /events/{event}`.
- `EventPolicy` ar `update` un `delete`: atļauts tikai tad, ja `$user->id === $event->user_id`.
- Pogas "Labot" un "Dzēst" redz tikai organizators (`@can`).
- Pirms dzēšanas jautā apstiprinājumu (pietiek ar JavaScript `confirm()`).

**Testi**: organizators var labot un dzēst; cits lietotājs saņem **403**; viesis tiek novirzīts uz login.

**Mājieni**: *Authorization → Policies*, `Gate::authorize('update', $event)`, `@method('PUT')`.

❓ Kāpēc nepietiek tikai paslēpt pogu "Labot"?

---

## 8. solis: Meklēšana, filtri un kārtošana

🎯 Lietotājs var atrast vajadzīgo pasākumu.

**Prasības**
- Sarakstā ir forma (`GET`, nevis `POST`): teksta meklēšana nosaukumā un vietā, filtrs
  "Tikai šonedēļ", kārtošana "Drīzākie / Jaunākie pievienotie".
- Filtri ir redzami URL (`/events?q=koncerts&week=1`), tāpēc saiti var nosūtīt citam.
- Lapošana saglabā filtrus (`->withQueryString()`).

**Testi**: meklēšana atrod atbilstošo un neatrod neatbilstošo; filtrs strādā.

**Mājieni**: `$query->when($request->q, fn ($q, $term) => ...)`, *Local Scopes* (`scopeUpcoming`).

---

## 9. solis: Pieteikšanās pasākumam (RSVP)

🎯 Lietotāji var pieteikties uz pasākumu un atteikties no tā. Šis ir pirmais **ne-CRUD** solis.

**Prasības**
- Pivot tabula `event_user` (`event_id`, `user_id`, `timestamps`, unikāls pāris).
- Sakarības `Event::attendees()` un `User::attendingEvents()` (belongsToMany).
- `POST /events/{event}/attend` un `DELETE /events/{event}/attend`.
- Biznesa noteikumi:
  - organizators nevar pieteikties uz savu pasākumu;
  - ja `capacity` ir sasniegta, pieteikšanās tiek noraidīta ar saprotamu ziņu;
  - uz pagājušu pasākumu pieteikties nevar.
- Pasākuma lapā redzams "Brīvas vietas: X no Y" un dalībnieku skaits.
- Lapa `GET /my-events` ar diviem sarakstiem: "Organizēju" un "Piedalos".

**Testi**: katram biznesa noteikumam vismaz viens tests. Īpaši pārbaudi pēdējo brīvo vietu.

**Mājieni**: `attach()`, `detach()`, `syncWithoutDetaching()`. Noteikumus var likt politikā (`attend`).

❓ Divi lietotāji vienlaikus piesakās uz pēdējo vietu. Kas var notikt? Kā to novērst?
(Meklē: *race condition*, `lockForUpdate`.)

---

## 10. solis: E-pasta paziņojums

🎯 Organizators saņem e-pastu, kad kāds piesakās uz viņa pasākumu.

**Prasības**
- `php artisan make:notification NewAttendee` ar `mail` kanālu: dalībnieka vārds, pasākuma nosaukums
  un saite uz pasākumu.
- Paziņojums tiek nosūtīts 9. soļa pieteikšanās darbībā.
- Lokāli e-pasts redzams **Mailpit**: http://localhost:8025

**Testi**: `Notification::fake()`, tad `Notification::assertSentTo($organizer, NewAttendee::class)`.

❓ Kāpēc testos e-pastus nesūta pa īstam?

---

## 11. solis: Gaidīšanas saraksts (waiting list)

🎯 Ja pasākums ir pilns, lietotājs nonāk gaidīšanas sarakstā un automātiski
iegūst vietu, kad kāds atsakās. Šajā solī ir **visvairāk biznesa loģikas**.

**Noteikumi**
1. Ja pasākumā ir brīvas vietas, pieteikšanās dod statusu **dalībnieks** (`attending`).
2. Ja pasākums ir pilns, pieteikšanās dod statusu **gaida** (`waiting`). Lietotājs redz
   "Tu esi **N.** gaidīšanas sarakstā". Tas aizstāj 9. soļa noteikumu, ka pilnā pasākumā
   pieteikšanās tiek noraidīta.
3. Gaidīšanas saraksta secība: kurš pirmais pieteicās, tas pirmais tiek uz pasākumu (FIFO).
4. `capacity` ierobežo tikai dalībniekus, nevis gaidītājus. Ja `capacity` ir `null`,
   gaidīšanas saraksts nekad nerodas.
5. Kad **dalībnieks** atsakās, pirmais gaidītājs **automātiski** kļūst par dalībnieku un
   saņem paziņojumu `PromotedFromWaitlist` (tāpat kā 10. solī).
6. Kad **gaidītājs** atsakās, neviens netiek pārcelts, un pārējo pozīcijas samazinās.
7. Ja organizators **palielina** `capacity`, uz jaunajām vietām tiek pārcelti pirmie gaidītāji.
8. Ja organizators mēģina **samazināt** `capacity` zem esošo dalībnieku skaita, tiek
   parādīta validācijas kļūda.
9. 9. soļa noteikumi paliek spēkā (organizators nevar pieteikties, pagātnes pasākumi ir slēgti).

**Prasības**
- Migrācija, kas pievieno pivot tabulai `event_user` kolonnu `status` ar noklusējumu
  `attending` (esošie dalībnieki paliek dalībnieki).
- Visa loģika ir **vienā vietā**, nevis kontrolierī. Piemēram, klases
  `app/Actions/JoinEvent.php` un `app/Actions/LeaveEvent.php`, vai metodes modelī `Event`.
  Kontrolieris tikai izsauc darbību un parāda rezultātu.
- Pieteikšanās un atteikšanās notiek **transakcijā** ar pasākuma rindas bloķēšanu
  (`DB::transaction` + `lockForUpdate()`). Tā tiek atrisināts 9. soļa jautājums par
  pēdējo vietu.
- Pasākuma lapā: "Dalībnieki X / Y, gaida Z". Organizators redz gaidītāju sarakstu secībā.
- 9. solī izveidotā lapa `/my-events` rāda arī pasākumus, kuros lietotājs gaida, un viņa pozīciju.

**Testi**: šeit raksti testus **pirms** koda (TDD). Katram noteikumam vismaz viens tests:

| Situācija | Sagaidāmais rezultāts |
|---|---|
| capacity 2, pieteicies 1, piesakās jauns | `attending` |
| capacity 2, pieteikušies 2, piesakās jauns | `waiting`, pozīcija 1 |
| ... un vēl viens | `waiting`, pozīcija 2 |
| dalībnieks atsakās | 1. gaidītājs → `attending` un saņem paziņojumu, 2. gaidītājs → pozīcija 1 |
| gaidītājs atsakās | dalībnieku skaits nemainās, nevienam nav paziņojuma |
| capacity `null`, piesakās 100 | visi `attending` |
| capacity 2 → 4, gaida 3 | pārcelti 2 pirmie, 1 joprojām gaida |
| capacity 4 → 1, dalībnieki 3 | validācijas kļūda, nekas nemainās |

**Mājieni**
- `->wherePivot('status', 'waiting')->orderByPivot('created_at')`
- `updateExistingPivot()`
- Paziņojumu sūti tikai pēc veiksmīgas transakcijas (`afterCommit`), citādi lietotājs
  var saņemt e-pastu par vietu, kas viņam netika piešķirta.

**DevOps**: pirms izvietošanas VPS datubāzē jau ir dalībnieki (no 9. soļa). Pēc izvietošanas
pārbaudi, ka viņi joprojām ir dalībnieki:
```bash
cd ~/app && docker compose exec db psql -U laravel -c 'select event_id, user_id, status from event_user limit 10'
```

❓ Kāpēc loģiku labāk neturēt kontrolierī? (Padomā par API 16. solī, kur vajadzēs to pašu.)
❓ Kas notiktu, ja migrācija pievienotu kolonnu `status` **bez** noklusējuma vērtības?
❓ Ja pārcelšana izdodas, bet e-pasta sūtīšana neizdodas, vai pārcelšanu vajag atcelt?

---

## 12. solis: Rinda (queue) un `worker` serviss

🎯 E-pasta sūtīšana nekavē lietotāju: tā notiek fonā.

**Prasības (Laravel)**
- `NewAttendee` un `PromotedFromWaitlist` implementē `ShouldQueue`.
- `QUEUE_CONNECTION=database` (pārbaudi `.env` un migrāciju `jobs`).
- Pārliecinies, ka bez rindas apstrādātāja e-pasts **nepienāk**: darbs gaida tabulā `jobs`.

**Prasības (DevOps)**
1. **Lokāli**: pievieno `compose.yaml` servisu `queue`, kas izmanto to pašu attēlu kā `app`
   un palaiž `php artisan queue:work`. Pēc `make up` e-pasts pienāk Mailpit.
2. **Produkcijā**: pievieno `deploy/compose.prod.yaml` servisu `worker`:
   ```yaml
   worker:
     image: ${IMAGE:?IMAGE is not set}
     restart: unless-stopped
     command: ["php", "artisan", "queue:work", "--tries=3"]
     environment: *app-env                 # tie paši mainīgie, kas app (YAML anchor: app servisā environment: &app-env)
     depends_on:
       db:
         condition: service_healthy
     healthcheck:
       disable: true                        # ⚠️ izlasi zemāk
   ```
3. Izvieto un pārbaudi VPS: `docker compose ps`, `docker compose logs worker`.

> ⚠️ `prod` attēlam ir `HEALTHCHECK`, kas pārbauda HTTP portu 8000. `worker` HTTP
> neklausās, tāpēc bez `healthcheck: disable: true` tas būs *unhealthy*, un
> `docker compose up --wait` (deploy solis) **neizdosies**. Izmēģini to, izlasi
> kļūdu un tikai tad salabo.

> 💡 Produkcijā nav e-pasta servera. Iestati `MAIL_MAILER: log`, un e-pasti
> parādīsies `docker compose logs worker`.

❓ Kāpēc `worker` jāpārstartē pēc katras izvietošanas? Kas notiek, ja to nedara?

---

## 13. solis: Pasākuma attēla augšupielāde

🎯 Organizators var pievienot pasākumam vāka attēlu.

**Prasības (Laravel)**
- Kolonna `cover_path` (var būt `null`).
- Formā `<input type="file">` un `enctype="multipart/form-data"`.
- Validācija: `image`, `max:2048`, tikai jpg/png/webp.
- Saglabā diskā `public` (`$request->file('cover')->store('covers', 'public')`).
- Labojot jaunu attēlu, vecais tiek dzēsts. Dzēšot pasākumu, tiek dzēsts arī attēls.
- Lokāli: `php artisan storage:link`.

**Testi**: `Storage::fake('public')`, `UploadedFile::fake()->image('cover.jpg')`, `Storage::disk('public')->assertExists(...)`.
Pārbaudi arī, ka `.pdf` fails tiek noraidīts.

**Prasības (DevOps)**
1. Izvieto **bez** izmaiņām serverī. Augšupielādē attēlu adresē :8080. Vai tas parādās?
2. Saite `public/storage` neeksistē `prod` attēlā. Pievieno to Dockerfile posmā `prod`
   (piemēram, `RUN ln -s ../storage/app/public public/storage`).
3. Augšupielādē attēlu un tad **izvieto vēlreiz**. Kur pazuda attēls? 😱
4. Pievieno `app` servisam sējumu (volume) `uploads:/app/storage/app/public` un izvieto vēlreiz.
   Tagad attēli pārdzīvo izvietošanu.

❓ Kāpēc konteinera failu sistēma nav piemērota lietotāju failiem?
❓ Kā šo problēmu risina lielos projektos ar vairākiem serveriem? (Meklē: *S3, object storage*.)

---

## 14. solis: Atgādinājumi un plānotājs (scheduler)

🎯 Dalībnieki dienu pirms pasākuma saņem atgādinājumu.

**Prasības (Laravel)**
- Artisan komanda `php artisan events:send-reminders`: atrod pasākumus, kas sākas pēc
  24–48 stundām, un katram dalībniekam nosūta paziņojumu `EventReminder` (rindā).
- Atgādinājums netiek nosūtīts divreiz (piemēram, kolonna `reminder_sent_at` vai pivot laukā).
- Ieplāno komandu failā `routes/console.php` katru stundu: `Schedule::command(...)->hourly()`.
- Pārbaudi: `php artisan schedule:list`.

**Testi**: `$this->travelTo(...)` laika pārbīdei, `$this->artisan('events:send-reminders')->assertSuccessful()`,
`Notification::fake()`. Pārbaudi, ka otrā palaišana neko nesūta.

**Prasības (DevOps)**: produkcijā pievieno servisu `scheduler` ar
`command: ["php", "artisan", "schedule:work"]` (līdzīgi kā `worker`, arī bez healthcheck).

❓ Kāpēc plānotājam jādarbojas **tikai vienā** konteinerī, pat ja lietotnes ir 3 kopijas?

---

## 15. solis: Eksports (CSV un kalendārs)

🎯 Dati izkļūst no lietotnes citos rīkos.

**Prasības**
- `GET /events/{event}/attendees.csv`: tikai organizatoram. CSV ar dalībnieku vārdu, e-pastu un
  pieteikšanās laiku. Izmanto `response()->streamDownload()`.
- `GET /events/{event}/calendar.ics`: ikvienam. Fails, ko var importēt Google/Outlook kalendārā
  (`text/calendar`, laukiem `BEGIN:VEVENT`, `DTSTART`, `SUMMARY`, `LOCATION`).
- Pogas pasākuma lapā.

**Testi**: CSV satur dalībnieka e-pastu; cits lietotājs saņem 403; `.ics` atbildei ir pareizs `Content-Type`.

**Mājieni**: `fputcsv()`. Laiku `.ics` failā raksti UTC formātā `Ymd\THis\Z`.

---

## 16. solis: JSON API

🎯 Mobilā lietotne (vai cita sistēma) var nolasīt pasākumus.

**Prasības**
- `php artisan install:api` (uzstāda Sanctum un `routes/api.php`).
- `GET /api/events`: publisks, ar lapošanu, caur `EventResource` (nerāda organizatora e-pastu!).
- `GET /api/my-events`: tikai ar **token** (`auth:sanctum`).
- Lapā "Profils" lietotājs var izveidot un atsaukt API token.
- Rate limit: 60 pieprasījumi minūtē.

**Testi**: `getJson('/api/events')->assertJsonStructure([...])`; bez token `/api/my-events` atgriež 401;
ar `Sanctum::actingAs($user)` atgriež 200.

**DevOps**: pēc izvietošanas pārbaudi no termināļa:
```bash
curl -s http://localhost:8080/api/events | python3 -m json.tool
curl -s -H "Authorization: Bearer <token>" http://localhost:8080/api/my-events
```

❓ Kāpēc API atbildēs izmanto Resource klases, nevis atgriež modeli tieši?

---

## 17. solis: Panelis un veiktspēja

🎯 Lietotājs redz kopsavilkumu, un lapas neizpilda liekus SQL vaicājumus.

**Prasības**
- `GET /dashboard` (pēc pieteikšanās lietotāju novirza uz šejieni): mani pasākumi, kopējais
  dalībnieku skaits manos pasākumos, nākamais pasākums, uz kuru piedalos.
- Sarakstā `/events` blakus katram pasākumam redzams dalībnieku skaits **bez N+1 problēmas**
  (`withCount('attendees')`, `with('organizer')`).
- Failā `AppServiceProvider::boot()` ieslēdz `Model::preventLazyLoading(! app()->isProduction());`
  un izlabo visas kļūdas, kas parādās.

**Testi**: panelis rāda pareizus skaitļus.

❓ Kas ir N+1 problēma? Cik SQL vaicājumu izpildītu saraksts ar 10 pasākumiem bez `with()`?

---

## ★ Papilduzdevumi

Izvēlies vienu vai vairākus:

1. **Paroles atjaunošana**: "Aizmirsi paroli?" ar e-pastu (Mailpit) un `Password::sendResetLink()`.
2. **E-pasta apstiprināšana**: `MustVerifyEmail`. Pasākumus var veidot tikai apstiprināts lietotājs.
3. **Administratora loma**: kolonna `is_admin`. Administrators var labot un dzēst jebkuru pasākumu (`Gate::before`).
4. **Mīkstā dzēšana**: `SoftDeletes` pasākumiem un lapa "Atkritne" ar atjaunošanu.
5. **Latviešu valoda**: `APP_LOCALE=lv`, tulkojumu faili `lang/lv/`, validācijas ziņas latviski.
6. **Komentāri**: dalībnieki var komentēt pasākumu (vēl viena 1:N sakarība + politika).
7. **Stingrāka analīze**: paaugstini `phpstan.neon` līmeni līdz 8 un izlabo kļūdas.
8. **Uzraudzība**: maršruts `/up` jau eksistē. Pievieno pārbaudi, ka arī datubāze un rinda strādā,
   un izmanto to deploy smoke test solī.
9. **Atgriešana ar migrācijām**: izveido migrāciju, kas **dzēš** kolonnu. Izvieto un tad mēģini atgriezt
   (rollback) uz iepriekšējo versiju. Kas salūzt? Kā to plāno īstos projektos?
   (Meklē: *expand and contract migrations*.)

---

## Pasniedzējam

- Ieteicamais temps: 1.–3. solis pirmajā nodarbībā, tālāk 1–2 soļi nodarbībā.
- 11. solis ir **biznesa loģikas kodols**: ieplāno tam vismaz vienu pilnu nodarbību.
- 12., 13. un 14. solis ir **DevOps kodols**: tajos lietotnes izmaiņas prasa izmaiņas
  `deploy/compose.prod.yaml`, Dockerfile vai serverī. Ieplāno tiem vairāk laika.
- Vērtēšana: PR vēsture Gitea (mazi, skaidri komiti), testu pārklājums jaunajām funkcijām,
  zaļš CI un strādājoša versija adresē :8080.
