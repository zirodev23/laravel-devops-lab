# DevOps laboratorija: uzdevumi studentiem (Windows 11 + WSL2)

Šajos uzdevumos tu savā datorā izveidosi īstu DevOps darba plūsmu, tādu pašu,
kādu izmanto neliels uzņēmums:

```
tavs kods ──git push──▶ Gitea ──▶ CI (lint, analīze, testi, būvēšana) ──▶ Reģistrs ──▶ Deploy ──▶ VPS
```

Pildi uzdevumus **pēc kārtas**, jo katrs balstās uz iepriekšējo. Katram uzdevumam ir:

- 🎯 **Mērķis**: ko tu iemācīsies
- 🛠 **Soļi**: kas jādara
- ✅ **Pārbaude**: kā zināt, ka uzdevums izpildīts
- ❓ **Jautājumi**: pieraksti īsas atbildes savās piezīmēs (pasniedzējs var pajautāt)

> **Apzīmējumi**
> `PS>` nozīmē **Windows PowerShell** komandu.
> `$` nozīmē **Ubuntu (WSL)** termināļa komandu.
> Izpildi komandas pa vienai un **izlasi izvadi**, pirms turpini.

Vārdnīca: *image* = Docker attēls, *container* = konteineris, *repository* =
repozitorijs, *branch* = zars, *commit* = komits, *pipeline* = CI/CD konveijers,
*deploy* = izvietošana serverī, *rollback* = atgriešana uz iepriekšējo versiju.

---

## A daļa: Datora sagatavošana

### 0. uzdevums: Pārbaudi savu datoru

🎯 Pārliecinies, ka tavs dators var darbināt laboratoriju.

🛠 Soļi
1. Atver **Task Manager → Performance**.
   - **Memory**: pieraksti RAM apjomu. Minimums ir 8 GB, ērti strādāt var ar 16 GB.
   - **CPU**: laukā *Virtualization* jābūt **Enabled**. Ja tur ir *Disabled*,
     ieslēdz to BIOS/UEFI iestatījumos (meklē *Intel VT-x*, *AMD-V* vai *SVM*).
2. Atver **File Explorer → This PC** un apskati, cik brīvas vietas ir diskā **C:**.
   Vajag **vismaz 20 GB brīvas vietas**.
3. Nospied `Win + R`, ieraksti `winver` un nospied Enter. Vajag Windows 11 (vai Windows 10 22H2).

✅ Pārbaude: virtualizācija ir ieslēgta, RAM ≥ 8 GB, un C: diskā ir ≥ 20 GB brīvas vietas.

❓ Jautājumi
1. Kāpēc Docker uz Windows vajadzīga aparatūras virtualizācija?
2. WSL glabā Linux failus vienā lielā virtuālā diska failā uz C:. Kas notiek
   ar šo failu, kad tu lejupielādē 2 GB lielu Docker attēlu?

---

### 1. uzdevums: Instalē WSL2 un Ubuntu

🎯 Palaid īstu Linux sistēmu Windows iekšienē.

🛠 Soļi
1. Atver **PowerShell kā administrators** un izpildi:
   ```powershell
   PS> wsl --install -d Ubuntu
   ```
2. **Pārstartē** datoru, kad tas tiek prasīts.
3. Pēc pārstartēšanas Ubuntu atvērsies pats. Izvēlies **lietotājvārdu** (mazajiem
   burtiem, bez atstarpēm) un **paroli**. Šī parole būs vajadzīga komandai `sudo`.
4. Atkal PowerShell (administratora tiesības vairs nav vajadzīgas):
   ```powershell
   PS> wsl -l -v
   ```

✅ Pārbaude: sarakstā ir `Ubuntu` ar **VERSION 2**.

❓ Jautājumi
1. Kāda ir atšķirība starp WSL1 un WSL2?
2. Ubuntu terminālī izpildi `uname -a`. Kāds kodols (kernel) darbojas?

---

### 2. uzdevums: Piešķir WSL pietiekami daudz atmiņas

