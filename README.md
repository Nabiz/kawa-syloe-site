# Kawa Syloe — PoC

Statyczny frontend w Angularze. Działa na komputerze i telefonie, a po podłączeniu
projektu Supabase komunikuje się bezpośrednio z jego API. Nie ma osobnej aplikacji
backendowej, .NET ani własnego serwera.

Repozytorium służy do publikowania frontendu na GitHub Pages. Schemat bazy
`supabase/schema.sql` i pliki `supabase/migrations/*.sql` są wersjonowane w Gicie.
Zawierają strukturę i logikę bazy, bez danych użytkowników i sekretów.
Lokalne `public/config.json`, `supabase/create-admin.sql` oraz pozostała zawartość
`supabase/` (np. kopie bazy) pozostają ignorowane. Nie wpisuj haseł, kluczy ani
rzeczywistych danych użytkowników do wersjonowanych skryptów SQL.

## Uruchomienie

Wymagany Node.js zgodny z Angularem 22, np. 24.15 lub nowszy z linii 24.

```sh
npm ci
npm start
```

Otwórz adres wyświetlony przez Angular CLI, zwykle http://127.0.0.1:4200.

Aplikacja wymaga połączenia z Supabase. Przed uruchomieniem uzupełnij lokalny
`public/config.json` zgodnie z instrukcją poniżej. Brak konfiguracji wyświetla błąd.

## Co można sprawdzić

- Logowanie imieniem, nazwiskiem i hasłem, bez maila, telefonu i osobnego loginu.
- Samodzielna rejestracja po podaniu wspólnego hasła od admina.
- Dwa najbliższe niezakończone spotkania z widoczną datą, godziną i statusem „W trakcie”.
- Zamawianie jako gość: samo imię, jedno spotkanie, sesja 12 godzin, maksymalnie 10 gości.
- Wybór napoju z menu ustalonego przez admina i trwałe potwierdzenie zapisu.
- Wybór „Inna (daj znać po spotkaniu)” bez zamawiania z wyprzedzeniem.
- Zapis, zmiana i anulowanie własnego zamówienia.
- Zamknięcie zamówień 4 godziny po rozpoczęciu spotkania.
- Panel admina: liczba odpowiedzi oraz liczba wyborów każdej pozycji z formularza.
- Oddzielne widoki admina: Spotkania, Nowe spotkanie i Użytkownicy.
- Konta tworzą sami uczestnicy; admin ustawia nowe hasło w zakładce „Reset hasła”.
- Po resecie hasła wcześniejsze sesje tej osoby przestają działać.

## Podłączenie Supabase

1. Utwórz nowy projekt w Supabase. Wybierz region odpowiedni dla użytkowników.
2. W **SQL Editor** uruchom zawartość `supabase/schema.sql`. Skrypt jest przeznaczony
   do jednorazowego uruchomienia w nowym projekcie; wykonuje się w transakcji.
3. Jeśli masz lokalny `supabase/create-admin.sql`, wklej go w edytorze Supabase i zastąp trzy wartości
   zastępcze własnym imieniem, nazwiskiem i hasłem, a następnie uruchom skrypt.
   Skrypt tworzenia pierwszego admina nie jest publikowany w repozytorium;
   na nowym projekcie przygotuj go osobno w SQL Editor. Nie zapisuj prawdziwego
   hasła w wersjonowanych plikach.
4. Odszukaj **Project URL** i **Publishable key** w ustawieniach projektu.
   Starszy publiczny klucz **anon** też jest obsługiwany.
5. Skopiuj `public/config.example.json` do `public/config.json` i uzupełnij wartości:

```json
{
  "supabaseUrl": "https://TWOJ-PROJEKT.supabase.co",
  "supabasePublicKey": "sb_publishable_TUTAJ_PUBLICZNY_KLUCZ"
}
```

6. Odśwież aplikację, zaloguj się na konto admina i dodaj spotkanie.
   Uczestnicy tworzą konta przez formularz rejestracji na zaproszenie.

