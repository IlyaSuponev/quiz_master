# QuizMaster

Flutter-приложение для создания и проведения командных викторин. Поддерживаемые desktop-платформы: Linux x64 и Windows x64; сборки macOS отключены.

## CI и установочные файлы

GitHub Actions разделён на две проверки:

- Push в ветку или pull request: запускаются анализатор и тесты, затем проверяются Linux- и Windows-сборки. Установочные файлы не создаются.
- Push тега вида `v1.2.3`: запускаются тесты, собираются Windows-установщик `QuizMaster-Setup-x64.exe` и Debian-пакет `.deb` для amd64; оба файла публикуются как GitHub Release.

Для генерации Windows-иконки используется `flutter_launcher_icons`; workflow запускает генератор перед Windows-сборкой.

## Метаданные и иконки

- Версия: `version` в `pubspec.yaml`.
- Имя и контакт сопровождающего Linux-пакета: `Maintainer` в `packaging/linux/control`.
- Издатель и версия Windows-установщика: секция `[Setup]` в `packaging/windows/QuizMaster.iss`.
- Linux application ID: `APPLICATION_ID` в `linux/CMakeLists.txt` (сейчас задан как `com.github.ilyasuponev.quizmaster`, исходя из GitHub-репозитория).
- Контакт издателя сейчас указан как Ilia Suponev / `suponeff.i@gmail.com`; перед публикацией стоит подтвердить имя и email.
- Исходная иконка: `assets/icon.png` (512×512 PNG). Она используется для Linux-пакета напрямую и преобразуется в Windows ICO.
- Windows ICO генерируется в `windows/runner/resources/app_icon.ico` конфигурацией `flutter_launcher_icons` в `pubspec.yaml`; эту иконку также использует Inno Setup.

Для выпуска unsigned-сборок секреты не требуются. Подпись Windows-установщика сертификатом издателя настраивается отдельно и требует сертификат code signing и пароль к нему в GitHub Actions Secrets.