🎯 Nosaki, cik daudz RAM un swap drīkst izmantot WSL.

🛠 Soļi
1. Windows vidē atver Notepad un izveido failu `C:\Users\<tavs-windows-lietotājs>\.wslconfig`.
   Pārliecinies, ka tas netiek saglabāts kā `.wslconfig.txt`.
   ```ini
   [wsl2]
   memory=6GB      # apmēram puse līdz divas trešdaļas no RAM (ja tev ir 8 GB, liec 4GB)
   swap=4GB
   ```
2. Pārstartē WSL:
   ```powershell
   PS> wsl --shutdown
   ```
3. Atver Ubuntu vēlreiz un izpildi:
   ```bash
   $ free -h
   $ nproc
   ```

✅ Pārbaude: `free -h` rāda kopējo atmiņu, kas ir tuvu tavam iestatījumam.

❓ Jautājums: kas notiek ar Windows, ja WSL drīkst izmantot *visu* RAM?

---

### 3. uzdevums: Instalē Docker Desktop

🎯 Instalē Docker un savieno to ar Ubuntu.

🛠 Soļi
1. Lejupielādē un instalē **Docker Desktop for Windows** no docker.com.
   Instalēšanas laikā atstāj atzīmētu **"Use WSL 2 instead of Hyper-V"**.
2. Palaid Docker Desktop un atver **Settings**:
   - **General**: jābūt atzīmētam *Use the WSL 2 based engine*.
   - **Resources → WSL integration**: ieslēdz **Ubuntu**, tad spied *Apply & restart*.
   - (Pēc izvēles) **Resources → Advanced → Disk image location**: ja tev ir
     cits disks ar vairāk brīvas vietas, pārvieto Docker disku uz to.
3. Ubuntu terminālī:
   ```bash
   $ docker version
   $ docker compose version
   $ docker run --rm hello-world
   ```

✅ Pārbaude: `hello-world` izdrukā *"Hello from Docker!"*.

❓ Jautājumi
1. `docker version` rāda **Client** un **Server**. Kur darbojas katrs no tiem?
2. Izlasi tekstu, ko izdrukā `hello-world`. Uzskaiti 4 soļus, ko izpildīja Docker.

---

### 4. uzdevums: Sagatavo Linux rīkus

🎯 Instalē laboratorijai vajadzīgos rīkus un iestati Git un VS Code.

🛠 Soļi
1. Ubuntu terminālī:
   ```bash
   $ sudo apt update && sudo apt install -y make git python3 openssh-client curl
   $ git config --global user.name  "Tavs Vārds"
   $ git config --global user.email "tu@example.com"
   $ git config --global init.defaultBranch main
   ```
2. Instalē **VS Code** uz Windows un pievieno paplašinājumu **WSL** (no Microsoft).
3. Izveido projektu mapi **Linux failu sistēmā** un atver to VS Code:
   ```bash
   $ mkdir -p ~/projects && cd ~/projects
   $ code .
   ```
   VS Code apakšējā kreisajā stūrī jābūt redzamam **WSL: Ubuntu**.

✅ Pārbaude: `make --version`, `git --version` un `python3 --version` strādā,
un VS Code ir pieslēgts WSL.

❓ Jautājums: kāpēc kodam jāatrodas mapē `~/projects`, nevis
`/mnt/c/Users/...`? (Mājiens: ātrums un failu tiesības.)

---

## B daļa: Docker pamati

### 5. uzdevums: Tavi pirmie konteineri

🎯 Apgūsti ikdienas Docker komandas.

🛠 Soļi
```bash
$ docker run -d --name web -p 8081:80 nginx      # palaid tīmekļa serveri fonā
$ docker ps                                       # kas šobrīd darbojas?
```
Atver http://localhost:8081 savā Windows pārlūkā.

```bash
$ docker logs web                                 # tikko veiktie pieprasījumi
$ docker exec -it web bash                        # čaula konteinera IEKŠIENĒ
#   cat /etc/os-release ; ls /usr/share/nginx/html ; exit
$ docker stop web && docker rm web
$ docker images                                   # attēli tavā diskā
$ docker system df                                # cik vietas aizņem Docker
```

