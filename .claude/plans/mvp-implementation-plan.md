# Plan de implementación del MVP — Saisho Kakeibo

> Fuente de verdad funcional: notas del vault de Obsidian (*Visión y alcance*, *Requerimientos*, *Movimientos y categorías*, *Pantallas*, *Stack técnico*). Los identificadores RF/RT/FA se refieren a *Requerimientos*.
> Estado: aprobado para iniciar. Actualizar los checkboxes al cerrar cada tarea.

## Reglas de trabajo

- **Una fase = una rama y un PR** (`feat/<fase>`), con la CI en verde antes del merge. Commits en Conventional Commits (el hook `commit-msg` lo valida).
- **Definición de terminado de cada fase:**
  - `make check` en verde (formato, lint, pruebas con cobertura ≥ 80 %, build).
  - Pruebas por capa: casos de uso y reglas de dominio (unitarias), repositorios con drift en memoria, Cubits con `bloc_test`, vistas con widget tests y Cubit simulado.
  - Textos en `app_en.arb`, sin strings fijos en la UI.
  - Colores y medidas desde el tema (`context.colors`, `context.tokens`, `AppSpacing`).
  - Si una decisión cambia, se actualiza la nota correspondiente del vault.
- **Esquema de base de datos:** se mantiene en `schemaVersion = 1` y quedó **congelado en la beta pública `0.2.0`** (fase 10k), la primera instalación con datos reales. Desde ahí, cada cambio de esquema exige migración y prueba de migración.
- **Orden:** cada fase depende solo de las anteriores. El respaldo va al final (RF-12).

## Mapa de fases

| # | Fase | Requerimientos |
|---|---|---|
| 0 | Fundaciones técnicas | RT-02, RT-03, RT-08, RT-13, RF-07, RF-17 (tema) |
| 1 | Monedas y configuración | RF-16, RF-17 |
| 2 | Cuentas | RF-03, RF-04, RF-15 |
| 3 | Pilares y categorías | RF-02, RF-13, RT-12 |
| 4 | Movimientos, entidades y registro rápido | RF-01, RF-04, RF-07, RF-08 (búsqueda), RT-04, RT-05 |
| 5 | Periodos | RF-05, RF-14, RT-06 |
| 6 | Home e historial | RF-01, RF-02, RF-14, RF-17 |
| 7 | Notificaciones y recurrentes | RF-06, RT-07, RT-11 |
| 8 | Deudas | RF-09 |
| 9 | Entidades | RF-08 |
| 10 | Pulido del MVP | RF-17, accesibilidad, rendimiento |
| 10d–10j | Identidad visual y retroalimentación de uso | RF-01, RF-06, RF-14, RF-17 |
| 10k | Beta pública 0.2.0 (GitHub Releases) | RT-01 |
| 11 | Respaldo en archivo | RF-12, RT-09 |
| 12 | Release 1.0.0 | RT-01 |

---

## Fase 0 — Fundaciones técnicas

Objetivo: piezas transversales, sin pantallas de negocio.

- [x] **Decisión de fechas en drift:** `build.yaml` con `store_date_time_values_as_text: true` (texto ISO-8601, legible en respaldos y sin ambigüedad de zona horaria). Tipo `LocalDate` propio (año, mes, día) para las fechas de movimientos y periodos, que no tienen hora.
- [x] **Exportar esquemas de drift** (`make db-schema`) y andamiaje de pruebas de migración, aunque hoy solo exista la versión 1.
- [x] **`Money`** en `core/money/`: monto entero en la unidad mínima + código de moneda; suma y resta solo entre la misma moneda (error si se mezclan); nunca `double` (RT-03).
- [x] **`MoneyFormatter`**: separador de miles, separador decimal y número de decimales por moneda (RF-16). Pruebas: `4.250.000` (COP) y `1.250,50` (USD).
- [x] **Normalización de texto** en `core/text/`: `display` (trim, espacios colapsados, capitalización consistente) y `key` (minúsculas, sin tildes) (RF-07, RT-08).
- [x] **Catálogo de íconos** en `core/icons/`: `Map<String, IconData>` constante, agrupado por tema, con color sugerido por ícono (RT-13). Algoritmo de "variante cercana libre" cuando el color ya está en uso (RF-13).
- [x] **Tipografía:** elegir la fuente, empaquetarla como asset y aplicarla en `AppTheme`.
- [x] **Tokens del tema:** colores de ingreso, egreso y transferencia, más lo que pida el diseño (radios, grosores de la dona) en `AppTokens`.

Entregable: utilidades de `core` probadas al 100 % de sus reglas.

## Fase 1 — Monedas y configuración

- [x] Tablas `currencies` y `settings` (fila única tipada: moneda principal, tipo de periodo, día de corte, N días, hora de recordatorios, tema, filtro del Balance, número de respaldos).
- [x] Datos iniciales: COP (0 decimales, `.` miles, `,` decimal) y USD (2 decimales), COP como principal.
- [x] Reglas: decimales inmutables tras crear la moneda; COP y USD no se borran; la moneda principal no se borra. La condición "solo sin cuentas" se conecta en la fase 2 (RF-16).
- [x] `SettingsCubit` global, leído por el tema (`ThemeMode`) y por las demás features.
- [x] Pantalla **Settings** (versión inicial): General, Periods, Currencies (lista, crear con advertencia, editar símbolo y separadores, borrar), Notifications (hora), About. Las secciones Balance y Backup se completan en fases 2 y 11.

