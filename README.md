# NicaConsumo

> **Tus derechos como persona consumidora y usuaria en Nicaragua, siempre contigo y 100 % sin conexión.**

**NicaConsumo** (desarrollada por [NicaSoph](https://www.nicasoph.com)) es una aplicación móvil multiplataforma construida en **Flutter** para que la ciudadanía nicaragüense consulte de forma rápida el texto íntegro de la **Ley N.º 842 (Ley de Protección de los Derechos de las Personas Consumidoras y Usuarias)**, siga guías prácticas paso a paso ante abusos o fallas de servicio y genere **cartas formales de reclamo en PDF** listas para imprimir o compartir por WhatsApp y correo electrónico.

Diseñada bajo un principio estricto de **privacidad por diseño**: funciona **100 % offline**, es gratuita, sin anuncios, sin cuentas, sin rastreadores y **sin permiso de internet** en Android (`INTERNET` y `ACCESS_NETWORK_STATE` ausentes del manifiesto).

---

## Características principales

### 1. Guías prácticas de reclamo (6 escenarios cotidianos)
- **Energía eléctrica** (cobros excesivos, cortes o fallas de suministro)
- **Agua potable y alcantarillado** (cobros indebidos, fugas o falta de servicio)
- **Telecomunicaciones** (telefonía, internet lento o cobros no autorizados)
- **Garantía de productos** (artículos defectuosos, reparación o devolución)
- **Servicios financieros** (tarjetas, préstamos, cargos no reconocidos o cláusulas)
- **Comercio general y publicidad** (publicidad engañosa o diferencia de precio en caja)

Cada guía incluye un **checklist interactivo** con progreso guardado localmente, documentos recomendados, ruta de reclamo (primera y segunda instancia ante entes reguladores como INE, ENACAL, TELCOR, DIPRODEC/MIFIC, SIBOIF, CONAMI y MEFCCA), chips de fundamento legal que abren directamente el artículo correspondiente y un botón para precargar la carta de reclamo.

### 2. Lector completo de la Ley N.º 842
- **Texto consolidado íntegro:** 4 títulos, 17 capítulos y **138 artículos** publicados en *La Gaceta, Diario Oficial* N.º 137 del 26 de julio de 2022.
- Índice navegable por títulos y capítulos con rango de artículos.
- Lectura cómoda con tipografía serif (**Lora**), ajuste de tamaño de fuente (`A-` / `A+`) y navegación anterior/siguiente.
- Acciones por artículo: **3 colores de resaltado** (azul, ámbar, salvia), **favoritos**, **notas personales**, copia rápida y compartición de cita limpia.

### 3. Generador de cartas formales en PDF
- **6 plantillas especializadas** con formulario validado e inclusión automática de los artículos aplicables de la Ley N.º 842.
- Generación local pura en Dart a **tamaño Carta** (`PdfPageFormat.letter`) multipágina con tipografía **Lora** embebida.
- Vista previa nativa, **compartir directo por WhatsApp u otras apps**, impresión y guardado de copia interna.
- Historial editable en la pestaña **Mis Cartas**.

### 4. Buscador instantáneo offline (SQLite FTS4)
- Búsqueda con *debounce* de 200 ms y normalización sin tildes ni mayúsculas.
- Consulta simultánea en **artículos de la Ley N.º 842** (mediante tabla virtual `FTS4` con `unicode61`) y **guías prácticas**, con coincidencias resaltadas y detección directa de referencias (por ejemplo, `art. 84`).

### 5. Guardados y personalización
- Pestaña **Guardados** organizada en **Favoritos**, **Notas** y **Mis Cartas**.
- Modos **Claro** (papel suave para lectura), **Oscuro** (azul marino de alto contraste) o **Seguir al sistema**.

---

## Arquitectura y privacidad

El almacenamiento local se divide estrictamente en **dos bases SQLite** para que futuras actualizaciones legales nunca sobrescriban los datos del usuario:

| Base de datos | Propósito | Contenido |
| :--- | :--- | :--- |
| `nicaconsumo_static.db` | Solo lectura (sembrada desde assets) | `titles`, `chapters`, `articles`, `articles_fts` (FTS4) y `guides` |
| `nicaconsumo_user.db` | Datos personales del usuario | `article_marks` (favoritos, resaltados, notas), progreso de guías y `draft_letters` |

- **Sin red ni telemetría:** no usa Firebase, analítica, publicidad ni almacenamiento externo amplio. Los datos solo salen del dispositivo cuando el usuario decide compartir una cita o un PDF.
- **Compatibilidad Android:** usa **FTS4** (en lugar de FTS5) para garantizar compatibilidad desde **Android 8.0 (API 26)**.

---

## Stack técnico

- **Framework:** Flutter 3.x (Material 3) + Dart (`^3.11.4`)
- **Estado e inyección:** `flutter_riverpod`
- **Persistencia local:** `sqflite` (FTS4) + `shared_preferences`
- **PDF e impresión:** `pdf` + `printing`
- **Exportación:** `share_plus` + `path_provider`
- **Tipografía offline:** `Inter` (UI) y `Lora` (lectura y PDF), embebidas en `assets/fonts/`

---

## Estructura del proyecto

```text
nica-consumo/
├── assets/
│   ├── data/ley_842.json          # Ley N.º 842 consolidada (4 títulos, 17 capítulos, 138 artículos)
│   ├── fonts/                     # Fuentes locales Inter y Lora
│   ├── images/nicasoph_logo.png
│   └── licenses/                  # Licencias OFL de Inter y Lora
├── lib/
│   ├── main.dart / app.dart       # Punto de entrada, tema Material 3 y localización es
│   ├── core/                      # Constantes, paleta/temas y utilidades (normalización, fechas, resaltado)
│   ├── data/                      # Doble SQLite (DatabaseHelper), modelos, repositorios, guías y plantillas
│   ├── providers/                 # Providers Riverpod (ajustes, marcas, pestañas y repositorios)
│   ├── services/                  # Generación de PDF tamaño Carta y servicio de compartición
│   └── ui/                        # Navegación de 5 pestañas, guías, lector, cartas, búsqueda, guardados y ajustes
├── test/                          # Pruebas unitarias, integridad de contenido, PDF y SQLite FTS4 real
├── tools/ley_842/                 # Extractor y documentación del texto oficial al JSON
├── android/                       # Configuración Android (minSdk 26, arm64-v8a, 0 permisos de red)
└── ios/                           # Configuración Xcode / iOS (iOS 13.0+)
```

---

## Cómo compilar

### Requisitos previos
- **Flutter SDK** 3.41+ (Dart 3.11+)
- **Android:** JDK 21 y Android SDK 36 (`minSdk 26`, `targetSdk 35`)
- **iOS (en macOS):** Xcode y CocoaPods

### Pruebas y análisis
```bash
flutter pub get
flutter analyze
flutter test
```

### Android (APK)
```bash
# APK de depuración
flutter build apk --debug

# APK release (arm64-v8a)
flutter build apk --release --target-platform android-arm64
```
Salida: `build/app/outputs/flutter-apk/app-release.apk`.

### iOS (macOS)
```bash
flutter pub get
cd ios && pod install && cd ..

# En simulador o dispositivo conectado
flutter run

# O abrir en Xcode para configurar firma (Signing & Capabilities) y archivar
open ios/Runner.xcworkspace
```

---

## Fuente legal y licencias

- **Fuente legal:** **Ley N.º 842, Ley de Protección de los Derechos de las Personas Consumidoras y Usuarias**, texto consolidado aprobado el 25 de noviembre de 2021 y publicado en *La Gaceta, Diario Oficial* N.º 137 del 26 de julio de 2022 (Digesto Jurídico Nicaragüense de la Materia de Empresa, Industria y Comercio). Ver [tools/ley_842/README.md](tools/ley_842/README.md).
- **Fuentes tipográficas:** `Inter` y `Lora` bajo licencia SIL Open Font License (ver `assets/licenses/`).

---

## Créditos y aviso legal

Desarrollado en Nicaragua por **[NicaSoph](https://www.nicasoph.com)**.

> El contenido de esta aplicación tiene fines exclusivamente informativos y educativos, y no constituye asesoría legal profesional.