Tagad izmēģini **sējumu** (volume), t.i., datus, kas paliek arī pēc konteinera dzēšanas:
```bash
$ mkdir -p ~/projects/hello && echo '<h1>Sveiki no WSL</h1>' > ~/projects/hello/index.html
$ docker run -d --name web -p 8081:80 -v ~/projects/hello:/usr/share/nginx/html:ro nginx
```
Atsvaidzini lapu. Izmaini `index.html` un atsvaidzini vēlreiz. Kad esi pabeidzis:
`docker rm -f web`.

✅ Pārbaude: tu redzēji savu HTML lapu, ko pasniedz konteineris.

❓ Jautājumi
1. Kāda ir atšķirība starp **attēlu** (image) un **konteineri** (container)?
2. Ko nozīmē `-p 8081:80`? Kurš skaitlis attiecas uz tavu datoru?
3. Kas notiek ar failiem, kas ierakstīti konteinera iekšienē, kad tu izpildi `docker rm`?

---

## C daļa: DevOps laboratorija

### 6. uzdevums: Palaid laboratoriju

🎯 Palaid savu GitHub līdzīgo serveri, CI izpildītāju (runner), attēlu reģistru un serveri.

🛠 Soļi
1. Pārliecinies, ka Docker Desktop darbojas.
2. Ubuntu terminālī:
   ```bash
   $ cd ~/projects
   $ git clone https://github.com/zirodev23/laravel-devops-lab.git
   $ cd laravel-devops-lab/lab
   $ make setup          # pirmo reizi tas aizņem 5-10 minūtes
   ```
3. Kamēr tas darbojas, atver `lab/bin/setup.sh` VS Code un seko līdzi katram
   `==>` solim.
4. Kad tas ir pabeigts:
   ```bash
   $ make status
   $ make          # visu laboratorijas komandu saraksts
   ```

✅ Pārbaude: `make status` rāda **gitea**, **runner**, **registry** un **vps** kā
*running* (vai *healthy*), un mape `~/projects/laravel-app` eksistē.

❓ Jautājumi
1. Nosauc 4 laboratorijas servisus un ar vienu teikumu apraksti, ko katrs dara
   (skat. `lab/compose.yaml`).
2. Kādus noslēpumus (secrets) izveidoja setup, un kur tie glabājas? Kāpēc tos
   nesaglabā Git repozitorijā?
3. Runner piemontē `/var/run/docker.sock`. Ko tas ļauj darīt CI uzdevumam?

---

### 7. uzdevums: Ekskursija pa laboratoriju

🎯 Iepazīsti Gitea, CI izpildītāju un reģistru.

🛠 Soļi
1. Atver http://localhost:3000 un pieslēdzies kā `student` / `student123`.
2. Atver repozitoriju **laravel-app**:
   - **Code**: tie paši faili, kas mapē `~/projects/laravel-app`.
   - **Actions**: **CI** palaišana, ko sāka setup. Atver to un izlasi katra
     uzdevuma (job) žurnālu.
   - **Settings → Actions → Secrets** un **Variables**: pieraksti to nosaukumus.
     Vai vari izlasīt kāda noslēpuma vērtību?
   - **Site Administration → Actions → Runners**: vai `lab-runner` ir tiešsaistē?
3. Reģistrs: atver http://localhost:5000/v2/_catalog

✅ Pārbaude: pirmā CI palaišana ir **zaļa** (visi uzdevumi ✔), un reģistra
katalogā ir `student/laravel-app`.

❓ Jautājumi
1. Uzzīmē `ci.yml` uzdevumus kā kastītes ar bultām (`needs:`). Kuri uzdevumi
   var izpildīties paralēli?
2. Kāpēc uzdevums `publish` izpildās tikai zarā `main`?
3. Kāda ir atšķirība starp **noslēpumu** (secret) un **mainīgo** (variable)?

---