## Fase 2 — Cuentas

- [x] Tabla `accounts`: nombre, ícono, color, `type` (`CASH`, `BANK`, `CREDIT_CARD`, `INVESTMENT`, `POCKET`), moneda, saldo de apertura con fecha, `includeInBalance`, `isMain`, `parentAccountId`, cupo, día de pago, orden, archivada.
- [x] Reglas: tipo inmutable; moneda inmutable si hay movimientos; bolsillo hereda moneda e inclusión del padre; una sola cuenta principal; borrar solo sin movimientos; archivar (RF-15).
- [x] Datos iniciales: cuenta `Cash` y una cuenta `BANK` principal, ambas en el Balance.
- [x] Cálculo de saldo en el repositorio: apertura + movimientos (la tabla de movimientos llega en la fase 4; aquí se deja el contrato y la consulta preparada).
- [x] Pantalla **Accounts**: grupos por tipo, orden arrastrando, bolsillos con línea "Free", barra de cupo de TC, archivadas ocultas, selector de moneda, Total balance y Balance.
- [x] Formulario de cuenta con campos según el tipo.
- [x] Settings → Balance: interruptores "Include in Balance".
- [x] Regla de monedas: una moneda personalizada solo se borra si ninguna cuenta la usa (RF-16, pendiente de la fase 1).

## Fase 3 — Pilares y categorías

- [x] Tabla `pillars` (nombre, color, orden) con los 4 pilares iniciales: Survival, Leisure, Culture, Extras. Renombrar y recolorear (RF-02).
- [x] Tabla `categories`: tipo (`INCOME`, `EXPENSE`, `TRANSFER`), `role`, nombre, ícono, color, pilar (solo egresos personalizados), nombre e ícono originales para *Reset to default*, orden, archivada (RT-12).
- [x] Datos iniciales: categorías core de ingreso, egreso y transferencia, y las personalizadas por defecto (nombres de la tabla "Nombres en la app").
- [x] Reglas: core no se borra, no se archiva ni cambia de pilar; borrar una personalizada reasigna sus movimientos a la categoría elegida; color sugerido con variante libre.
- [x] Pantalla **Categories**: pestañas Expense, Income y Transfer; orden arrastrando; archivadas; edición de pilares; formulario con selector de íconos del catálogo.

## Fase 4 — Movimientos, entidades y registro rápido

El núcleo contable. Es la fase más grande: conviene dividirla en dos o tres PRs (modelo y saldos; formulario y teclado; transferencias).

- [x] Tabla `payees` (entidades) con `display` y `key` únicos (RT-08).
- [x] Tabla `movements`: `type` (`INCOME`, `EXPENSE`, `TRANSFER`, `ADJUSTMENT`), fecha, cuenta origen o destino, monto de salida y de entrada (transferencias entre monedas), categoría, entidad, nota, `debtId`, `recurringTemplateId`, `isPending`, `startsPeriod` (RT-04, RT-05).
- [x] Saldos por cuenta: apertura + ingresos − egresos ± transferencias ± ajustes; el padre suma sus bolsillos; consultas reactivas.
- [x] Conectar a `movements` el contrato de cuentas que dejó la fase 2: `AccountDao.watchBalances` (hoy solo apertura) y `AccountRepository.hasMovements` (hoy siempre `false`), que bloquean cambiar la moneda y borrar.
- [x] Conectar a `movements` el contrato de categorías que dejó la fase 3: `CategoryDao.countMovements` (hoy siempre 0) y la reasignación de movimientos en `CategoryDao.deleteById`.
- [x] Ajuste de saldo: el usuario escribe el saldo real y se guarda la diferencia (RF-15). Conectar *Adjust balance* / *Update value* en el detalle de cuenta.
- [x] Prellenado por categoría: última cuenta y última entidad usadas; cuenta principal si no hay historial.
- [x] Transferencias: categoría prellenada por última usada con el mismo par de cuentas → regla por tipos de cuenta → *Between accounts* (RF-13).
- [x] **Registro rápido**: grilla de categorías en orden manual con búsqueda de categorías y entidades (al elegir entidad, se prellenan categoría, entidad y último monto); formulario con campos según el rol core; teclado propio con operaciones ÷ × − + y tecla condicional `000` / separador decimal (RF-01).
- [x] Editar y borrar movimientos desde el mismo formulario. Las categorías que necesitan deudas (Loan received, Loan repaid, Loan given, Debt payment) quedan fuera de la grilla hasta la fase 8; el check *Starts period* de Salary ya funciona.
- [x] Detalle de cuenta: movimientos agrupados por día (todos; la fase 5 los limita al periodo actual). La acción *Transfer* llega con las transferencias.

## Fase 5 — Periodos

