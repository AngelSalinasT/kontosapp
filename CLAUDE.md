# Claude Code Configuration - Kontos App

## Project Overview
- **Directory**: kontos app
- **Type**: iOS Native App (SwiftUI + SwiftData)
- **Platform**: iOS 17+
- **Language**: Swift
- **Architecture**: MVVM + Repository Pattern

## Objetivo del producto

App iOS para **registrar gastos mensuales por tarjeta** (crédito/débito). El usuario:

* Crea **tarjetas** con *nombre*, *banco*, *fecha de corte*, *fecha límite de pago*.
* Registra **gastos** con *monto*, *categoría*, *nombre/descripcion*, *fecha*, asociados a una tarjeta.
* Define **ingresos** (*fijos* y *variables*) y un **presupuesto mensual**.
* Visualiza **dashboard** con progreso del mes, totales por categoría/tarjeta, próximos cortes/pagos.
* Recibe **recordatorios** en fechas de corte y pago.
* Puede **exportar PDF** de reportes (mensual, por tarjeta, por categoría).

## Stack Técnico
- **SwiftUI**: Interfaz de usuario
- **SwiftData**: Persistencia local
- **Charts**: Gráficas y visualizaciones
- **UserNotifications**: Recordatorios locales
- **PDFKit**: Exportación de reportes
- **Swift Testing**: Testing unitario
- **XCUITest**: Testing de UI

## Requisitos funcionales (MVP)

### 1. Tarjetas
- CRUD de tarjetas: `name`, `issuer`, `closingDay` (int 1–31), `paymentDueDay` (int 1–31), `colorHex` opcional.
- Cálculo de **periodo de facturación actual** según `closingDay`.

### 2. Gastos
- CRUD de gastos: `amount: Double`, `category: String`, `title: String`, `date: Date`, `card: Card`.
- Listado por **mes** y **tarjeta**. Filtros por categoría y rango de fechas.

### 3. Ingresos y presupuesto
- `Income`: `type` (fixed/variable), `amount`, `title`, `date`.
- `Budget`: `monthlyLimit: Double`. Cálculo de **restante** del mes y % consumido.

### 4. Dashboard
- KPIs: *Total gastado mes*, *Total por tarjeta*, *% del presupuesto usado*, *ingresos vs gastos*.
- Gráficas: **Barras** por categoría, **Anillos** por tarjeta, **Línea** de gasto acumulado diario del mes.

### 5. Recordatorios
- Notificaciones locales automáticas para fechas de corte y pago de tarjetas.
- Pantalla para activar/desactivar recordatorios por tarjeta.

### 6. Reportes PDF
- Generar **PDF mensual** con resumen, tabla de gastos, totales por categoría, gráfica embebida.
- Compartir con `UIActivityViewController`.

### 7. Accesibilidad y UX
- Soporte **Dynamic Type**, **VoiceOver labels**, **formatos locales** de moneda/fecha.

## Arquitectura & organización

### Estructura de carpetas:
```
KontosApp/
├── Models/ (SwiftData models)
├── Repositories/ (Data access layer)
├── Services/ (Business logic, Analytics, Notifications, PDF)
├── Views/ (SwiftUI views)
├── ViewModels/ (ObservableObject classes)
├── Utils/ (Helpers, Extensions, Formatters)
└── Resources/ (Assets, Localizations)
```

### Navegación:
- `TabView` con 3 tabs: **Dashboard**, **Gastos**, **Tarjetas**
- Hojas (`.sheet`) para crear/editar
- `NavigationStack` en cada tab

## Lógica clave

### Periodo de facturación:
- Si hoy > closingDay ⇒ periodo = (closingDay+1 del mes actual) … (closingDay del próximo mes)
- Si hoy ≤ closingDay ⇒ periodo = (closingDay+1 del mes anterior) … (closingDay del mes actual)

### KPIs:
- `totalSpent(month)`, `totalByCategory(month)`, `totalByCard(month)`, `trendCumulative(month)`
- `budgetUsedPct = totalSpent(month)/budget.monthlyLimit`

### Recordatorios:
- Notificaciones recurrentes mensuales por tarjeta
- Identificadores: `"card.<id>.closing"` / `"card.<id>.due"`

## Commands
```bash
# Build del proyecto
xcodebuild -project KontosApp.xcodeproj -scheme KontosApp -destination 'platform=iOS Simulator,name=iPhone 15' build

# Ejecutar tests
xcodebuild test -project KontosApp.xcodeproj -scheme KontosApp -destination 'platform=iOS Simulator,name=iPhone 15'

# Limpiar build
xcodebuild clean -project KontosApp.xcodeproj -scheme KontosApp
```

## Entregables
1. **Proyecto Xcode** compilable (iOS 17+)
2. **Semillas**: 2–3 tarjetas demo y gastos/ingresos (DEBUG)
3. **Pruebas**: Swift Testing + 1 XCUITest
4. **README** con requisitos y estructura

## TODOs futuros
- CloudKit sync
- Categorías personalizadas con icono/color
- Filtros avanzados
- Multi-moneda

## Notes
- Project initialized on 2025-08-30
- MVP funcional y extensible
- Usar nombres y formatos consistentes
- Localizar moneda/fecha a la región del usuario
- Buenas prácticas de SwiftUI