### 8. uzdevums: Lokālā izstrādes vide

🎯 Darbini lietotni savā datorā, lai koda izmaiņas uzreiz būtu redzamas.

> 💡 Maz RAM? Apstādini laboratoriju, kamēr strādā lokāli (`cd ~/projects/laravel-devops-lab/lab && make down`),
> un vēlāk palaid to atkal ar `make up`.

🛠 Soļi
```bash
$ cd ~/projects/laravel-app
$ code .
$ make setup         # tikai pirmo reizi
$ make               # visu īsceļu saraksts
```
- Lietotne: http://localhost:8000
- Mailpit (notver e-pastus): http://localhost:8025

Atver `resources/views/welcome.blade.php`, izmaini kādu redzamu virsrakstu,
saglabā un atsvaidzini pārlūku.

```bash
$ make test
$ make lint
$ make stan
$ make shell         # čaula lietotnes konteinerī: izmēģini `php artisan about`, tad `exit`
```

✅ Pārbaude: tavas izmaiņas parādās pārlūkā bez pārbūvēšanas, un test, lint un
stan izpildās veiksmīgi.

❓ Jautājumi
1. Kāpēc izmaiņas ir redzamas uzreiz? (Apskati `volumes:` failā `compose.yaml`.)
2. Lietotne darbojas konteinerī. Kā tā atrod datubāzi pēc `DB_HOST: db`?

---

### 9. uzdevums: Dockerfile iekšiene (attēli, posmi, kešatmiņa)

🎯 Izproti daudzposmu būvēšanu (multi-stage build) un slāņu kešatmiņu.

🛠 Soļi
1. Izlasi `Dockerfile` no sākuma līdz beigām. Atrodi posmus: `base`, `dev`,
   `vendor`, `assets`, `ci`, `prod`.
2. Uzbūvē produkcijas attēlu un izpēti to:
   ```bash
   $ make prod-build
   $ docker images laravel-app
   $ docker history laravel-app:local
   ```
3. Uzreiz palaid būvēšanu **vēlreiz** un nomēri laiku: `time make prod-build`.
4. Izmaini vienu rindu failā `resources/views/welcome.blade.php` un būvē vēlreiz.
   Kuri soļi ir `CACHED`, un kuri tiek izpildīti no jauna?
5. Tagad pievieno tukšu rindu `composer.json` beigās, būvē vēlreiz un salīdzini.
   **Pēc tam atcel šīs izmaiņas** (`git checkout composer.json`).

✅ Pārbaude: tu vari izskaidrot, kāpēc otrā būvēšana bija daudz ātrāka par pirmo.

❓ Jautājumi
1. Kāpēc Dockerfile kopē `composer.json composer.lock` **pirms** `COPY . .`?
2. `prod` attēlā nav Node.js, bet tajā ir nokompilēti CSS un JS faili. Kā tā?
3. Kāpēc produkcijas konteineris darbojas kā `www-data`, nevis kā `root`?
4. Salīdzini `laravel-app:local` (prod) un `app-ci:local` izmērus (ja palaidi
   `make ci`). Kāpēc tie atšķiras?

---

### 10. uzdevums: Docker Compose: salauz un salabo

🎯 Izproti servisus, tīklus, vides mainīgos un sējumus.

🛠 Soļi
1. Failā `compose.yaml` nomaini `DB_HOST: db` uz `DB_HOST: database`.
2. Pielieto izmaiņas: `make up`. Atver http://localhost:8000. Kādu kļūdu tu redzi?
3. Izmeklē problēmu kā inženieris:
   ```bash
   $ docker compose ps
   $ docker compose logs app --tail 50
   $ docker compose exec app getent hosts db
   $ docker compose exec app getent hosts database
   ```
4. Atgriez vērtību `db` un izpildi `make up`.
5. Ieskaties datubāzē:
   ```bash
   $ docker compose exec db psql -U laravel -c '\dt'
   ```
6. Eksperiments ar sējumiem:
   - `make down`, tad `make up`. Vai tabulas joprojām ir?
   - `docker compose down -v`, tad `make setup`. Kas notika ar datiem?