- [x] Servicio de dominio de periodos: dinámico (inicios por Salary con `startsPeriod` y por inicio manual; respaldo en el día de corte), mensual (día de corte) y anual (calendario) (RF-05, RF-14, RT-06). El respaldo aplica solo antes del primer inicio; el último periodo dinámico queda abierto hasta el siguiente inicio.
- [x] Check *Starts period* en Salary: marcado por defecto solo si pasaron N días desde el último inicio (manuales incluidos).
- [x] Acción *Start new period now* en Settings → Periods → Advanced, con confirmación. Los inicios manuales se listan ahí y se pueden deshacer, también con confirmación.
- [x] Totales del periodo por moneda: Income, Expenses y Transfers (ajustes excluidos; ingresos *Pending* fuera hasta confirmar; transferencias internas excluidas) en `PeriodTotals`, más `WatchPeriodMovements`. La fase 6 los muestra.
- [x] Pruebas exhaustivas de bordes: salario el 23 vs. el 29, sin salario, cambio de tipo de periodo, año bisiesto.
- [x] Detalle de cuenta: solo el periodo actual; deslizar a la derecha muestra los anteriores.

## Fase 6 — Home e historial

- [x] **Dona** con `CustomPainter`: anillo de categorías con íconos por fuera; borde de pilar por fuera con su color; grupo gris *No pillar* (Loan given y Uncategorized); pilares sin egresos ocultos; umbral del 3 % sin ícono ni porcentaje; anillo gris vacío. Los pagos de deudas como sección de su pilar pasan a la fase 8.
- [x] **Interacción de la dona**: zona táctil ampliada del borde; tocar pilar invierte la dona con animación; tocar categoría abre el formulario de un egreso de esa categoría (el historial filtrado queda en el panel). Detección por ángulo y radio, con pruebas unitarias de la geometría.
- [x] Centro de la dona: Income (verde), Expenses (rojo) y Transfers (gris); tocarlos abre el historial por categoría de ese tipo.
- [x] Alcance: dona y totales usan todas las cuentas de la moneda activa; el Balance usa la vista principal con el filtro Cash / Bank / Both.
- [x] Encabezado con el periodo actual; cambio de periodo deslizando (`PageView`).
- [x] Balance abajo (código de moneda pequeño) y botones Expense, Transfer e Income.
- [x] **Panel de historial** desde abajo: vista por día y vista por categoría con totales; *Pending* marcado (los ingresos *Pending* atenuados y fuera del saldo). Se abre tocando o arrastrando hacia arriba el Balance; en la vista por categoría, tocar una categoría despliega sus movimientos.
- [x] **Menú rápido** (☰, izquierda): tipo de periodo, moneda, filtro del Balance y tema, con botones segmentados anchos. **Navegación** (⋮, derecha): Accounts, Debts, Entities, Categories, Recurring y Settings. Debts, Entities y Recurring se suman a la navegación en sus fases.
- [x] El total de Transferencias excluye las transferencias dentro de una misma cuenta (cuenta ↔ sus bolsillos, `TransferRules.isInternal`). Hecho en la fase 5, en `PeriodTotals`.

## Fase 7 — Notificaciones y recurrentes

- [x] Infraestructura de notificaciones: `flutter_local_notifications` + `timezone`, permiso de notificaciones de Android 13+, canal propio, hora global configurable (RT-11). Servicio que reprograma todo al cambiar datos o la hora. Alarmas inexactas (sin permiso de alarma exacta) y hora en UTC (sin base de husos horarios); se agendan los próximos dos meses y se reprograman al abrir la app y al cambiar ajustes, plantillas o cuentas. El permiso se pide la primera vez que hay algo que recordar.
- [x] Tabla `recurring_templates`: tipo (egreso, transferencia, ingreso), categoría, cuenta(s), entidad, monto, día opcional, recordatorio, activa. Con frecuencia por plantilla: cada inicio dinámico o cada periodo mensual (día de corte).
- [x] Materialización idempotente al iniciar un periodo: egresos y transferencias con la fecha de inicio; ingresos en su día previsto; monto del último confirmado (RF-06, RT-07). Una vez por periodo y plantilla (tabla `recurring_occurrences`), aunque el *Pending* se cancele; nunca en el periodo en que se creó la plantilla. Se ejecuta al abrir el Home y al cambiar los inicios de periodo.
- [x] *Pending*: egresos y transferencias afectan el saldo; ingresos no hasta confirmar; cancelar = borrar; *Confirm* en el formulario. Confirmar copia el monto a la plantilla.
- [x] Recordatorios del día de pago de cada plantilla (activados por defecto si hay día).
- [x] Pantalla **Recurring** y acción *Make recurring* desde un movimiento.
- [x] Recordatorio del día de pago de las tarjetas de crédito (RF-03).

## Fase 8 — Deudas

- [x] Tabla `debts`: tipo (I owe / Owed to me), nombre (que es también su entidad), ícono, moneda, pendiente inicial, pilar (I owe), cuota, día de pago o fecha límite.
- [x] Pendiente = inicial − pagos que la referencian; *Edit pending* corrige sin mover dinero; negativo en rojo; *Paid off* automático al llegar a 0. La corrección se guarda aparte (`adjustment`); el inicial se sigue mostrando. Una deuda solo se borra sin movimientos.
- [x] Integración con categorías core: Loan received crea deuda por pagar; Loan given crea por cobrar o suma a la existente de esa entidad; Debt payment y Loan repaid exigen elegir la deuda; el pilar de un pago sale de su deuda. La deuda es su propia entidad (su nombre), así que la búsqueda del registro rápido la encuentra y abre su pago; renombrarla mueve sus movimientos y plantillas. El pago toma la entidad de la deuda; borrar el préstamo que creó una deuda sin otros movimientos borra la deuda. Las plantillas recurrentes pueden pagar o cobrar una deuda (no prestar) y dejan de materializarse al saldarla.
- [x] Pantalla **Debts**: pestañas, sección de tarjetas de solo lectura, *Paid off* colapsado; detalle con sus movimientos y *Pay* / *Collect* (con la cuota precargada).
- [x] Recordatorios de deudas: día de pago de las que debo (con la cuota) y fecha límite de las que me deben (con el pendiente), mientras no estén saldadas.
- [x] Mostrar en el registro rápido las categorías de deudas (`CategoryRole.needsDebt`) con sus campos: elegir o crear la deuda.
- [x] En la dona, los pagos de Debt payment como sección dentro del pilar de su deuda, con el nombre de la deuda.

