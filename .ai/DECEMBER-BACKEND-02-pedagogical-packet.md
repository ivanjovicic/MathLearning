# Pedagoško poređenje redosleda činilaca i MathVisual ugovor

Datum: 2026-12-09
Status: savetodavni paket za Issue #64; nije nastavničko odobrenje, konačna odluka vlasnika ni nalog za aktivaciju.

## Sažetak za odluku

Za izraz `a × b` razmatraju se dva dosledna čitanja:

- **Konvencija A — broj grupa pa veličina grupe:** `a × b` znači `a` jednakih grupa sa po `b` elemenata. Niz se može nacrtati kao `a` redova i `b` kolona.
- **Konvencija B — veličina grupe pa broj grupa:** `a × b` znači `b` jednakih grupa sa po `a` elemenata. Isti proizvod se može nacrtati kao `b` redova i `a` kolona.

Oba daju isti ukupan broj zbog komutativnosti, ali ne opisuju iste grupe u tekstualnom zadatku. Red i kolona su geometrijski smerovi; sami po sebi ne određuju šta se u priči broji kao grupa. Učeniku treba imenovati i broj grupa i broj elemenata u svakoj grupi.

**Savetodavna preporuka:** ako nastavnik odobri jedan redosled za prvi MathVisual šablon, A ima neposredniji oslonac u programu za drugi razred: prikaz tipa `m × n` objašnjava se sa `m` mesta i po `n` elemenata na svakom mestu. A se poklapa i sa sadašnjim MathVisual geometrijskim planom (`7` redova, `8` kolona za `7 × 8`). Ovo je preporuka za budući ograničeni vizuelni ugovor, ne dokaz da je A jedino dopušteno tumačenje i ne odobrenje nastavnog sadržaja.

**Legitimna alternativa:** B je matematički ispravno i poklapa se sa postojećim tekstualnim `StepEngine` objašnjenjem za `7 × 8` („saberi 7, 8 puta”). Niz od osam redova po sedam takođe prikazuje 56. Ako se izabere B, opisi u tekstu, autorisani koraci i vizuelni metapodaci moraju jasno reći da se redosled činilaca čita kao veličina grupe pa broj grupa.

Do odluke, backend zadržava oba postojeća ponašanja u njihovim odvojenim putanjama. Ne menja se globalna konvencija, ne objavljuje se hash i MathVisual ostaje isključen po podrazumevanim podešavanjima.

## Izvori i domet dokaza