✅ Pārbaude: tu salauzi lietotni, atradi cēloni žurnālos un to salaboji.

❓ Jautājumi
1. Kāpēc `db` tiek pārvērsts IP adresē, bet `database` netiek?
2. Kāda ir atšķirība starp `docker compose down` un `docker compose down -v`?

---

### 11. uzdevums: Git darba plūsma: zars, push, pull request

🎯 Strādā kā komanda: nekad nesūti izmaiņas tieši uz `main`.

🛠 Soļi
1. Ļauj Git atcerēties tavu Gitea paroli (laboratorijā tas ir pieļaujami, **īstā darbā nē**):
   ```bash
   $ git config --global credential.helper store
   ```
2. Izveido zaru, veic izmaiņas un nosūti tās:
   ```bash
   $ cd ~/projects/laravel-app
   $ git switch -c feature/my-heading
   # izmaini resources/views/welcome.blade.php
   $ git add -A && git commit -m "Change welcome heading"
   $ git push -u origin feature/my-heading      # lietotājs: student / parole: student123
   ```
3. Gitea atver **Pull Requests → New Pull Request**: apvieno `feature/my-heading` ar `main`.
4. Vēro, kā sākas **CI** tavam pull request. Pagaidi, līdz tas kļūst zaļš.
5. Gitea **apvieno (Merge)** pull request. Tad atjauno savu lokālo kopiju:
   ```bash
   $ git switch main && git pull
   ```
6. Atver **Actions** vēlreiz: zarā `main` ir sākusies jauna CI palaišana.

✅ Pārbaude: tavas izmaiņas ir zarā `main`, un tu redzēji CI izpildāmies **divreiz**
(vienreiz PR, vienreiz `main`).

❓ Jautājumi
1. Tikai zara nosūtīšana CI nepalaida, bet PR atvēršana palaida. Kāpēc?
   (Apskati `ci.yml` sadaļu `on:`.)
2. Kurš uzdevums PR palaišanā tika **izlaists** (skipped), bet zarā `main` izpildījās?

---

### 12. uzdevums: Salauz konveijeru (ar nolūku)

🎯 Redzi, kā katrs kvalitātes vārts noķer citu kļūdas veidu.

Katru daļu dari **savā zarā** un atver tai PR. Katrai daļai:
1. Vispirms palaid atbilstošo lokālo komandu un redzi, kā tā neizdodas.
2. Nosūti izmaiņas un atver PR, tad vēro, kā CI krīt. Izlasi žurnālu un atrodi precīzo rindu.
3. Salabo, nosūti vēlreiz un vēro, kā CI kļūst zaļš.

**12a: Koda stils (Pint)**. Failā `routes/web.php` nomaini `view('welcome')` uz
`view("welcome")`. Lokāli: `make lint`. Salabo automātiski ar `make fix`.

**12b: Krītošs tests**. Failā `tests/Feature/ExampleTest.php` aiz
`assertStatus(200)` pievieno šo rindu:
```php
$response->assertSee('DevOps rocks');
```
Lokāli: `make test`. Panāc, lai tests izdodas, pievienojot šo tekstu sākumlapai.

**12c: Tipu kļūda (Larastan)**. Failā `app/Models/User.php` pievieno šo metodi:
```php
public function displayName(): int
{
    return 'Name: '.$this->name;
}
```
Lokāli: `make stan`. Izlabo atgriežamo tipu, lai tas būtu pareizs.

**12d: Palaid visu konveijeru lokāli**: `make ci`

✅ Pārbaude: katrai no trim kļūdām tu Gitea redzēji sarkanu ❌ uzdevumu,
un pēc labojuma zaļu ✔.

❓ Jautājumi
1. Kurš CI uzdevums krita 12a, 12b un 12c gadījumā?
2. Kāpēc ir noderīgi, ka `make ci` izmanto **to pašu attēlu**, ko konveijers?
3. Vai labāk šīs kļūdas atrast lokāli vai CI? Kāpēc vajag abus?