## Fase 9 — Entidades

- [x] Pantalla **Entities**: periodo actual o histórico, orden (más gastado, más usado, A-Z), búsqueda. Total neto (ingresos − egresos), en verde si es positivo; *All time* incluye las entidades sin movimientos.
- [x] Detalle: totales, promedio, último precio y gráfico de evolución del precio con `fl_chart` (no necesita `MaterialUiCompatibilityBridge`).
- [x] *Rename*, *Merge into…* (mueve movimientos y borra la origen) y *Delete* (bloqueado si una deuda la usa). Renombrar o fusionar la entidad de una deuda renombra la deuda.

## Fase 10 — Pulido del MVP

- [x] Revisión de accesibilidad: tooltips, etiquetas semánticas en la dona, escalado de texto, contraste en tema oscuro. (10a: pruebas `meetsGuideline` y de texto al 150/200 %, glifo oscuro sobre colores claros.)
- [x] Rendimiento: consultas agregadas con índices (fecha, cuenta, categoría), pruebas con unos 5.000 movimientos. (10b: índices de entidad, deuda y plantilla; `test/performance/large_data_test.dart` con presupuestos.)
- [x] Estados vacíos y mensajes de error en todas las pantallas. (10a: revisadas; faltaba el detalle de una entidad sin movimientos.)
- [x] Ícono de la app y pantalla de inicio (splash). (10c: ícono provisional en vectores, adaptativo y temático; splash del sistema en Android 12+.)
- [x] Revisión de cobertura por capa y deuda técnica acumulada. (10c: 99,5 %; se quitó código y textos sin uso y comentarios de fases viejas.)

## Fases 10d–10j — Identidad visual y retroalimentación de uso

Fase intermedia larga, antes de OAuth, a partir del uso real en el teléfono y con Monefy como referencia de estética (no de identidad): mismos contrastes, color sólido e iconografía de línea, pero con un **amarillo** propio en lugar de verde. Cada sub-fase es su rama y su PR; la lista crece con cada ronda de retroalimentación.

### 10d — Errores y paleta

- [x] El filtro *Cash / Bank / Both* del menú rápido filtra todo el Home, no solo el Balance: dona, totales del centro e historial (antes el diseño decía "afecta solo al Balance"). Una transferencia cuenta si alguno de sus dos lados pasa el filtro.
- [x] Paleta nueva en `AppTokens` y `ColorScheme`: primario amarillo entre ámbar y mostaza (cálido, que no canse la vista) con tinta oscura encima (el blanco sobre amarillo no pasa WCAG), fondo crema en el tema claro para descansar la vista, ingreso verde y gasto rojo más vivos, y un tema oscuro coherente (superficies cálidas y amarillo como acento). Las pruebas de contraste de 10a se mantienen en verde. (Marca `#E5A93B` con tinta `#34260A`, crema `#FFF8EC`; los roles de Material salen de la misma semilla, así que botones de texto y switches usan un ámbar profundo que sí se lee. Ingreso y gasto quedan en `#127033` y `#BF2626`, lo más vivo que pasa 4,5:1 sobre la crema; los aros y puntos de 10e pueden ser más vivos porque son gráficos, 3:1.)
- [x] Barra superior de color sólido amarillo, con el nombre de la app en una fuente manuscrita incluida en la app (sin depender de internet) a la derecha del botón ☰ y, debajo y más pequeño, el filtro del Balance activo (*All accounts*, *Cash*, *Bank*), para que se vea qué filtro se está usando. (Fuente Courgette, OFL, en `assets/fonts/courgette`.)
- [x] Ícono provisional y splash con la nueva paleta.

### 10e — Home

- [x] Totales del centro de la dona con un ancho máximo y **un solo tamaño de letra para los tres**, calculado por el más largo: totales con los mismos dígitos se ven del mismo tamaño. (Los tres en `titleLarge`, escalados juntos dentro de un rectángulo más alto que ancho en el hueco de la dona, que conserva los 48 dp de cada total en un celular de 411 dp.)
- [x] Botones de acción más grandes y sin texto, de aro: tres en lugar de dos, **−** gasto (rojo), **⇄** transferencia (más pequeño, en el medio) y **+** ingreso (verde). Con tooltips y etiquetas semánticas, porque pierden el texto. (Aros de 96 y 56 dp con `incomeAccent` y `expenseAccent`, colores más vivos que pasan 3:1 como gráficos; respetan la barra de gestos.)
- [x] Barra del Balance como separador visual: píldora de color sólido (amarillo) con el texto en tinta de contraste, y las líneas de agarre a los lados que indican que sube el historial.
- [x] Íconos de línea, del color de la categoría y sin círculo de relleno (estilo minimalista), en la dona, la cuadrícula de categorías y las listas, con los íconos que ya tenemos (Material *outlined*). (Un color claro se oscurece lo justo para 3:1 sobre la crema, `AppTokens.readable`; los íconos de la dona crecieron y su porcentaje va en el color de la categoría.) Si no alcanza la identidad buscada, más adelante se evalúa una colección de íconos externa.
- [x] Panel de ajustes de la derecha (`NavigationMenu`) con el ancho de sus opciones, no el ancho fijo del `Drawer`.