`public/config.json` jest pomijany przez Git. W repozytorium zostaje wyłącznie pusty
wzór `public/config.example.json`. Konfiguracja Supabase jest wymagana.

Publiczny klucz będzie dostępny w opublikowanej statycznej stronie; `.gitignore`
chroni przed zapisaniem go w repozytorium, nie ukrywa go w przeglądarce.
**Nie używaj klucza secret ani
service_role.** Dostęp do danych ograniczają funkcje SQL i uprawnienia w bazie.

### Rejestracja na zaproszenie — aktualizacja istniejącego projektu

1. W panelu projektu Supabase otwórz **Vault**. Jeśli rozszerzenie nie jest włączone,
   w SQL Editor uruchom `create extension if not exists supabase_vault with schema vault;`.
2. W Vault dodaj sekret o nazwie **`coffee_registration_password`**. Jego wartością
   jest wybrane przez Ciebie wspólne hasło, które przekażesz znajomym. Użyj długiego,
   trudnego do zgadnięcia hasła; maksymalna długość to 1024 bajty.
   Wpisz je w interfejsie Vault, bez zapisywania w plikach projektu.
3. W SQL Editor uruchom zawartość
   **`supabase/migrations/20261021_registration.sql`**. Migrację można uruchomić
   ponownie. Zachowuje istniejących użytkowników, spotkania i zamówienia.
   **Na istniejącej bazie nie uruchamiaj ponownie `schema.sql`.** Nowy projekt
   wymaga najpierw `schema.sql`, a następnie tej migracji.
4. Opublikuj frontend zwykłym pushem do `main`. **Nie dodawaj hasła rejestracji do
   sekretów GitHub Actions, `public/config.json` ani environment.ts.** Hasło jest
   sprawdzane w Supabase, więc konfiguracja workflow pozostaje bez zmian.

Na ekranie logowania wybierz „Nie masz konta? Zarejestruj się”. Poprawne hasło
rejestracji odsłania formularz imienia, nazwiska i własnego hasła do konta.
Po utworzeniu konta użytkownik wraca do logowania z uzupełnionym imieniem i nazwiskiem.
Nowe konto ma uprawnienia zwykłego uczestnika. Para imię + nazwisko jest unikalna
także między kontami utworzonymi przez admina i samodzielnie. Wielkość liter oraz
spacje na początku i końcu są pomijane. Indeks unikalny chroni również przed
równoczesnymi próbami utworzenia tej samej osoby.

Baza sprawdza wspólne hasło zarówno przy otwieraniu formularza, jak i przy każdym
wywołaniu `coffee_register`. Wpisane hasło pozostaje tylko w pamięci bieżącego
formularza, nigdy w localStorage. API nie udostępnia sekretu ani jego hasha.
Zmiana wartości sekretu w Vault działa od razu, także dla już otwartych formularzy,
bez przebudowy strony. Usunięcie sekretu lub wyczyszczenie jego wartości zamyka
samodzielną rejestrację. Logowanie i tworzenie kont przez admina nadal działają.

Wspólne hasło ogranicza rejestrację do osób, które je znają. Osoba posiadająca
hasło nadal może tworzyć wiele różnych kont; nie jest to limit liczby rejestracji
ani zabezpieczenie przed przeciążaniem publicznego API.

Dokumentacja Vault: https://supabase.com/docs/guides/database/vault.

### Katalog napojów i menu spotkania — aktualizacja bazy

W SQL Editor Supabase uruchom plik
**`supabase/migrations/20261021_coffee_types.sql`**, przed opublikowaniem nowego
frontendu. Na nowej bazie najpierw uruchom `schema.sql`; migracja rejestracji jest
niezależna i również pozostaje potrzebna do rejestracji użytkowników.
Nie uruchamiaj ponownie `schema.sql` na istniejącej bazie.

