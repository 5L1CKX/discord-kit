# Сторонние компоненты

Код этого репозитория (`launch.bat`, `dns_picker.ps1`, списки в `lists/`)
распространяется под лицензией MIT — см. [LICENSE](LICENSE).

В сборку входят сторонние компоненты со своими лицензиями. Ниже — их
происхождение и условия. Лицензии этих компонентов сохраняются в исходном виде.

## bin/winws.exe, bin/*.bin

Часть проекта **zapret** (движок обхода DPI).

- Источник: https://github.com/bol-van/zapret
- Лицензия: **MIT**, Copyright (c) 2016-2024 bol-van
- Текст: https://github.com/bol-van/zapret/blob/master/docs/LICENSE.txt

## bin/WinDivert.dll, bin/WinDivert64.sys

Библиотека перехвата пакетов **WinDivert**.

- Источник: https://github.com/basil00/WinDivert (reqrypt.org)
- Лицензия: **двойная — LGPLv3 / GPLv2** (на выбор пользователя)
- Полный текст: [WinDivert-LICENSE.txt](WinDivert-LICENSE.txt)

## bin/cygwin1.dll

Runtime-библиотека **Cygwin**.

- Источник: https://cygwin.com/
- Лицензия: **GPLv3+** с исключением для линковки (Cygwin exception),
  которое разрешает распространение вместе с программами под совместимыми
  открытыми лицензиями. Весь код данного репозитория открыт под MIT, поэтому
  условие исключения выполняется.
- Подробнее: https://cygwin.com/licensing.html

## Стратегии обхода и структура launcher'а

Набор стратегий (ALT1–ALT12) и общая идея селектора вдохновлены проектом
**Flowseal/zapret-discord-youtube**.

- Источник: https://github.com/Flowseal/zapret-discord-youtube
- Лицензия: **MIT**