---

### 13. uzdevums: Artefakti un reģistrs

🎯 Izproti, ko CI izveido: versijētu Docker attēlu.

🛠 Soļi
1. Pēc zaļas CI palaišanas zarā `main` atver http://localhost:5000/v2/_catalog
2. Apskati sava attēla birkas (tags):
   ```bash
   $ curl -s http://localhost:5000/v2/student/laravel-app/tags/list
   ```
3. Salīdzini birkas ar saviem komitiem:
   ```bash
   $ git log --format='%H %s' -5
   ```

✅ Pārbaude: katram zaļam komitam zarā `main` ir attēla birka, kas **sakrīt ar
pilno komita SHA**.

❓ Jautājumi
1. Kāpēc attēlus marķējam ar komita SHA, nevis tikai ar `latest`?
2. Ja CI krīt kādam komitam, vai šis komits saņem attēlu? Kāpēc tas ir svarīgi?

---

### 14. uzdevums: Serveris (VPS)

🎯 Apskaties pa Linux serveri tā, kā to darītu administrators.

🛠 Soļi
```bash
$ cd ~/projects/laravel-devops-lab/lab
$ make vps                 # SSH pieslēgšanās kā lietotājam "deploy"
```
Serverī:
```bash
whoami; id; hostname
cat ~/.ssh/authorized_keys
sudo sshd -T | grep -Ei 'passwordauthentication|permitrootlogin'
docker ps
df -h
sudo ufw status
exit
```
Tagad mēģini pieslēgties **bez** atslēgas (tam jāneizdodas):
```bash
$ ssh -p 2222 -o PubkeyAuthentication=no deploy@localhost
```

✅ Pārbaude: tu vari pieslēgties ar atslēgu, bet pieslēgšanās ar paroli tiek atteikta.

> ⚠️ Laboratorijas VPS neizpildi `ufw enable`. **Īstā** serverī vispirms
> atļauj portu 22 (`ufw allow OpenSSH`) un tikai *tad* ieslēdz ugunsmūri,
> citādi tu pats sev aizslēgsi piekļuvi.

❓ Jautājumi
1. Kāpēc SSH atslēgas ir drošākas par parolēm?
2. Kāpēc `PermitRootLogin no` ir laba ideja?
3. Atrašanās grupā `docker` ir gandrīz tas pats, kas būt root. Kāpēc?

---

### 15. uzdevums: Tava pirmā izvietošana (deploy)

🎯 Izvieto lietotni serverī ar vienu klikšķi.

🛠 Soļi
1. Izlasi `.gitea/workflows/deploy.yml`. Katram solim uzraksti vienu teikumu par to, ko tas dara.
2. Gitea: **Actions → Deploy → Run workflow** (zars `main`, laukā *tag* neko neraksti).
3. Seko žurnālam soli pa solim.
4. Atver http://localhost:8080
5. Apskati rezultātu serverī:
   ```bash
   $ make vps
   cd ~/app && ls -la
   cat compose.yaml
   docker compose ps
   docker compose logs app --tail 20
   exit
   ```

✅ Pārbaude: lietotne strādā adresē http://localhost:8080, un solis **Smoke test** ir zaļš.

❓ Jautājumi
1. Failam `.env` serverī ir tiesības `600` (`umask 077`). Kāpēc?
2. Ko pārbauda solis **Smoke test**, un kāpēc tas ir pēdējais solis?
3. VPS lejupielādē attēlus no `registry:5000`, bet CI tos nosūta uz `localhost:5000`.
   Kāpēc vienam un tam pašam reģistram ir dažādi nosaukumi?
4. Kāpēc izvietošana ir **manuāla**, bet CI notiek automātiski?

---

### 16. uzdevums: Funkcija no sākuma līdz beigām

🎯 Izej visu ciklu pats: kods → tests → PR → CI → deploy.

🛠 Soļi
1. Jauns zars: `feature/hello`.
2. Failā `routes/web.php` pievieno:
   ```php
   Route::get('/hello', fn () => ['message' => 'Sveiki no <tavs vārds>']);
   ```