### 10f — Historial

- [x] Rediseño del panel del historial con la paleta y el estilo del Home, aprovechando mejor el espacio (filas más compactas, sin tarjetas).
- [x] Separador de día con la fecha completa (*23 November*), un contador de movimientos en una insignia y el balance del día a la derecha (verde si es positivo, rojo si es negativo). Los días se pueden plegar.
- [x] Filas: punto de color del tipo (verde ingreso, rojo gasto, neutro transferencia), categoría arriba y entidad o nota debajo, y el monto a la derecha.
- [x] El selector *By day / By category* pasa a ser un ícono a la derecha de la barra del Balance, visible solo con el historial abierto.
- [x] **Error (ANR en el Poco X7):** la app dejaba de responder al animar el cambio de tema. `AppTokens.readable` (10e) buscaba el contraste en un ciclo sin tope y, sobre una superficie gris media de la animación, ningún color lo alcanza: en release los canales se recortan a [0, 1] y el ciclo no terminaba. Ahora da como mucho 10 pasos hacia el extremo de más contraste; prueba de regresión sobre toda la transición crema → noche.
- [x] Los botones − ⇄ + quedan visibles con el historial abierto: el historial deja de ser un panel modal y vive dentro del Home (`HistoryPanel`). El Balance sube hasta arriba siguiendo el dedo, con el historial debajo; tocarlo, arrastrarlo hacia abajo o *Atrás* lo cierran.
- [x] Cuatro íconos del catálogo seguían rellenos aunque eran *outlined* (corazón, maletín, ayuda y estrella): pasan a sus versiones de línea.

### 10g — Categorías, tinta de la marca, dona y periodos

- [x] Paleta de colores propia, de tonos suaves, en lugar de los primarios de Material 600: 21 tonos suaves y algo apagados (`IconCatalog.palette`), con los colores sugeridos de cada ícono remapeados por tono y los pilares por defecto en cielo, rosa, lavanda y oro.
- [x] Íconos que faltaban: `sell` (Bills), `call` (Communications), `shopping_basket` (Food), `device_thermostat` (Health), `soap` (Toiletry) y `directions_run`. Los que ya había (carro, gancho, cubiertos, birrete, coctel, regalo, casa, dispositivos, huella, balón, taxi, tren y edificios) toman un color de la paleta nueva.
- [x] Categorías por defecto (personalizadas, no core): 17 egresos cotidianos en orden alfabético, con ícono, color y pilar. Solo aplican a instalaciones nuevas.
- [x] Tinta blanca sobre el ámbar (barras, pestañas, Balance e insignia del historial) con un borde oscuro delgado (`AppTokens.onBrandShadows`, sombras en ocho direcciones), porque la tinta oscura no convencía. El blanco solo no llega a 4,5:1 sobre el ámbar (2,1:1): la prueba de contraste mide el blanco contra su borde, y la de accesibilidad revisa el contraste del resto del texto, porque la guía de Flutter muestrea dos colores y no ve el borde.
- [x] Líneas guía de la dona: los íconos de categoría salen hacia los bordes del área disponible (`DonutGeometry.iconDistance`) y una línea delgada de su color los une con su sección, pasando por debajo del borde de pilares. En los costados, donde el ícono queda pegado al borde, no hay línea.
- [x] Ruleta de periodos (`PeriodStrip`): las fechas de los periodos en una franja horizontal sobre la dona, la actual al centro y las vecinas asomándose a los lados. Se desliza sola, sin cambiar de periodo, y tocar una fecha lleva a ese periodo (uno vecino se desliza, uno lejano llega de una). También en el detalle de cuenta.

### 10h — Registro de movimientos e historial