Migracja dodaje katalog `coffee_types` z czterema pozycjami:
**Czarna**, **Biała**, **Herbata Zimowa**, **Inna (daj znać po spotkaniu)**.
Admin zaznacza dostępne napoje podczas tworzenia spotkania. Uczestnik widzi tylko
menu tego spotkania. Baza weryfikuje dostępność także przy bezpośrednim wywołaniu API.
Opcja „Inna (daj znać po spotkaniu)” jest zawsze dostępna. Oznacza, że uczestnik
nie zamawia z wyprzedzeniem jednej z pozostałych pozycji formularza.
Admin może odznaczyć wszystkie pozostałe pozycje i zostawić tylko opcję „Inna…”.

Zapis „Inna…” jest jednym wierszem w `coffee_orders`. Historyczna flaga
`attendance_only = true` określa automatyczną dostępność tej opcji w menu.
Statystyki pokazują liczbę odpowiedzi oraz wybory poszczególnych pozycji, w tym „Inna…”.
Zmiana wyboru nadpisuje ten sam zapis, anulowanie usuwa zapis i zmniejsza liczbę odpowiedzi.
Zmiany są możliwe do 4 godzin po rozpoczęciu spotkania (po migracji `20261102_guests.sql`).

Dotychczasowe spotkania i zamówienia są zachowane z oryginalnymi nazwami napojów.
Historyczne rodzaje są nieaktywne dla nowych menu, ale nadal widoczne przy
wcześniejszych zamówieniach. Stare spotkania otrzymują cztery nowe opcje oraz typy
wcześniej na nich zamówione. Ponowne uruchomienie migracji nie rozszerza menu nowych
spotkań. Katalog i powiązania są udostępniane przez `coffee_state`, bez nowych
requestów do API przy wyświetlaniu menu.

Migracje są wersjonowane w Gicie. Wykonaj je w SQL Editor — GitHub Actions
publikuje tylko frontend i nie aktualizuje automatycznie produkcyjnej bazy.

### Gorąca Czekolada i Kawa Mrożona — aktualizacja katalogu

W SQL Editor Supabase uruchom **`supabase/migrations/20261210_more_drinks.sql`**.
Wymaga migracji `20261021_coffee_types.sql`. Dopisuje do katalogu **Gorącą Czekoladę**
i **Kawę Mrożoną**, które admin może wybrać podczas tworzenia nowych spotkań.
Nie zmienia menu już utworzonych spotkań ani dotychczasowych zamówień.
Można ją powtórzyć bez tworzenia duplikatów. Nie uruchamiaj ponownie `schema.sql`.

Interfejs używa na stałe motywu kawowego, bez przełącznika palety.

### Uproszczony interfejs i długie sesje — aktualizacja przed pilotażem

W SQL Editor uruchom plik **`supabase/migrations/20261022_long_sessions.sql`**.
Wymaga istniejącego `schema.sql`; nie uruchamiaj ponownie skryptu bazowego.
Migracje katalogu napojów i rejestracji pozostają potrzebne do tych funkcji.
Schemat i migracje są wersjonowane, konfiguracja i dane produkcyjne pozostają poza Gitem.

Sesja uczestnika jest ważna **180 dni od zalogowania**, admina **7 dni**.
Nie jest automatycznie odnawiana przy odczytywaniu danych. Migracja jednorazowo
wydłuża ważne sesje uczestników do 180 dni od ich pierwotnego utworzenia, nie
przywraca wygasłych sesji i nie wydłuża ich ponownie przy powtórnym wykonaniu.
Wylogowanie i reset hasła nadal usuwają sesje w bazie. Wyczyszczenie danych
przeglądarki wymaga ponownego logowania.

Uczestnik i admin widzą tylko dwa najbliższe niezakończone spotkania, oznaczone jako
„Najbliższe spotkanie” i „Kolejne spotkanie”. Domyślnie wybrane jest najbliższe.
Przy jednym spotkaniu data i menu wyświetlają się bez dodatkowego wyboru.
Od rozpoczęcia spotkanie ma status „W trakcie”. Znika po 4 godzinach, a jego miejsce
zajmuje następny termin. Status jest obliczany z daty i godziny; nie wymaga zadania cyklicznego.
Podział aktualizuje się co 30 sekund, bez dodatkowych requestów do API.
Widok archiwum jest usunięty; wcześniejsze spotkania i zapisy pozostają w bazie.
Nowe terminy można tworzyć z dowolnym wyprzedzeniem, ale pojawią się w widoku
dopiero wtedy, gdy będą jednym z dwóch najbliższych spotkań.