3. Pievieno testu failā `tests/Feature/HelloTest.php`:
   ```php
   <?php

   namespace Tests\Feature;

   use Tests\TestCase;

   class HelloTest extends TestCase
   {
       public function test_hello_returns_a_message(): void
       {
           $this->get('/hello')
               ->assertOk()
               ->assertJsonStructure(['message']);
       }
   }
   ```
4. Lokāli: http://localhost:8000/hello, tad `make test`, `make lint` un `make stan`.
5. Nosūti izmaiņas, atver PR, pagaidi, līdz tas ir zaļš, un apvieno (merge).
6. Pagaidi, līdz pabeidzas CI palaišana zarā `main` (tās uzdevums **publish**), tad palaid **Deploy**.
7. Pārbaudi: `curl http://localhost:8080/hello`

✅ Pārbaude: `/hello` strādā "serverī" portā 8080.

❓ Jautājums: uzskaiti visas vietas, kurām tavs kods izgāja cauri ceļā no
redaktora līdz VPS.

---

### 17. uzdevums: Datubāzes migrācija produkcijā

🎯 Droši maini datubāzes shēmu, izmantojot migrācijas.

🛠 Soļi
1. Jauns zars: `feature/notes-table`.
2. Izveido migrāciju:
   ```bash
   $ make shell
   php artisan make:migration create_notes_table
   exit
   ```
3. Rediģē jauno failu mapē `database/migrations/`, lai tabulai būtu `id`,
   kolonna `string('text')` un `timestamps()`.
4. Lokāli: `make migrate`, tad
   `docker compose exec db psql -U laravel -c '\dt'`.
5. PR → zaļš CI → merge → Deploy.
6. Pārbaudi serverī:
   ```bash
   $ make vps
   cd ~/app && docker compose exec db psql -U laravel -c '\dt'
   exit
   ```

✅ Pārbaude: tabula `notes` eksistē VPS datubāzē. To izveidoja izvietošanas
solis `migrate --force`.

❓ Jautājumi
1. Kāpēc migrācijas izpilda **izvietošanas laikā**, nevis attēla būvēšanas laikā?
2. Kāpēc produkcijā vajag `--force`?

---

### 18. uzdevums: Atgriešana (rollback)

🎯 Atcel neveiksmīgu laidienu mazāk nekā minūtē.

🛠 Soļi
1. Gitea atver zara `main` sadaļu **Commits** un nokopē **pilno SHA** (40 simboli)
   kādam komitam, kas bija **pirms** 16. uzdevuma.
2. **Actions → Deploy → Run workflow**, ielīmē SHA laukā **tag** un palaid.
3. `curl -i http://localhost:8080/hello`. Ko tu saņem tagad?
4. Atgriezies uz jaunāko versiju: palaid **Deploy** ar tukšu *tag* lauku.

✅ Pārbaude: tu pārslēdzi darbojošos serveri uz vecu versiju un atpakaļ.

❓ Jautājumi
1. Kāpēc atgriešana bija tik ātra? (Būvēšana nenotika. Kāpēc?)
2. Tu atgriezi **kodu**, bet tabula `notes` no 17. uzdevuma joprojām ir
   datubāzē. Vai tā ir problēma? Kad tā varētu kļūt par problēmu?
3. Kas notiktu, ja tu ievadītu SHA, kam reģistrā nav attēla?

---

### 19. uzdevums (pēc izvēles): Izvietošana īstā VPS

🎯 Pierādi, ka tas pats konveijers strādā ar īstu serveri. Mainās tikai konfigurācija.

> 💶 Īsts VPS maksā naudu (Hetzner, DigitalOcean u.c. prasa dažus € mēnesī).
> Vispirms pajautā pasniedzējam un **izdzēs serveri**, kad esi pabeidzis.