- [x] Borde de la tinta blanca casi imperceptible: se siente el contraste con el ámbar sin que se note el borde (`AppTokens.onBrandShadows` de 0,6 a 0,35 dp y `onBrandOutline` al 60 %; el blanco sigue sobre 6:1 contra su borde).
- [x] Caja del monto (`AmountBox`): cuadrícula de ancho completo en el color de la marca, con el monto centrado en tinta blanca, el resultado de las operaciones debajo, el ícono de la cuenta y su moneda a la izquierda y el borrar a la derecha. Tocar la cuenta despliega un menú de cuentas en el color de la marca, con scroll si son muchas (sale el campo *Account* del formulario).
- [x] La fecha va arriba del monto, pequeña y centrada, en formato largo con el día de la semana (*Tuesday, December 1*); hoy por defecto.
- [x] Campos anchos con ícono: entidad (tienda), nota (pluma), deuda, pendiente y pilar; *Starts period* con bandera.
- [x] Barra superior: flecha de regresar en lugar de la X y el tipo de movimiento como título (*New expense*, *New income*, *Expense*, *Income*, *New transfer*). El ícono de repetir arriba a la derecha guarda el movimiento y abre el formulario de recurrentes ya existente, precargado con él (*Save and make recurring*); al cerrarlo se vuelve al Home. Reemplaza a *Make recurring*, que solo existía al editar.
- [x] La categoría pasa de la barra superior a un recuadro ancho bajo el teclado, con su ícono y nombre, que la cambia (el formulario depende de ella, así que no se deja para el final); *Save* queda a su derecha, bajo la columna de operaciones.
- [x] Teclado: la tecla `=` resuelve las operaciones y el borrar se muda a la caja del monto. Teclas con borde del color de la marca y operadores teñidos con él.
- [x] Transferencias con la misma distribución: la caja lleva la cuenta de origen; si las monedas difieren, una segunda caja con lo recibido; *To* como campo con ícono y su categoría en el recuadro de abajo.
- [x] Montos de las listas con el código de la moneda pequeño delante (`MoneyText`, *COP 5.500*): filas y días del historial, vista por categoría, detalle de cuenta, deudas y entidades.
- [x] Borrar desde el historial: dejar presionada una fila la selecciona (resaltada) y la barra del Home cambia a ← y papelera, con confirmación (`HistorySelectionCubit`). Con una fila seleccionada, tocar otra cambia la selección; *Atrás* o la flecha la sueltan antes de cerrar el historial.

### 10i — Registro en una sola pantalla

La grilla de categorías deja de ser un paso aparte: el cambio de pantalla era lo que se sentía lento, no los toques.

- [x] Los botones − y + abren directo el formulario; desaparecen la ruta `/entry` y `CategoryGridPage`. La dona y *Pay* siguen abriéndolo con su categoría o deuda.
- [x] Sin categoría, el formulario abre con la fecha, la caja del monto y, en el lugar del teclado, la grilla (`EntryCategoryGrid`): buscador de categorías, entidades y deudas, y cuadros con borde ámbar, ícono de línea y nombre en su color. La categoría actual va resaltada.
- [x] Tocar una categoría baja el telón: el teclado y los campos de la categoría suben en su lugar (`AnimatedSwitcher` con deslizamiento), ya prellenados. La categoría trae la cuenta de su último movimiento (salvo que el usuario haya elegido una, o que cambie la moneda de un monto ya escrito) y su entidad (si no hay una escrita). Una entidad de la búsqueda trae categoría, cuenta y último monto; una deuda, su categoría de pago y su cuota.
- [x] El recuadro de categoría bajo el teclado vuelve a subir la grilla en el lugar del teclado (adiós a la ventana con la lista). *Atrás* o tocar la caja del monto devuelven el teclado.
- [x] Monto primero: tocar la caja del monto con la grilla abierta muestra el teclado; *Save* sin categoría sube la grilla con *Choose a category to save* y la categoría elegida guarda en ese toque, salvo que todavía pida algo (préstamos y pagos de deudas), en cuyo caso muestra sus campos.
- [x] Cuadro *+ Add* al final de la grilla: crea una categoría del tipo y vuelve con ella elegida.
- [x] Categoría base *Other income* (`CategoryRole.otherIncome`), contraparte de *Uncategorized* en los ingresos y destino por defecto al borrar una categoría de ingreso. Reemplaza a *Extra income* (personalizada, borrable) en instalaciones nuevas; `CategoriesSeed.ensureCore` la agrega al abrir la app en instalaciones existentes, sin cambio de esquema.

- [x] Retroalimentación en el teléfono:
  - Caja del monto más baja: de 104 a 84 dp. El lado de la cuenta se encoge con texto grande.
  - Borde de la tinta blanca en un ámbar oscuro opaco del matiz de la marca, `#875A06` (blanco 6,0:1). El negro translúcido se mezclaba con el ámbar en un oliva turbio.
  - Centrado vertical medido sobre la tinta, con Roboto Flex, en todas las vistas:
    - Un ícono de prefijo ya no hace más alto el campo, porque el texto, alineado arriba, quedaba 8,5 dp por encima del ícono. Se arregla en el tema (`prefixIconConstraints`) y cubre el buscador del registro y el de entidades.
    - Los campos del registro usan *hint* en vez de etiqueta flotante: el ícono queda alineado con el valor y no entre la etiqueta y el valor.
    - Los desplegables y el calendario de la fecha llevan su ícono corrido lo medido.
    - El residuo de ~0,8 dp entre íconos de 24 dp y texto de 16 px es de las métricas de la fuente y es el mismo de Material. No se corrige: bajar todo el texto descentraría los textos que van solos, como las teclas.
- [x] Balance por periodo con *Carry over* (RF-17):
  - El Balance es el del periodo en pantalla: lo que tienen al final del periodo las cuentas incluidas en el Balance, con la moneda y el filtro activos. Antes era el saldo de hoy, igual en todos los periodos.
  - El *Carry over* es lo que tenían al empezar el periodo, junto con el saldo de apertura de las cuentas abiertas hasta su final. Así, *Carry over* más los movimientos del periodo da el Balance.
  - Se calcula en memoria (`homeBalance`), sin movimientos guardados ni cambio de esquema; editar un periodo viejo corrige todos los siguientes. El Home deja de leer `watchBalances`.
  - En el historial es una fila sin movimiento detrás:
    - Por día va en el primer día del periodo y suma a su contador y a su balance.
    - Por categoría encabeza *Income*, o *Expenses* si es negativo, sin porcentaje.
  - Los totales del centro de la dona siguen siendo solo los ingresos y gastos del periodo.
  - Interruptor *Carry over* en Settings → Balance → *Advanced*, prendido por defecto y escondido porque no es el uso pensado. Apagado, cada periodo arranca de cero: el Balance son solo sus movimientos, sin saldos de apertura. Columna `settings.carry_over` agregada al esquema 1 sin migración, porque aún no hay instalaciones con datos que conservar.
