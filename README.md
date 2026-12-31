# Pasjans dla Sensus

Oryginalny Klondike (dobieranie po jednej karcie), przygotowany dla Volvo Sensus / IHU 3.2 (WinCE 7, ARM, Qt Quick 2.0). Siedem kolumn, cztery bazy, przeciąganie kart albo wybór i dotknięcie celu, podpowiedzi, cofanie, automatyczny ruch do bazy, licznik ruchów i czasu, pauza, opcjonalne zapisywanie rozdania w Qt LocalStorage. Bez zewnętrznych grafik i bez połączenia z internetem podczas gry.

## Pełny ekran
Przycisk „Pełny ekran” wysyła żądanie maksymalizacji kafelka do HMI (gdy dostępne). Widok skaluje się do przyznanego przez QtArbiter obszaru, zachowując paski systemowe; docelowo 748 × 840. Nie tworzy niezależnego okna na całym wyświetlaczu ani nie zmienia firmware.

## Uruchomienie na PC
W PowerShell, w katalogu development:
```powershell
python -m venv .venv
.\.venv\Scripts\python.exe -m pip install PySide6-Essentials
.\.venv\Scripts\python.exe tools/build.py
.\.venv\Scripts\python.exe tools/preview.py
```
Skróty: Spacja – dobierz, U – cofnij, H – podpowiedź, P – pauza. Podgląd Desktop.qml nie jest dołączany do paczki IHU.

## Budowa paczki testowej
Wymagania: Python 3.9+, Node.js, OpenIHU SDK; w tym samym katalogu:
```powershell
.\.venv\Scripts\python.exe -m pip install ziglang==0.15.2
.\.venv\Scripts\python.exe -u tools/build_package.py --version 0.1.0-test --sdk C:/Users/PC/OpenIHU/sdk
```
Wynik: development/build/0x000000F6-0.1.0-test.zip, spappstore.preview.json. Generator sprawdza silnik i format PE, nie instaluje ani nie publikuje paczki. Numery 0x000000F6 / 49008402AA to kandydaci, nie przydzielone identyfikatory (development/docs/ID_CHECK.md). Nie nadpisuj pakietu poprzedniej wersji.

## Status bezpieczeństwa i walidacja
SensusPanel.qml wymaga potwierdzonego, świeżego stanu postoju oraz zezwolenia na grę. Nie ma zweryfikowanego providera dla IHU; w samochodzie gra pozostaje zablokowana. Nie należy instalować przed walidacją identyfikatorów, integracji i zabezpieczenia. Brak testu na fizycznym IHU. Repozytorium zawiera kod źródłowy, nie gotowy pojazdowy release; katalog Homebrew jest niedostępny do odkrywania i pusty. Wyniki testów: development/docs/VALIDATION.txt.

## Licencje
Kod hosta korzysta z OpenIHU i przykładu aaayd; zachowano informacje o licencjach w development/licenses. Projekt niezależny od Volvo.
