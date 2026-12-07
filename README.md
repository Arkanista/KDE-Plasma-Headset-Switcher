# Przełącznik słuchawek USB (`com.arkanis.headsetswitcher`)

Element interfejsu dla pulpitu **KDE Plasma 6**, który pozwala jednym kliknięciem przełączyć jednocześnie **wyjście dźwięku (słuchawki)** oraz **wejście (mikrofon)** na wybrany zestaw słuchawkowy USB.

## Funkcje

- Automatyczne wykrywanie zestawów słuchawkowych USB i parowanie ich wyjścia audio oraz mikrofonu (przez natywne API `org.kde.plasma.private.volume` / PipeWire).
- Jedno kliknięcie ustawia zarówno domyślne wyjście audio, jak i domyślny mikrofon dla wybranego zestawu.
- Przenoszenie aktywnych strumieni audio z urządzeń fizycznych na nowo wybrany zestaw (z automatycznym pominięciem urządzeń wirtualnych, takich jak EasyEffects).
- Podgląd poziomu głośności i stanu wyciszenia oraz szybkie przyciski wyciszania słuchawek i mikrofonu.
- Wykrywanie niespójności (gdy wyjście i mikrofon są ustawione na różne urządzenia).
- Obsługa nawigacji klawiaturą (`Tab`, `Enter`, `Spacja`) oraz czytników ekranu.
- Konfiguracja: filtrowanie urządzeń USB, ukrywanie wybranych urządzeń oraz ustawianie własnych nazw zestawów.

## Wymagania

- **KDE Plasma 6** (z narzędziem `kpackagetool6`)
- **PipeWire** lub **PulseAudio** wraz z modułem audio Plasmy (`plasma-pa` / `org.kde.plasma.private.volume`)
- `git`

## Instalacja

```bash
git clone https://github.com/Arkanista/plasma-headset-switcher.git
cd plasma-headset-switcher
./install.sh
```

## Aktualizacja

```bash
git pull
./install.sh
```

> **Wskazówka:** jeśli element interfejsu jest już umieszczony na pulpicie lub panelu, po aktualizacji usuń go i dodaj ponownie albo przeładuj powłokę Plasmy (`systemctl --user restart plasma-plasmashell`), aby wczytać nową wersję z dysku.

## Odinstalowanie

```bash
./install.sh --uninstall
```

## Dodanie na pulpit KDE Plasma

1. Kliknij prawym przyciskiem myszy na pulpicie i wybierz **Dodaj lub zarządzaj elementami interfejsu…** (lub **Dodaj elementy interfejsu…**).
2. Wyszukaj **Przełącznik słuchawek USB**.
3. Przeciągnij element interfejsu na pulpit (możesz go również umieścić na panelu).

## Konfiguracja

Kliknij prawym przyciskiem myszy na elemencie interfejsu i wybierz **Konfiguruj Przełącznik słuchawek USB…**, aby:
- włączyć lub wyłączyć filtrowanie wyłącznie urządzeń USB,
- włączyć lub wyłączyć wymóg posiadania zarówno słuchawek, jak i mikrofonu,
- kontrolować przenoszenie aktywnych strumieni audio,
- ukryć wybrane urządzenia lub nadać im własne nazwy.

## Podgląd w osobnym oknie

```bash
plasmawindowed com.arkanis.headsetswitcher
```

## Licencja

Projekt udostępniony na licencji [GPL-3.0-or-later](LICENSE).
