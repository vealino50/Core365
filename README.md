# Core365: Abs Workout at Home / Abdominales en Casa

App para iPhone (SwiftUI, iOS 17+) en **inglés y español**, hecha para mejorar lo que más se queja la gente de *Six Pack in 30 Days*:

| Queja | Cómo lo resuelve Core365 |
|---|---|
| Precio / cobros por sorpresa (54%) | Plan Principiante gratis para siempre, precio visible antes de la prueba, aviso 1 día antes del cobro, cancelar fácil desde Ajustes |
| Cuenta / inicio de sesión (8%) | No hay cuenta: todo se guarda en el teléfono |
| Se cierra / no funciona (6%) | Sin anuncios ni SDKs de terceros, funciona sin internet |

**Pro:** $4.99 al mes (`com.hrc.core365.pro.monthly`) → planes Intermedio y Avanzado.

## Abrir y probar (en la Mac)
1. Abre `Core365.xcodeproj` con Xcode 16 o más nuevo.
2. Clic en el proyecto **Core365** → pestaña **Signing & Capabilities** → en **Team** elige tu cuenta de desarrollador.
3. Agrega la capacidad **In-App Purchase** (botón **+ Capability**).
4. Elige un simulador de iPhone y presiona ▶︎.

## Publicar en la App Store
1. En [App Store Connect](https://appstoreconnect.apple.com) → **Apps → +** → nueva app con Bundle ID `com.hrc.core365` (textos en `APP_STORE.md`).
2. **Monetización → Suscripciones**: crea el grupo "Core365 Pro" y la suscripción `com.hrc.core365.pro.monthly` a $4.99/mes (opcional: 7 días gratis).
3. Revisa que el acuerdo de **apps de pago** (Paid Apps Agreement) esté activo, con banco e impuestos.
4. En Xcode: **Product → Archive** → **Distribute App** → **App Store Connect**.
5. En App Store Connect: capturas de pantalla, política de privacidad (`PRIVACY.md`), agrega la suscripción a la versión y **Enviar a revisión**.
