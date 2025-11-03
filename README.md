# Kontos App 💳

Una aplicación iOS nativa para gestionar gastos mensuales por tarjeta de crédito y débito, construida con SwiftUI, SwiftData y el framework Charts.

## 📱 Características Principales

### MVP Funcional
- **Gestión de Tarjetas**: Crea y administra tarjetas con fechas de corte y vencimiento
- **Registro de Gastos**: Registra gastos categorizados por tarjeta
- **Dashboard Analítico**: Visualiza KPIs, gráficas y tendencias de gastos
- **Presupuesto Mensual**: Define y monitorea tu presupuesto mensual
- **Ingresos**: Registra ingresos fijos y variables
- **Recordatorios**: Notificaciones para fechas de corte y pago
- **Reportes PDF**: Exporta reportes mensuales detallados

### Tecnologías Utilizadas
- **SwiftUI**: Interfaz de usuario moderna y reactiva
- **SwiftData**: Persistencia de datos local
- **Charts**: Visualizaciones y gráficas interactivas  
- **UserNotifications**: Recordatorios locales
- **PDFKit**: Generación de reportes
- **Swift Testing**: Testing unitario moderno
- **XCUITest**: Testing de interfaz de usuario

## 🚀 Requisitos

- **iOS 17.0+**
- **Xcode 15.0+**
- **Swift 5.9+**
- Cuenta de desarrollador de Apple (para dispositivos físicos)

## 📦 Instalación

1. **Clona el repositorio**
   ```bash
   git clone <repository-url>
   cd "kontos app"
   ```

2. **Abre el proyecto en Xcode**
   ```bash
   open Kontos/Kontos.xcodeproj
   ```

3. **Configura el Team ID**
   - Selecciona el proyecto en Xcode
   - Ve a "Signing & Capabilities"
   - Selecciona tu team de desarrollo

4. **Ejecuta la aplicación**
   - Selecciona un simulador iOS o dispositivo físico
   - Presiona ⌘+R para compilar y ejecutar

## 🏗️ Arquitectura del Proyecto

```
Kontos/
├── Models/              # Modelos SwiftData
│   ├── Card.swift
│   ├── Expense.swift
│   ├── Income.swift
│   └── Budget.swift
├── Repositories/        # Capa de acceso a datos
│   ├── CardRepository.swift
│   ├── ExpenseRepository.swift
│   ├── IncomeRepository.swift
│   └── BudgetRepository.swift
├── Services/           # Servicios de negocio
│   ├── AnalyticsService.swift
│   ├── NotificationService.swift
│   └── PDFService.swift
├── Views/              # Vistas SwiftUI
│   ├── Dashboard/
│   ├── Cards/
│   ├── Expenses/
│   └── Shared/
├── Utils/              # Utilidades y extensiones
│   ├── Extensions.swift
│   ├── Formatters.swift
│   └── Constants.swift
├── Data/               # Seeding y datos demo
│   └── DemoDataSeeder.swift
└── Resources/          # Assets y recursos
```

## 📊 Modelos de Datos

### Card (Tarjeta)
```swift
- name: String              // Nombre de la tarjeta
- issuer: String?           // Banco emisor (opcional)
- closingDay: Int          // Día de corte (1-31)
- paymentDueDay: Int       // Día límite de pago (1-31)
- colorHex: String?        // Color personalizado
```

### Expense (Gasto)
```swift
- title: String            // Descripción del gasto
- amount: Double          // Monto
- category: String        // Categoría
- date: Date             // Fecha del gasto
- card: Card             // Tarjeta asociada
```

### Income (Ingreso)
```swift
- title: String           // Descripción del ingreso
- amount: Double         // Monto
- date: Date            // Fecha
- kind: Kind            // Fijo o Variable
```

### Budget (Presupuesto)
```swift
- monthlyLimit: Double   // Límite mensual
- createdAt: Date       // Fecha de creación
```

## 🔧 Funcionalidades Técnicas

### Cálculo de Período de Facturación
La lógica de período de facturación se basa en el día de corte:

```swift
// Si hoy > closingDay ⇒ período actual al próximo corte
// Si hoy ≤ closingDay ⇒ período del corte anterior al actual
```

### Recordatorios Automáticos
- Notificaciones recurrentes mensuales
- Identificadores únicos: `"card.<id>.closing"` / `"card.<id>.due"`
- Horario: 9:00 AM local

### Análisis y KPIs
- Total gastado mensual
- Porcentaje de presupuesto usado
- Totales por categoría y tarjeta
- Tendencia diaria acumulada
- Proyección de gastos

## 🧪 Testing