- [x] Con el historial abierto, deslizarlo a los lados cambia de periodo como en el Home. `PeriodPageView` sin franja de fechas, sincronizado con el de la página por `index`.

### 10j — Temas de color y microinteracciones

Retroalimentación de usuarios: el ámbar con crema se veía antiguo. Propuesta de paletas comparadas sobre la distribución real antes de tocar código.

- [x] Selector de tema en Settings → *Appearance*: **Sumi** (por defecto), **Ai**, **Fuji** y **Urushi**, cada uno claro y oscuro (`AppPalette`, `AppPalettes`). Columna `settings.palette` en el esquema 1 sin migración (sin instalaciones con datos que conservar). El grupo del menú rápido pasa de *Theme* a *Mode*.
- [x] `AppTokens` por paleta, con barra, tinta de barra, nombre y líneas de marca propios (`bar`, `onBar`, `mark`, `brandLine`). Adiós al borde de la tinta (`onBrandShadows`): cada tinta pasa 4,5:1 sola. Los contenedores de Material (menús, diálogos, cajones) salen de los neutros de la paleta, no de la semilla. Splash con el fondo de Sumi.
- [x] Nombre de la app: *Kakeibo* en la barra, el lanzador, las tareas recientes y los recordatorios. *Saisho* queda solo en el identificador del paquete.
- [x] Ícono nuevo: un ensō dorado (círculo de un trazo de pincel) que dibuja una moneda con agujero cuadrado, sobre la tinta de Sumi, con su versión temática; el splash lo usa sobre un círculo de tinta.
- [x] Líneas guía de la dona hasta el borde del círculo del ícono (`DonutGeometry.iconRadius`); el porcentaje va del lado contrario a la línea.
- [x] Microinteracciones breves: el cambio de tema o modo se funde (280 ms, `AppTheme.animation`); los totales y el Balance cambian con un fundido corto (`ValueChange`, 200 ms) y la píldora sigue su ancho; los botones − ⇄ + se hunden al presionarlos.

## Fase 10k — Beta pública 0.2.0

El estado actual (antes de Google) es usable. Se publica como beta gratuita y de código abierto, sin Play Store: el APK va en **GitHub Releases** del repo y el Portfolio enlaza a la descarga. Detalle y razones en la nota *Stack técnico* del vault, sección "Distribución".

- [x] Keystore de release (sección "Firma de release" abajo): generado y guardado fuera del repo, con respaldo; `android/key.properties` apunta a él. Huellas SHA-1 y SHA-256 en la nota *Stack técnico* del vault (las usa la fase 11).
- [x] `make build-apk`: dos APK firmados en `build/release/`, `kakeibo-<versión>-arm64-v8a.apk` (casi todos los teléfonos actuales, más liviano) y `kakeibo-<versión>-universal.apk` (respaldo). Falla si no existe `android/key.properties`, para no publicar con la clave de debug. Verificado con `apksigner verify --print-certs`.
- [x] Congelar `schemaVersion = 1`: desde la beta hay datos de otras personas. Se quitó `make db-schema-reset`; una prueba compara la huella de `drift_schema_v1.json` y falla si cambia. Todo cambio de esquema sube `schemaVersion`, corre `make db-schema` y agrega su migración con prueba.
- [x] Versión `0.2.0+2` en `pubspec.yaml`.
- [x] Tag `v0.2.0` sobre `main`, release marcada como *pre-release* con notas de la versión y los dos APK adjuntos.
- [x] README: sección de instalación (enlace a la última release, permitir apps de origen desconocido, aviso de Play Protect).
- [x] Portfolio (`~/Docs/Repositorio/personal/Portfolio`): tarjeta del proyecto con enlace a `https://github.com/Saisho137/saisho_kakeibo/releases/latest`.

### Firma de release

- Se genera una sola vez con `keytool` (JDK): `keytool -genkeypair -v -keystore <ruta-privada>/<archivo>.jks -storetype PKCS12 -keyalg RSA -keysize 4096 -validity 10000 -alias <alias>`. La ubicación del archivo y su contraseña no se anotan en el repo.
- `android/key.properties` (ignorado por git) apunta al archivo: `storeFile`, `storePassword`, `keyAlias`, `keyPassword`. Sin ese archivo, `build.gradle.kts` firma el release con la clave de debug, que **no sirve para publicar**.
- Android solo instala una actualización firmada con la misma clave que la versión instalada. **Perder el keystore o su contraseña** obliga a desinstalar para actualizar, y desinstalar borra la base local. Si se filtra, otro podría firmar un APK que se instale encima del nuestro.
- Cada release sube el `versionCode` (el `+N` del `pubspec.yaml`); Android rechaza instalar uno igual o menor.

## Fase 10l — Manrope y manual de usuario

