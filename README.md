# EKEKO

Marketplace boliviano de emprendedores — descubre negocios locales, explora
catálogos y contacta directamente por WhatsApp. Construido con Flutter.

## Estado del proyecto

Prototipo funcional con datos de prueba (`lib/data/mock_data.dart`): no hay
backend todavía, pero los modelos ya serializan a/desde JSON
(`toJson`/`fromJson`) y el acceso a datos pasa por `EkekoRepository`
(`lib/data/repository.dart`), así que conectar una API real es cuestión de
implementar ese contrato sin tocar la UI.

## Estructura

```
lib/
  data/       mock_data.dart (datos de prueba) y repository.dart (contrato de datos)
  models/     Business, Product, Review
  state/      AppState (ChangeNotifier + provider)
  theme/      paleta de marca y ThemeData
  screens/    auth, home, business, dashboard, favorites
  widgets/    componentes reutilizables (tarjetas, badges, estados vacíos)
  utils/      mapeo de íconos vectoriales para categorías/productos
```

## Empezar

```bash
flutter pub get
flutter run
```

### Regenerar ícono de app y splash screen

El ícono de marca vive en `assets/icon/` (`icon.png`, `icon_foreground.png`,
`splash_logo.png`). Para reemplazarlo por un logo definitivo, sustituye esos
archivos y vuelve a correr:

```bash
dart run flutter_launcher_icons
dart run flutter_native_splash:create
```

## Plataformas

Android e iOS están configurados. iOS requiere macOS + Xcode para compilar.