1. **Normativni program za drugi razred.** Program uvodi množenje kao ponovljeno sabiranje jednakih sabiraka i prebrojavanje elemenata u jednakobrojnim disjunktnim skupovima. Geometrijski primer opisuje `m` mesta sa po `n` elemenata. To podržava grupno čitanje A, ali u dostupnom tekstu ne propisuje da prvi činilac u svakom nizu mora biti broj horizontalnih redova. [Službeni glasnik — program za drugi razred, str. 73](https://slgl.pravno-informacioni-sistem.rs/api/prins/viewdoc?uuid=893c4453-c577-4ff2-9a57-19f937dd7107#page=73).

2. **Program za treći razred.** Uključuje množenje jednocifrenim brojevima; to je uzrast u kojem se mogu sresti izrazi kao `7 × 8`. Program ne rešava ovu razliku u orijentaciji redova i kolona. [Službeni glasnik — program za treći razred, str. 7](https://slgl.pravno-informacioni-sistem.rs/api/prins/viewdoc?uuid=1cd9f883-ccfe-4a73-8ccd-95bc212169e1#page=7).

3. **Lokalni istraživački rad iz 2026.** Ispituje tri pristupa kod 89 učenika drugog razreda jedne beogradske škole; koristi jednake grupe, nizove i prikaze po deset. Rezultat je koristan za razgovor o raznovrsnim prikazima, ali prigodan uzorak iz jedne škole ne opravdava tvrdnju da je jedan redosled činilaca univerzalno efikasniji. [Veselinović, Zelić i Dabić Boričić, *Zbornik radova Pedagoškog fakulteta*, str. 39 i dalje](https://scindeks-clanci.ceon.rs/data/pdf/2560-550X/2026/2560-550X2602039V.pdf#page=7), [DOI](https://doi.org/10.5937/ZRPFU2629039V).

4. **Istraživanje vizuelne komunikacije iz 2018.** Podržava oprez: učenik može drukčije pročitati sliku nego što je autor zadatka nameravao. U radu se razlikuju brojevi uzorka u sažetku i metodi (636 naspram 236), pa kvantitativne zaključke treba proveriti pre daljeg korišćenja. Za ovaj paket koristi se samo kvalitativno upozorenje da dijagram treba označiti i verbalno protumačiti. [Milinković i Dabić Boričić, „Vizuelna komunikacija u nastavi matematike”, str. 92 i dalje](https://www.forumpedagoga.rs/wp-content/uploads/2018/08/Pedagogija%20broj%204%20za%202018%20pdf.pdf#page=92).

5. **Analiza udžbenika i nastavna literatura.** Rad sa PMF-a u Novom Sadu opisuje primer sa četiri činije i po dve jabuke, povezujući jednake grupe i ponovljeno sabiranje. Nastavni priručnik daje sličan primer jednakih grupa. To su ilustracije prakse, ne dokaz obaveznog rasporeda činilaca u svim važećim udžbenicima. [Temunović, *Udžbenici za II razred osnovne škole*, PMF Novi Sad](https://matematika.pmf.uns.ac.rs/wp-content/uploads/2020/12/IvanaTemunovic.pdf#page=14); [Drežgić, priručnik za matematiku u drugom razredu, str. 195 i dalje](https://osnovneskole.edukacija.rs/wp-content/uploads/2016/06/Prirucnik-mat-2-razred-drezgic.pdf#page=195).

6. **Odobreni udžbenici.** Katalozi ZUOV-a i Ministarstva potvrđuju da postoje odobreni udžbenici, ali sami katalozi ne pokazuju kako svaki od njih crta ili imenuje `7 × 8`. Ovaj paket zato ne tvrdi da postoji jedinstvena, univerzalna orijentacija u svim odobrenim knjigama. [ZUOV — baza udžbenika](https://zuov.gov.rs/baza-udzbenika-i-nastavnih-sredstava/?script=lat); [Ministarstvo prosvete — dopuna kataloga za 3. razred, 2025](https://prosveta.gov.rs/wp-content/uploads/2025/02/Izmena-i-Dopuna-kataloga-za-3.-i-7.-razred-jan-2025.pdf#page=7).

### Razlikovanje izvora od zaključka

- **Dokumentovan okvir:** program za drugi razred vezuje množenje za jednake grupe, jednake sabirke i oblik „na `m` mesta po `n` elemenata”; program takođe povezuje množenje sa deljenjem i komutativnošću.
- **Nije pronađena normativna naredba:** dostupni program ne propisuje obavezno pravilo da se `m` uvek crta kao broj horizontalnih redova, niti zabranjuje rotiranje niza.
- **Pedagoški zaključak ovog pregleda:** A čini vezu `m × n` ↔ `m` grupa po `n` vidljivijom ako se grupe nacrtaju kao redovi. To je praktična konvencija za označeni niz, a ne nova matematička činjenica.
- **Nema osnova za tvrdnju o uspešnosti:** lokalni radovi imaju ograničene uzorke i ne utvrđuju univerzalno najbolji redosled činilaca.

## Terminologija za decu uzrasta 6–10

Za objašnjenja predlaže se jezik koji imenuje značenje, a ne oslanja se samo na redni položaj činioca:

- „Imamo **četiri kutije**. U **svakoj kutiji su po šest olovaka**.”
- „Broj kutija je **broj grupa**; broj olovaka u jednoj kutiji je **broj u grupi**.”
- „U ovom crtežu je **četiri reda** i **šest kolona**. Svaki red prikazuje jednu kutiju.”

Reč `činilac` je pogodna za formalno imenovanje brojeva u zapisu. Izrazi `broj grupa` i `koliko u svakoj grupi` su jasniji kada se tumači priča. Ne treba detetu ostaviti samo „četiri puta šest” bez podatka šta se ponavlja. Pojmove `množenik` i `množilac` ne treba koristiti kao jedino objašnjenje njihove uloge; nastavni materijali i terminološke navike mogu varirati.

**Česta zabuna 1:** „četiri kutije po šest” i „šest kutija po četiri” imaju isti zbir, ali ne isti broj kutija ni isti broj olovaka u svakoj kutiji.
**Česta zabuna 2:** učenik može pomisliti da svaki red mora biti grupa. Grupa može biti nacrtana i kao kolona; zato uz crtež treba napisati šta svaki red ili kolona predstavlja.
**Česta zabuna 3:** komutativnost menja redosled činilaca i daje isti proizvod, ali ne prepravlja reči izvornog zadatka.
**Česta zabuna 4:** u deljenju „koliko grupa?” i „koliko u svakoj?” su različita pitanja i koriste različite delioce.

## Primeri i nizovi

U sledećim primerima `R × K` znači broj redova puta broj kolona. U B zapis množenja kodira prvo veličinu grupe, a zatim broj grupa; zato zapis može biti transponovan u odnosu na raspored `R × K`.

### 1. `3 × 4` i `4 × 3`

**Zadatak:** „Tri tanjira imaju po četiri kolačića. Koliko je kolačića?”

- **A:** `3 × 4`; tri grupe, po četiri; `3 × 4` raspored = 3 reda × 4 kolone; ponovljeno sabiranje `4 + 4 + 4 = 12`; rezultat `12`.
- **B:** isti kontekst zapisuje se `4 × 3`; tri grupe, po četiri; geometrijski i dalje 3 reda × 4 kolone; ponovljeno sabiranje `4 + 4 + 4 = 12`; rezultat `12`.
- **Zamena činilaca:** `4 × 3` po B znači četiri grupe po tri, odnosno `3 + 3 + 3 + 3 = 12`; po A to znači četiri grupe po tri. Ukupan broj ostaje 12, ali opis grupa se menja.
- **Jezik za učenika:** „Brojimo tri tanjira; na svakom su četiri kolačića.” Ne zaključivati broj tanjira iz same površine niza.

### 2. `7 × 8` i `8 × 7`

**Zadatak:** „Sedam redova imaju po osam tačaka. Koliko je tačaka?”

- **A:** `7 × 8`; sedam grupa po osam; 7 redova × 8 kolona; `8 + 8 + 8 + 8 + 8 + 8 + 8 = 56`; rezultat `56`.
- **B:** za isto značenje „sedam grupa po osam” zapis je `8 × 7`; sedam redova × 8 kolona; sedam osmica; rezultat `56`.
- **Ako je izraz bukvalno `7 × 8` po B:** osam grupa po sedam; 8 redova × 7 kolona; `7 + 7 + 7 + 7 + 7 + 7 + 7 + 7 = 56`.
- **Zamena:** `8 × 7` po A znači osam grupa po sedam; po B znači sedam grupa po osam. Rezultat je u oba slučaja 56, ali rečenica o grupama nije ista.
- **Jezik za učenika:** „Ovaj zapis govori koliko je redova i koliko je tačaka u svakom redu” (A), ili „koliko je tačaka u grupi i koliko ima grupa” (B). Ne nazivati ova dva opisa istim značenjem.

### 3. Četiri kutije sa po šest olovaka

**Zadatak:** „U četiri kutije ima po šest olovaka. Koliko je olovaka?”

- **A:** `4 × 6`; 4 grupe po 6; 4 reda × 6 kolona; `6 + 6 + 6 + 6 = 24`; rezultat `24`.
- **B:** `6 × 4`; 4 grupe po 6; isti 4 reda × 6 kolona; `6 + 6 + 6 + 6 = 24`; rezultat `24`.
- **Zamena:** ne mešati sa šest kutija po četiri — to je druga organizacija, iako je rezultat takođe 24.
- **Jezik za učenika:** „Kutije su četiri; šest je u svakoj. Zato sabiramo šest četiri puta.”

### 4. Šest kutija sa po četiri olovke

**Zadatak:** „U šest kutija ima po četiri olovke. Koliko je olovaka?”

- **A:** `6 × 4`; 6 grupa po 4; 6 redova × 4 kolone; `4 + 4 + 4 + 4 + 4 + 4 = 24`; rezultat `24`.
- **B:** `4 × 6`; 6 grupa po 4; isti 6 redova × 4 kolone; šest sabiraka po četiri; rezultat `24`.
- **Zamena:** zapis `4 × 6` nema jedinstveno grupno tumačenje bez izabrane konvencije; tekst zadatka i dogovorena konvencija određuju objašnjenje.
- **Jezik za učenika:** „Kutija je šest; olovaka po kutiji četiri.” Zatim obeležiti obe dimenzije crteža.

### 5. Pravougaoni niz: pet redova i tri kolone

**Zadatak:** „Na slici je pet redova sa po tri zvezdice.”

- **A:** `5 × 3`; 5 grupa po 3; 5 redova × 3 kolone; `3 + 3 + 3 + 3 + 3 = 15`; rezultat `15`.
- **B:** `3 × 5`; 5 grupa po 3; isti 5 redova × 3 kolone; pet trojki; rezultat `15`.
- **Zamena:** ako napišemo `3 × 5` bez oznake konvencije, učenik može pročitati pet grupa po tri ili tri grupe po pet. Niz sam ne govori koje smernice treba čitati kao grupe.

```text
             kolona 1   kolona 2   kolona 3
red 1           ●          ●          ●
red 2           ●          ●          ●
red 3           ●          ●          ●
red 4           ●          ●          ●
red 5           ●          ●          ●

5 redova; 3 u svakom redu; ukupno 15
```

### 6. Nepoznati činilac: koliko olovaka u svakoj kutiji?

**Zadatak:** „Četiri kutije imaju ukupno 24 olovke, raspoređene jednako. Koliko olovaka je u svakoj kutiji?”

- **A:** `4 × ? = 24`; 4 grupe, veličina nepoznata; 4 reda × 6 kolona kada se reši; `? + ? + ? + ? = 24`, pa `6 + 6 + 6 + 6 = 24`; odgovor `6`.
- **B:** `? × 4 = 24`; drugi činilac kaže da ima 4 grupe; isti 4 reda × 6 kolona; odgovor `6`.
- **Povezano deljenje:** `24 ÷ 4 = 6` — broj elemenata u svakoj od četiri jednake grupe.
- **Zamena:** ne rešavati `?` tako što se promeni broj kutija; nepoznato je veličina grupe.

### 7. Deljenje „koliko je grupa?”

**Zadatak:** „Imamo 24 olovke. U svaku kutiju stavljamo po 6. Koliko kutija napunimo?”

- **A:** `? × 6 = 24`, zato `24 ÷ 6 = 4`; 4 grupe po 6; 4 reda × 6 kolona; sabiranje `6 + 6 + 6 + 6 = 24`; odgovor `4` kutije.
- **B:** `6 × ? = 24`, zato `24 ÷ 6 = 4`; isti broj grupa i veličina; odgovor `4` kutije.
- **Zamena:** ovo pitanje traži broj grupa; nije isto što i „koliko olovaka u svakoj od četiri kutije?”.

### 8. Deljenje „koliko je u svakoj grupi?”

**Zadatak:** „24 olovke delimo podjednako u četiri kutije. Koliko ide u svaku?”

- **A:** `4 × ? = 24`, zato `24 ÷ 4 = 6`; 4 grupe po 6; 4 × 6 raspored; četiri šestice; odgovor `6` olovaka u svakoj.
- **B:** `? × 4 = 24`, zato `24 ÷ 4 = 6`; isti raspored i rezultat.
- **Zamena:** broj grupa je poznat (`4`); traži se veličina grupe (`6`). Delilac i traženi odgovor menjaju se u odnosu na prethodni primer.

## Uporedna matrica

Ocene su stručna procena ovog pregleda, ne rezultat merenja učenika. Za prve osam kriterijuma 5 označava povoljniji fit. Za **rizik zabune činilaca** 5 znači veći rizik. Za **implementacionu jednostavnost** 5 znači lakšu izmenu.

| Kriterijum | A | B | Osnov ocene |
|---|---:|---:|---|
| Usklađenost s programom | 5 | 3 | A neposredno prati primer `m` mesta sa po `n`; B ostaje matematički tačan, ali traži objašnjenje transponovanog grupisanja. |
| Usklađenost sa srpskim nastavnim jezikom | 5 | 3 | A se lako verbalizuje „četiri kutije, po šest”; B traži dosledno razdvajanje veličine grupe i broja grupa. |
| Pojmovna jasnoća | 4 | 3 | Obe su jasne ako se grupe imenuju; A vezuje prvi činilac za broj grupa. |
| Vernost tekstualnom zadatku | 5 | 3 | Kada zadatak daje broj kutija pa broj po kutiji, A čuva taj red; B zahteva zapis `6 × 4` za četiri grupe po šest. |
| Vizuelna jasnoća niza | 4 | 4 | Nizovi su transponovani i jednako čitljivi ako su redovi, kolone i grupe označeni. |
| Uvođenje komutativnosti | 4 | 4 | Obe mogu prikazati rotaciju i isti proizvod; važno je reći da se opis grupa menja. |
| Prenos na deljenje | 5 | 3 | A direktno povezuje `4 × 6` sa `24 ÷ 6 = 4` i `24 ÷ 4 = 6`. B zahteva eksplicitno uparivanje obrnutog zapisa. |
| Rizik zabune činilaca (viša ocena = veći rizik) | 2 | 4 | B uči decu da prvi činilac može biti veličina, a drugi broj grupa; bez naziva uloge lako se meša sa školskim čitanjem A. |
| Kompatibilnost sa sadašnjim autorskim sadržajem | 3 | 3 | MathVisual geometrija je A (`7` redova, `8` kolona); legacy StepEngine tekst je B. Ne postoji jedinstven trenutni sadržajni ugovor. |
| Kompatibilnost s lokalizacijom | 4 | 4 | Obe se mogu lokalizovati kada metapodaci nose grupu i veličinu; prosti tekst „prvi/drugi činilac” nije dovoljan za jezike sa drukčijim redom reči. |
| Jednostavnost implementacije u trenutnom backendu (viša ocena = lakše) | 5 | 3 | A već odgovara dimenzijama MathVisual plana i testovima 64 uređenih parova; B bi tražio transponovanje plana i novu proveru svih tekstualnih primera. |

## Predlog sadržajnih metapodataka

Sadašnji tipizovani plan nosi `Rows`, `Columns` i `Groups`, ali `Groups` se koristi za podelu redova pri parcijalnom proizvodu (npr. `[5, 2]` za sedam redova). To samo po sebi ne kodira dečju tvrdnju „sedam grupa po osam” nasuprot „osam grupa po sedam”. Ako se ugovor proširuje posle odluke, dodati semantičko polje ili enum, na primer `groupingConvention: rows_are_groups` ili eksplicitna polja `groupCount` i `itemsPerGroup`; ne zaključivati značenje samo iz orijentacije slike.

Za buduću lokalizaciju, opis treba čuvati kao strukturisane vrednosti (`factorA`, `factorB`, `groupCount`, `itemsPerGroup`, `rows`, `columns`) i pustiti prevod da ih sastavi. Ne zaključivati „broj grupa” iz prvog tokena pitanja. Trenutni prvi paket je ograničen na `sr` i ne daje osnov da se uključe drugi jezici.

Autorski koraci moraju se proveriti sa istim značenjem. Postojeći srpski `StepEngine` za tekstualno `Koliko je 7 × 8?` sabira sedam osam puta, dok MathVisual plan opisuje sedam redova sa osam elemenata. Karakterizacioni testovi čuvaju tu razliku; globalno prepisivanje objašnjenja zahteva nastavničku odluku i ne ulazi u ovo izdavanje.

## Issue #64 — status tehničkog ugovora

| Zahtev | Status | Dokaz i granica |
|---|---|---|
| 1. Opcioni, verzionisani vizuelni opis | `IMPLEMENTED_AND_PROVEN` | Nullable tipizovani `MathVisual` u odgovoru na odgovor; schema/template verzija; stari klijenti mogu ignorisati polje. |
| 2. Uređeni činioci | `IMPLEMENTED_AND_PROVEN` | Parsiranje čuva redosled, testovi proveravaju svih 64 parova 2–9. To ne rešava nastavničku semantiku grupa. |
| 3. Broj grupa i veličina grupe | `OWNER_DECISION_REQUIRED` | Redovi/kolone postoje, ali trenutni `Groups` znači delove geometrije, ne izričito semantičku ulogu grupe. Potvrditi A ili B i značenje metapodataka. |
| 4. Redovi i kolone | `IMPLEMENTED_AND_PROVEN` | Plan i odgovor nose dimenzije; proverava se njihov redosled i proizvod. Njihovo tumačenje kao grupa ostaje u tački 3. |
| 5. Nastavna strategija/konvencija | `TEACHER_APPROVAL_REQUIRED` | Ovaj paket daje savet i alternativu; ne bira konačno i ne menja legacy korake. |
| 6. Otkrivanje tek posle obračuna | `IMPLEMENTED_AND_PROVEN` | Integracioni test proverava da PRE odgovor nema vizuelni payload, a POST odgovor tek nakon poravnanja. |
| 7. Verzija izdatog pitanja | `IMPLEMENTED_AND_PROVEN` | Snapshot, potpis i response validator vezuju aid za objavljenu verziju; izmena live pitanja ne prepisuje izdato objašnjenje. |
| 8. Sesija i korisnik | `IMPLEMENTED_AND_PROVEN` | Potpis uključuje quiz sesiju i korisnika; endpoint traži sesiju vlasnika i izdano pitanje. |
| 9. Retry i replay | `IMPLEMENTED_AND_PROVEN` | Ponovljeni odgovor vraća sačuvani body; quiz idempotency testovi pokrivaju duplikat i konflikt. Prvi writer race ostaje zaseban provider rizik. |
| 10. Podržani locale | `IMPLEMENTED_AND_PROVEN` | Prvi paket prihvata samo `sr`; drugi locale ne dobija aid. To nije odobrenje za prevod sadržaja. |
| 11. Aritmetika i geometrija | `IMPLEMENTED_AND_PROVEN` | MathVisual v1 je MC množenje proizvoda za činioce 2–9 i ograničene `directArray`/`splitFive` šablone; ne podržava otvoreni odgovor, deljenje ili slobodne ilustracije. |
| 12. Legacy fallback | `IMPLEMENTED_AND_PROVEN` | Bez odobrenog snapshot-a nema aid; obični tekstualni koraci nastavljaju svoju legacy putanju. |
| 13. Klasični quiz | `IMPLEMENTED_NOT_FULLY_PROVEN` | Online quiz answer endpoint može vratiti aid; to ne potvrđuje svaki klijentski ekran ili svaki quiz mod. |
| 14. Adaptive Practice | `UNSUPPORTED` | Practice DTO/issuer ne proizvodi MathVisual v1. |
| 15. Daily Run | `UNSUPPORTED` | Nema potvrđene MathVisual izdavačke putanje za Daily Run. |
| 16. Offline granice | `IMPLEMENTED_AND_PROVEN` | Novi bundle isključuje mapirane pack podteme; već preuzeti klijentski cache ne može se opozvati serverom. Offline replay ne izdaje MathVisual. |
| 17. Odobravanje i poreklo | `IMPLEMENTED_NOT_FULLY_PROVEN` | Publish traži tačan server-config hash, designated subtopic i validan snapshot. Podrazumevani hash i podteme su prazni; nema produkcionog inventara ni nastavničkog odobrenja. |
| 18. Objašnjenja po distraktoru | `UNSUPPORTED` | Odgovor vraća autorizovane korake, ne posebnu dijagnozu za svaki pogrešan izbor. |
| 19. Isključeno po podrazumevanim podešavanjima | `IMPLEMENTED_AND_PROVEN` | Bez `MathVisual:Enabled` vrednost je `false`; podrazumevani approval hash/subtopic skupovi su prazni. Test sa praznim IConfiguration i policy ne izdaje aid. |
| 20. Povlačenje/aktivacija | `OWNER_DECISION_REQUIRED` | Vlasnik nije odobrio produkcionu aktivaciju. Uslovi budućeg uključenja, operator, key rotation i provera starih objavljenih redova/prevoda moraju se zasebno odobriti. |

## Potrebne odluke

1. Nastavnik potvrđuje da li u čitanju grupnih zadataka A znači „prvi činilac = broj grupa, drugi = elemenata u grupi”, ili se bira B.
2. Nastavnik potvrđuje kako da se imenuje niz kada se rotira: da li su redovi uvek grupe, ili grupe mogu biti kolone uz eksplicitnu oznaku.
3. Nastavnik potvrđuje da li se prihvataju obe komutativne jednačine u tekstualnim zadacima kada je priča fiksirala broj grupa i veličinu grupe.
4. Nastavnik potvrđuje da li set prvih lekcija uključuje i podelu na jednake grupe i merenje „koliko grupa po šest staje u 24”.
5. Vlasnik potvrđuje trajni tehnički ugovor i metapodatke nakon nastavničkog odgovora.
6. Produkciona aktivacija zahteva zasebnu eksplicitnu dozvolu vlasnika i nezavisno odobrenje svakog sadržajnog hasha; ova narudžbina je ne daje.

**Odluka koja se traži:** za prvi srpski vizuelni primer, odobriti A kao konvenciju prikaza ili tražiti B, i potvrditi da redovi mogu biti rotirani samo kada su „grupa” i „elementi u grupi” eksplicitno obeleženi. Issue #64 treba ostati otvoren do ove odluke i zasebnog nastavničkog pregleda sadržaja.