🛠 Plāns
1. Izveido Ubuntu VPS un pievieno tam **publisko** atslēgu no `lab/.secrets/deploy_key.pub`.
2. Serverī: instalē Docker, izveido lietotāju `deploy` (grupā `docker`) un
   ieslēdz `ufw`, atļaujot portus 22 un 80.
3. Nosūti attēlu uz reģistru, kas serverim ir sasniedzams (Docker Hub vai GHCR),
   un pievieno konveijeram soli `docker login`.
4. Gitea **Settings → Actions → Variables** nomaini `VPS_HOST`, `VPS_PORT=22`,
   `APP_URL`, `REGISTRY` un `VPS_REGISTRY`.
5. Palaid **Deploy**.

❓ Jautājums: ko tu pievienotu, pirms sauktu šo risinājumu par "gatavu produkcijai"?
(Padomā par HTTPS, rezerves kopijām, uzraudzību un žurnāliem.)

---

### 20. uzdevums: Sakop un atbrīvo vietu diskā

🎯 Atstāj savu datoru kārtībā.

🛠 Soļi
```bash
$ docker system df                                  # kas aizņem vietu?
$ cd ~/projects/laravel-app && make down
$ cd ~/projects/laravel-devops-lab/lab && make down # apstādina (dati saglabājas)
$ docker image prune -a                             # dzēš neizmantotos attēlus
$ docker builder prune                              # dzēš būvēšanas kešatmiņu
```
Lai izdzēstu **visu** no laboratorijas: `make reset` (mapē `lab/`).

WSL un Docker diska faili paši nesamazinās. Lai atdotu vietu atpakaļ Windows,
pajautā pasniedzējam vai meklē "compact WSL vhdx".

✅ Pārbaude: `docker system df` rāda mazāk aizņemtas vietas nekā iepriekš.

---

## Papilduzdevumi

1. **Stingrāka analīze**: failā `phpstan.neon` paaugstini `level:` no 5 uz 8 un izlabo atrastās kļūdas.
2. **Aizsargā `main`**: Gitea **Settings → Branches** pievieno zaram `main` likumu,
   kas aizliedz tiešu push un pieprasa, lai CI pārbaudes būtu veiksmīgas.
3. **Jauns mainīgais**: padari `APP_NAME` konfigurējamu ar Gitea mainīgo
   (jāmaina gan `deploy.yml`, gan `deploy/compose.prod.yaml`).
4. **Automātiska izvietošana**: panāc, lai Deploy sākas automātiski pēc
   veiksmīga CI zarā `main`. Apspried ar kursabiedru: vai tā ir laba ideja?
5. **Pievieno servisu**: pievieno Redis failā `compose.yaml` un izmanto to kešatmiņai.

---

## Problēmu risināšana

| Problēma | Ko darīt |
|---|---|
| `Cannot connect to the Docker daemon` | Palaid Docker Desktop un pārbaudi **Settings → Resources → WSL integration → Ubuntu** |
| `port is already allocated` | Portu izmanto cits konteiners vai programma: `docker ps`, tad apstādini to |
| Viss ir ļoti lēns, būvēšana tiek pārtraukta | Nepietiek RAM: apstādini to vidi, ko neizmanto (`make down`), vai palielini `memory=` failā `.wslconfig` |
| `no space left on device` | `docker system df`, tad `docker image prune -a` un `docker builder prune` |
| `git push` katru reizi prasa paroli | `git config --global credential.helper store` |
| CI uzdevums paliek stāvoklī *waiting* | Pārbaudi, vai runner ir tiešsaistē: `cd lab && make logs s=runner` |
| Deploy krīt pie `docker compose pull` | Šim SHA attēls vēl nav izveidots: pagaidi CI uzdevumu **publish** vai izmanto pilno SHA |
| `localhost:3000` neatveras | `cd lab && make status`, tad `make up` |
| Failu īpašnieks mapē `~/projects` ir root | Izpildi komandas caur `make` (tas nodod tavu UID) vai `sudo chown -R $USER: .` |

---

➡️ **Tālāk**: būvē savu Laravel lietotni soli pa solim: [lv-app.md](lv-app.md)