Potwierdzony wybór pozostaje przy przycisku zapisu, a niezapisana zmiana ma osobne
oznaczenie. Powiadomienia są przypięte do ekranu. Sukces znika po 7 sekundach,
błędy pozostają do zamknięcia lub nowej akcji. Zamknięcie powiadomienia nie usuwa
błędu przy formularzu. Po błędzie zapisu wybór zostaje na ekranie. Jeżeli zapis
się powiedzie, a odczyt zawiedzie, potwierdzenie zostaje zachowane, a ponowienie
odświeża tylko dane. Tworzenie kont i spotkań nie jest automatycznie ponawiane.

Konta tworzą sami uczestnicy. Formularz resetu hasła jest dostępny w zakładce „Reset hasła”.
Dotychczasowe funkcje w bazie zachowały kontrolę uprawnień. Framework, system
logowania i hosting pozostały bez zmian.

### Zamówienia gości i czterogodzinne spotkania — aktualizacja bazy

Przed publikacją frontendu uruchom w SQL Editor Supabase plik
**`supabase/migrations/20261102_guests.sql`**. Wymaga `schema.sql` i migracji
`20261021_coffee_types.sql`. Na istniejącej bazie nie uruchamiaj ponownie `schema.sql`.
Migracja zachowuje wcześniejsze konta, sesje, spotkania i zamówienia. Można ją powtórzyć.
Skrypt jest wersjonowany; GitHub Actions nie wykonuje go na produkcyjnej bazie.

Na ekranie logowania „Zamów jako gość” otwiera pytanie „Jak mamy Cię zawołać?”.
Po wpisaniu imienia gość widzi tylko najbliższe niezakończone spotkanie, i tylko
w dniu jego rozpoczęcia według Europe/Warsaw. Nie wybiera dalszych dat.
Imiona gości mogą się powtarzać. Menu, termin i limit są sprawdzane również w bazie.

Samo otwarcie formularza nie tworzy danych w bazie. Pierwszy zapis tworzy jeden
wiersz `coffee_private.guests` zawierający imię, powiązanie ze spotkaniem, wybór,
digest tokenu oraz termin ważności sesji: 12 godzin od zapisu. Token jest losowany
przez Web Crypto i zapamiętywany lokalnie przed wysłaniem zapisu. Ponowienie po
zerwanym połączeniu używa tego samego tokenu i nie zajmuje kolejnego slotu.
Token nie trafia do linku ani QR. Odpowiedź API nigdy nie ujawnia jego digestu.

Każde spotkanie ma 10 slotów gości. Pierwszy zapis blokuje wiersz spotkania na czas
sprawdzenia i zajęcia slotu. Ograniczenie `(meeting_id, slot)` oraz zakres slotów 1–10
chronią limit także przy równoczesnych żądaniach. Anulowanie ustawia wybór na `null`,
nie usuwa gościa. Wyjście i wygaśnięcie sesji też nie zwalniają slotu. Komunikat po
wyczerpaniu limitu brzmi dokładnie „Osiągnięto limit zamówień gości”.

W tej samej przeglądarce gość może wrócić do zapisu, zmienić wybór lub go anulować.
Sesja nie przedłuża się przy zmianach ani odświeżaniu. Zakończenie spotkania blokuje
zmiany, ale nie usuwa zamówienia. Po wygaśnięciu sesji dostęp do edycji znika;
zamówienie pozostaje w bazie. Wyczyszczenie danych przeglądarki oznacza utratę dostępu.
Admin widzi aktywne zamówienia gości we wspólnej tabeli z oznaczeniem „(gość)”
i w tych samych podsumowaniach wyborów. Nie ma dodatkowej obsługi slotów przez admina.