### Ejecutar Tests Unitarios
```bash
# En Xcode
⌘+U

# Por línea de comandos
xcodebuild test -project Kontos.xcodeproj -scheme Kontos -destination 'platform=iOS Simulator,name=iPhone 15'
```

### Tests Incluidos
- **BillingPeriodTests**: Lógica de períodos de facturación
- **ExtensionsTests**: Funcionalidades de extensiones
- **AnalyticsTests**: Cálculos de KPIs y agregaciones
- **KontosUITests**: Tests de interfaz de usuario

## 📱 Uso de la Aplicación

### 1. Primera Ejecución
- La app incluye datos demo en modo DEBUG
- Se crean tarjetas, gastos e ingresos de ejemplo
- Se configura un presupuesto predeterminado

### 2. Gestión de Tarjetas
- Navega a la pestaña "Tarjetas"
- Toca "+" para agregar una nueva tarjeta
- Define fechas de corte y vencimiento
- Personaliza el color de la tarjeta

### 3. Registro de Gastos
- Usa la pestaña "Gastos" 
- Toca "+" para agregar un gasto
- Selecciona la tarjeta y categoría
- El período de facturación se calcula automáticamente

### 4. Dashboard y Análisis
- El Dashboard muestra KPIs del mes actual
- Usa las flechas para navegar entre meses
- Visualiza gráficas de categorías, tarjetas y tendencias
- Revisa próximos pagos y fechas importantes

### 5. Reportes PDF
- Accede desde Configuración (próximamente)
- Genera reportes mensuales completos
- Incluye gráficas, tablas y resúmenes
- Comparte vía Share Sheet

## ⚙️ Configuración

### Notificaciones
```swift
// La app solicita permisos automáticamente
// Los recordatorios se configuran por tarjeta
await NotificationService.shared.scheduleCardNotifications(for: card)
```

### Datos Demo (DEBUG)
```swift
// Los datos demo se insertan una sola vez
#if DEBUG
DemoDataSeeder.seedData(in: modelContext)
#endif
```

## 🔄 TODOs Futuros

### Extensibilidad Planeada
- [ ] **CloudKit Sync**: Sincronización entre dispositivos
- [ ] **Categorías Personalizadas**: Icono y color por categoría
- [ ] **Filtros Avanzados**: Búsqueda y filtrado complejo
- [ ] **Multi-moneda**: Soporte para múltiples divisas
- [ ] **Widgets**: Widgets de iOS para vista rápida
- [ ] **Apple Pay Integration**: Importación automática de transacciones
- [ ] **Exportación CSV**: Formato adicional de exportación
- [ ] **Metas de Ahorro**: Definición de objetivos financieros

### Mejoras de UX/UI
- [ ] **Modo Oscuro**: Tema oscuro personalizado
- [ ] **Animaciones Avanzadas**: Transiciones más fluidas
- [ ] **Gestos**: Navegación por gestos
- [ ] **Accesibilidad Mejorada**: Soporte VoiceOver completo
- [ ] **Localización**: Soporte multi-idioma

## 🐛 Troubleshooting

### Problemas Comunes

**La app no compila:**
- Verifica que tengas Xcode 15+ y iOS 17+ como target
- Asegúrate de que el Team ID esté configurado correctamente

**Los datos demo no aparecen:**
- Verifica que estés ejecutando en modo DEBUG
- Reinicia la app para trigger el seeding

**Las notificaciones no funcionan:**
- Verifica permisos en Configuración > Notificaciones
- Las notificaciones solo aparecen en dispositivos físicos

**Los tests fallan:**
- Ejecuta en simulador limpio
- Verifica que las dependencias estén correctamente linkadas

## 🤝 Contribuir

1. Haz fork del proyecto
2. Crea una rama feature (`git checkout -b feature/nueva-funcionalidad`)
3. Commitea tus cambios (`git commit -am 'Agrega nueva funcionalidad'`)
4. Push a la rama (`git push origin feature/nueva-funcionalidad`)
5. Abre un Pull Request

### Estándares de Código
- Usa SwiftLint para formateo consistente
- Escribe tests para nueva funcionalidad
- Mantén la documentación actualizada
- Sigue patrones arquitectónicos existentes

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👤 Autor

**Angel Salinas Terrazas**
- GitHub: [@angelsalinas](https://github.com/angelsalinas)
- Email: angel.salinas@ejemplo.com

## 📞 Soporte

Para soporte técnico o reportar bugs:
- Abre un issue en GitHub
- Contacta al desarrollador
- Consulta la documentación técnica

---

**Kontos App** - Gestiona tus finanzas personales de manera inteligente 🚀