- [x] Manrope reemplaza a Roboto Flex en toda la app (165 KB frente a 1.787 KB). Montos, títulos y teclado en semibold; cifras de ancho fijo en todos los estilos, definidas en `AppTypography.textTheme`.
- [x] Centrado medido de nuevo sobre la tinta: el calendario de la fecha ya no necesita desfase; los desplegables conservan el suyo.
- [x] Manual de usuario en `docs/user-manual.md`, base del tutorial inicial (FA-08). No menciona las secciones *Advanced* de Settings.
- [x] Versión `0.3.0+3`, publicada en GitHub Releases con los dos APK firmados.

## Fase 10m — Tutorial inicial (FA-08)

- [x] Recorrido sobre el Home real: bienvenida, 9 pasos con foco y un cierre que invita a registrar el primer gasto. *Next* pasa cualquier paso, *Skip tutorial* sale de todo y el atrás del sistema vuelve al paso anterior. No crea datos.
- [x] Implementación propia en `features/tutorial`, sin librería: `showcaseview` y `tutorial_coach_mark` usan `flutter/material.dart`, cuyo `Theme` no es el de `material_ui`, y no atienden la opción de quitar animaciones.
- [x] Esquema 2: `settings.tutorial_seen`. Quien actualiza queda con el tutorial visto; una base nueva empieza sin verlo. Migración con prueba, verificada en un emulador sobre la 0.3.0 publicada.
- [x] Settings → Help → *Repeat the tutorial*.
- [x] Versión `0.4.0+4`, publicada en GitHub Releases con los dos APK firmados.

## Fase 11 — Respaldo en archivo

- [x] Settings → Backup → *Export backup*: snapshot con `VACUUM INTO` y zip con manifiesto (versión, esquema, fecha), guardado con el selector de Android (`flutter_file_dialog`, sin permisos).
- [x] *Import backup*: valida formato, esquema, integridad, referencias y que cada fila se pueda leer; migra respaldos viejos y rechaza los de una versión más nueva. Muestra fecha y contenido antes de reemplazar.
- [x] El reemplazo ocurre en una sola transacción: si falla, quedan los datos actuales. Después, la app se reinicia por dentro (`App.restart`) para no mezclar datos viejos y nuevos.
- [x] *Export movements to CSV*, solo de salida. Con coma decimal separa columnas con punto y coma.
- [x] Fecha del último respaldo y recordatorio mensual opcional (apagado por defecto) en Settings → Backup. Esquema 3: agrega `settings.last_backup` y `settings.backup_reminder`, y quita `settings.backups_to_keep`, que era solo para Drive.
- [x] Descartados del MVP el inicio de sesión con Google y el respaldo en Drive (2026-12-25): fuera `google_sign_in`, `googleapis`, `extension_google_sign_in_as_googleapis_auth` y `workmanager`. Drive queda como un destino más del selector de archivos.
- [x] Drive como destino del respaldo, confirmado en un teléfono (2026-12-25).

## Fase 12 — Release 1.0.0

- [x] Firma de release con `android/key.properties` (hecha en la fase 10k; misma clave).
- [x] Ícono definitivo: el ensō dorado de la fase 10j. Falta su PNG de 512 × 512 solo si se publica en una tienda.
- [x] Licencia PolyForm Strict 1.0.0: uso personal, sin distribución ni cobrando ni gratis, con permisos adicionales para llevar las finanzas propias, compilar para uno mismo y proponer cambios. `CONTRIBUTING.md` incluye la cesión de los aportes; pantalla de licencias en Settings → About, con las de las fuentes y los paquetes.
- [x] README con capturas y cómo compilarla sin claves (probado en un clon limpio); `PRIVACY.md`, `SECURITY.md`, `CONTRIBUTING.md` y plantillas de issues.
- [x] El release bloquea el permiso de internet en su manifiesto, para que ninguna dependencia lo agregue.
- [x] Release automático (`.github/workflows/release.yml`): cada push a `main` con una versión sin tag deja un borrador con los APK firmados y verificados, y las notas de `CHANGELOG.md`. Publicar el borrador crea el tag.
- [x] Clave de firma en los secretos del entorno `release` de GitHub.
- [x] Fuera los restos del arquetipo: `tool/rename_app.dart` y `API_BASE_URL`.
- [x] Migraciones desde los esquemas 1 y 2, con pruebas; actualización 0.4.0 → 1.0.0 en el emulador sin perder datos.
- [x] Instalar en el teléfono el APK del borrador: conservó los datos.
- [ ] Prueba con datos reales del primer mes. Respaldo hecho en el teléfono; la restauración solo se ha probado en el emulador.
- [x] Versión `1.0.0+5`, publicada desde el borrador el 2026-12-25 (tag `v1.0.0`).

---

## Pendientes técnicos transversales

Seguimiento detallado en la nota *Stack técnico* del vault, sección "Pendientes y revisiones técnicas".

- [x] Proteger `main` en GitHub exigiendo la CI.
- [x] Validar `fl_chart` con `material_ui` (fase 9).
- [ ] Sincronizar mejoras útiles con el arquetipo (remoto `archetype`).

## Fuera del MVP (no planificado aquí)

FA-01 extractos de Bancolombia · FA-02 sincronizar con Google Sheets · FA-03 importar CSV de Monefy · FA-04 bloqueo con biometría · FA-05 internacionalización · FA-06 comprobantes adjuntos · FA-07 agregar o quitar pilares · FA-09 respaldo automático en Google Drive.
