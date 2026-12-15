# FairfaxWorks native Android apps

Esta pasta contém dois projetos Flutter separados:

- `loginoblast`: contas de teste, perfil e abertura do Pixelblast por deep link.
- `pixelblast`: arena em tela cheia, Vex, cinco zumbis, HUD, vida, tiro e joysticks móveis.

O build não depende do PWA. O workflow `.github/workflows/build-native-apks.yml` cria a parte Android, compila os dois APKs em modo release e publica os arquivos como artefato do GitHub Actions.

Para compilar localmente, instale Flutter e Android SDK e execute `flutter pub get` e `flutter build apk --release` dentro de cada pasta. O APK fica em `build/app/outputs/flutter-apk/app-release.apk`.