RPC gości: `coffee_guest_menu`, `coffee_guest_state`, `coffee_guest_save_order`,
`coffee_guest_delete_order`, `coffee_guest_logout`. Dostęp do tabel i pomocniczych
funkcji schematu `coffee_private` jest zablokowany dla publicznych ról.

### Reset hasła

Admin może ustawić nowe hasło innemu użytkownikowi w zakładce **Reset hasła**.
Wybiera istniejące konto i wpisuje dwukrotnie nowe hasło (minimum 8 znaków,
maksymalnie 72 bajty UTF-8). Wykorzystuje to istniejącą funkcję `coffee_reset_password`,
bez nowej migracji. Konto i zamówienia pozostają zachowane, poprzednie sesje tej
osoby oraz blokada nieudanych logowań są usuwane. Nowe hasło nie jest zapisywane
w localStorage. Własnego konta admina nie ma na liście resetowania haseł.

### Nadawanie uprawnień admina

Przed publikacją frontendu uruchom w SQL Editor Supabase migrację
`supabase/migrations/20261114_grant_admin.sql`. Dodaje funkcję `coffee_grant_admin`,
bez zmiany tabel ani danych podczas instalacji. Można ją uruchomić ponownie.
Skrypt jest wersjonowany i nie jest automatycznie wykonywany na produkcyjnej bazie.

W panelu admina wybierz **Użytkownicy**, wskaż istniejące konto i potwierdź nadanie
uprawnień. Funkcja sprawdza w bazie, czy bieżąca sesja należy do admina. Używa
istniejącego pola `is_admin` i kończy dotychczasowe sesje tylko awansowanej osoby,
która musi zalogować się ponownie. Konta i zamówienia pozostają zachowane.

### Tabele i API

Tabele biznesowe, widoczne w Table Editor:

- `coffee_users`: imię, nazwisko, hash hasła, oznaczenie admina. Para imię + nazwisko
  jest unikalna bez rozróżniania wielkości liter i skrajnych spacji.
- `coffee_meetings`: nazwa, data i godzina rozpoczęcia.
- `coffee_orders`: wybór z formularza oraz relacje do użytkownika i spotkania.
- `coffee_types`: katalog napojów i oznaczenie automatycznie dostępnej opcji „Inna…”.
- `coffee_meeting_types`: menu wybrane dla danego spotkania.

Prywatny schemat `coffee_private` zawiera sesje kont i rekordy gości.
Hasła w Supabase są hashowane przez pgcrypto (bcrypt, koszt 10). Hash hasła nie
opuszcza bazy. Token konta jest ważny 180 dni dla uczestnika i 7 dni dla admina;
baza przechowuje jego digest.
Po 5 nieudanych próbach konto jest blokowane na 15 minut. Admin może zresetować hasło
i blokadę. PoC nie implementuje globalnego ograniczania liczby wywołań API.

Frontend wywołuje przez `/rest/v1/rpc/` tylko funkcje `coffee_*`, np.
`coffee_login`, `coffee_state`, `coffee_save_order`. Bezpośredni dostęp do tabel
dla publicznych ról jest zablokowany. Id użytkownika dla zamówienia wynika z sesji,
nie z wartości wybranej w przeglądarce. Admin jest sprawdzany w bazie.

Daty spotkań mają strefę **Europe/Warsaw**, również gdy admin jest za granicą.
Jedna osoba ma jedno zamówienie na spotkanie; kolejny zapis aktualizuje jego wybór.
Upoważnienia nie są częścią pierwszego PoC.

Panel Supabase: **Table Editor → public** pozwala przeglądać dane. Nie jest to panel
udostępniany uczestnikom. Właściciel projektu może również nadać nowe hasło adminowi
przez SQL Editor, używając `extensions.crypt` i `extensions.gen_salt`, oraz usunąć
jego sesje z `coffee_private.sessions`.

## GitHub Pages

```sh
npm run build:pages
```

Gotowa strona znajduje się w `dist/kawa-syloe/browser`. Można opublikować ten folder
na GitHub Pages pod adresem **https://kawacss.pl/**. `angular.json` oraz skrypt
`build:pages` ustawiają bazową ścieżkę `/`, zgodną z `<base href="/">` w `src/index.html`.
Skrypty, style, ikona i `config.json` są pobierane z katalogu głównego domeny.

Workflow `.github/workflows/pages.yml` publikuje stronę po każdym pushu do `main`.
Można go też uruchomić ręcznie:

1. W ustawieniach repozytorium wybierz **Pages → Source → GitHub Actions**.
2. W **Secrets and variables → Actions → Repository secrets** dodaj `SUPABASE_URL`
   oraz `SUPABASE_PUBLISHABLE_KEY`, jeśli chcesz podłączyć prawdziwą bazę.
3. W **Actions → GitHub Pages → Run workflow** uruchom publikację.

Workflow uruchamia testy, tworzy `public/config.json` z powyższych ustawień na czas
budowania, buduje Angulara i publikuje wynik. Brak któregoś ustawienia zatrzymuje
publikację z czytelnym błędem. Lokalny `public/config.json` pozostaje poza repozytorium.
Aplikacja nie korzysta z tras URL, więc odświeżenie strony nie wymaga przekierowań SPA.
Zakładki zmieniają widok komponentu, pozostawiając adres `/`. Nie istnieją osobne
trasy takie jak `/spotkania`, dlatego nie dodajemy kopii `index.html` jako `404.html`.
Jeśli w przyszłości pojawi się Angular Router, sposób publikacji tras trzeba dobrać
do statycznego hostingu GitHub Pages.

Domena jest już ustawiona w **Settings → Pages → Custom domain**. Workflow zachowuje
to ustawienie. Przy publikacji przez własny workflow Actions plik `CNAME` nie jest
wymagany: [dokumentacja GitHub Pages](https://docs.github.com/en/pages/configuring-a-custom-domain-for-your-github-pages-site/managing-a-custom-domain-for-your-github-pages-site).
Konfiguracja DNS i poczty OVHcloud oraz ustawienia certyfikatu HTTPS nie są częścią buildu.
Po przejściu na nową domenę potrzebne jest ponowne logowanie — localStorage sesji
jest przypisany do domeny, na której użytkownik się zalogował.

## Sprawdzenie

```sh
npm test
npm run build:pages
```

Testy wykonują właściwy skrypt SQL na lokalnym PostgreSQL w WebAssembly (PGlite)
oraz sprawdzają wybór spotkań, stan interfejsu, konfigurację API i przeliczanie czasu. Nie wymagają konta Supabase ani
działającego serwera. Test rejestracji wykonuje migrację SQL i sprawdza uprawnienia,
unikalność, wymaganie wspólnego hasła i jego zmianę. Interfejs SQL Vault jest w nim
odwzorowany lokalnie, bez rozszerzenia szyfrującego Supabase. Testy nie zastępują
sprawdzenia integracji z API prawdziwego projektu. Wersjonowane skrypty SQL pozwalają
uruchamiać testy bazy również w GitHub Actions. Testy nie potrzebują lokalnego
`supabase/create-admin.sql`, połączenia z produkcyjną bazą ani jej danych.

## Gdzie szukać kodu

- `src/app/app.ts` i `app.html`: ekrany, formularze i stan interfejsu.
- `src/app/coffee.service.ts`: konfiguracja Supabase i wywołania API.
- `src/app/meetings.ts`: wybór dwóch najbliższych przyszłych spotkań.
- `src/app/models.ts`: modele danych; katalog kaw pochodzi z Supabase.
- `src/styles.css`: responsywny wygląd.
- `supabase/schema.sql`: tabele, uprawnienia i funkcje API.
- `supabase/migrations/20261021_registration.sql`: rejestracja i weryfikacja sekretu Vault.

Frontend ma jeden główny komponent standalone, zwykłe formularze `ngModel` i sygnały
Angulara. Nie ma dodatkowej biblioteki UI, routera ani osobnego systemu zarządzania stanem.
