# Brief de diseño para Google Stitch — Inventario San José

Documento para rediseñar la interfaz con **Google Stitch** (stitch.withgoogle.com).
Dirección elegida: **clínico, limpio y confiable**. Marca: **azul institucional #1A237E**.

> La app está hecha en **Flutter (Web/PWA)**. Stitch genera diseño visual (y HTML/CSS
> o export a Figma), no código Flutter. El resultado se usa como **guía visual**: yo
> lo traduzco a `ThemeData` y widgets. Por eso el valor está en el *look*, el layout,
> la jerarquía y los estados — no en el código que Stitch produzca.

---

## 1. Cómo usar este brief en Stitch

1. Entra a **stitch.withgoogle.com** e inicia un proyecto (modo *Standard* rinde más
   generaciones gratis; *Experimental* da más control pero gasta más).
2. Pega el **Prompt de tema global** (sección 4) como primer mensaje para fijar estilo.
3. Genera **una pantalla a la vez** con los prompts de la sección 5. Indica si quieres
   **móvil** o **escritorio/web** (Stitch los trata por separado; esta app necesita
   ambos — genera cada pantalla en las dos anchuras).
4. Itera con instrucciones cortas ("haz las tarjetas más aireadas", "más contraste en
   la alerta de stock").
5. Exporta a Figma o copia el HTML/CSS y compártemelo; yo lo llevo a Flutter.

**Tip de idioma:** Stitch tiende a traducir al inglés. Añade al final de cada prompt:
*"Mantén TODOS los textos de la interfaz en español, exactamente como se indican."*

---

## 2. Qué es el producto (contexto para la IA)

App de **inventario para clínicas**. Reemplaza un sistema viejo abandonado. Se vende
como producto a varias clínicas (multi-cliente). Se usa **en el móvil dentro del
almacén** y **en la PC de administración** — es una PWA instalable, así que el diseño
debe verse bien en teléfono y en escritorio.

Núcleo funcional: llevar el **stock de insumos** (guantes, jeringas, gasas…), registrar
**entradas y salidas** de material por área de la clínica, avisar cuando algo está
**bajo stock**, y sacar **reportes**. Todo por clínica y por rol.

Sensación que debe transmitir: **orden, seguridad, confianza clínica**. Nada de ruido
visual; mucho aire; datos legibles de un vistazo; que un recepcionista o un almacenista
lo entienda sin capacitación.

---

## 3. Usuarios y roles

- **Administrador**: ve todo el menú. Gestiona insumos, proveedores, áreas y usuarios;
  registra movimientos en cualquier área; genera reportes; ajusta stock por conteo físico.
- **Empleado**: menú reducido (Inicio, Insumos, Movimientos). Solo registra
  movimientos **en su propia área**. No ve administración.

El diseño debe dejar claro el rol (p. ej. etiqueta/《chip》de rol, avatar distinto) y
ocultar limpiamente lo que un empleado no puede hacer.

---

## 4. Prompt de tema global (pégalo primero en Stitch)

```
Estoy diseñando una app web y móvil (PWA) de inventario para clínicas médicas, llamada
"Inventario San José". Estilo: clínico, limpio, profesional y confiable — mucho espacio
en blanco, tarjetas suaves, jerarquía clara, datos muy legibles. Nada recargado.

Sistema de color (Material 3, modo claro y oscuro):
- Primario (marca): #1A237E (azul índigo profundo). Úsalo en encabezados, botones
  principales, elementos de navegación activos.
- Contenedor primario claro: #E8EAF6 con texto #1A237E.
- Acento secundario (clínico): teal #00838F para resaltar datos y acciones secundarias.
- Fondo claro: #F5F6FA. Tarjetas: #FFFFFF. Bordes/divisores: #E2E5EC.
- Texto: principal #1A1C22, secundario #5A6072, deshabilitado #9AA0AE.
- Semántica de movimientos y estados:
  · Entrada / positivo: verde #2E7D32 sobre #E6F4EA.
  · Salida / negativo: rojo #C62828 sobre #FDECEA.
  · Ajuste / informativo: teal #00838F sobre #E0F4F6.
  · Alerta de stock bajo: ámbar #B45309 sobre #FEF3C7 (advertencia, distinta del rojo).
- Modo oscuro: fondo #12141C, superficies #1A1D29, elevado #222633, texto #E5E7EE;
  el azul de marca se aclara a #8C9EFF para que contraste sobre oscuro.

Tipografía: "Inter" (o similar humanista sans). Titulares semibold, cuerpo regular,
números de stock con cifras tabulares. Tamaños aprox.: display 28, título 20,
sección 16, cuerpo 14, etiqueta 12.

Formas: esquinas redondeadas (tarjetas 16px, botones e inputs 12px, chips y avatares
circulares). Sombras muy suaves (desenfoque 8px, azul 20/30/80 al 6%). Espaciado
generoso (múltiplos de 8; padding de tarjeta 16–20).

Iconografía: estilo "outlined" (Material Symbols outlined), trazo fino.

Idioma de la interfaz: ESPAÑOL. Mantén todos los textos exactamente como se indican.
```

---

## 5. Prompts por pantalla

> En cada uno indica a Stitch la anchura (móvil o escritorio). Donde digo "reutiliza el
> tema", asume el bloque de la sección 4.

### 5.0 Estructura de navegación (shell)
```
Diseña la estructura de navegación de la app, reutilizando el tema.
- ESCRITORIO: barra lateral de navegación (NavigationRail) a la izquierda, con logo
  arriba y estos destinos con icono outlined y etiqueta: "Inicio", "Insumos",
  "Movimientos", "Proveedores", "Áreas", "Usuarios", "Reportes". El destino activo
  resaltado en azul #1A237E. Arriba a la derecha: nombre del usuario y botón "Cerrar sesión".
- MÓVIL: AppBar con título de la sección, menú lateral (drawer) con los mismos destinos,
  y el nombre de usuario + cerrar sesión. Para un empleado, muestra SOLO "Inicio",
  "Insumos" y "Movimientos".
Estilo sobrio y clínico. Textos en español.
```

### 5.1 Inicio de sesión (Login)
```
Pantalla de login centrada, reutilizando el tema. Tarjeta blanca centrada (máx ~380px de
ancho) con: logo/emblema de clínica arriba, título "Inventario San José", campo "Correo
electrónico" (icono sobre) y campo "Contraseña" con icono de ojo para mostrar/ocultar, y
un botón primario ancho "Iniciar sesión". Fondo limpio con un sutil degradado azul muy
tenue. Debe verse bien en móvil y escritorio. Muestra también el estado de error
(mensaje "Correo o contraseña incorrectos." en un snackbar rojo). Textos en español.
```

### 5.2 Cambio de contraseña obligatorio
```
Pantalla simple centrada, reutilizando el tema, para forzar el cambio de contraseña en
el primer acceso. Título "Cambia tu contraseña", un texto explicativo corto ("Por
seguridad debes definir una contraseña nueva antes de continuar."), campos "Contraseña
nueva" y "Confirma la contraseña", y botón primario "Guardar y continuar". AppBar con
botón "Cerrar sesión". Tono tranquilizador, no alarmante. Español.
```

### 5.3 Inicio / Dashboard
```
Pantalla de inicio (dashboard) de inventario, reutilizando el tema. Arriba, una fila de
4 tarjetas de estadística (KPIs), cada una con icono outlined, número grande y etiqueta:
"Insumos activos", "Bajo stock" (resáltala en ámbar cuando hay alertas), "Movimientos
(24 h)", "Proveedores". Debajo, sección "Alertas de stock": lista de tarjetas de insumos
con stock bajo, cada tarjeta con icono de advertencia ámbar, nombre del insumo, proveedor,
y a la derecha un texto tipo "8 / mín 20" en color de alerta. Incluye un estado vacío
amable ("Sin alertas: todo el stock está sano."). En escritorio las 4 KPIs van en fila;
en móvil se apilan en 2x2. Español.
```

### 5.4 Insumos — listado
```
Pantalla de listado de insumos, reutilizando el tema. Barra de búsqueda arriba ("Buscar
insumo"). Lista de tarjetas; cada tarjeta muestra: a la izquierda un avatar circular con
el número de stock (verde/azul normal, rojo si está bajo mínimo), el nombre del insumo,
una segunda línea con "descripción · proveedor", y a la derecha un menú de tres puntos
(Editar, Desactivar) visible solo para administrador. Botón flotante extendido azul
"Nuevo insumo" (solo admin). Incluye estado vacío y un esqueleto de carga. Español.
```

### 5.5 Insumo — formulario (diálogo)
```
Diálogo modal para crear/editar un insumo, reutilizando el tema. Título "Nuevo insumo".
Campos: "Nombre *", "Descripción", "Unidad (caja, pieza...)", y en una fila "Stock
mínimo *" y "Stock inicial" (este último solo al crear). Un desplegable "Proveedor" (con
opción "Sin proveedor"). Botones "Cancelar" y "Crear/Guardar". Compacto y ordenado, con
buena validación visual. Español.
```

### 5.6 Movimientos — listado
```
Pantalla de historial de movimientos de stock, reutilizando el tema. Arriba una fila de
filtros: un chip de rango de fechas ("Todas las fechas" / rango elegido) y chips de tipo
"Entrada", "Salida", "Ajuste" (seleccionables), más un botón para limpiar filtros. Lista
de tarjetas de movimiento; cada una con: avatar/icono según tipo (entrada = flecha abajo
verde, salida = flecha arriba roja, ajuste = icono de herramienta teal), título
"<Tipo> · <insumo>", subtítulo "fecha y hora · área · usuario · observaciones", y a la
derecha la cantidad con signo (+/-) en el color del tipo, en negrita. Botón flotante
extendido "Registrar". Estado vacío "Sin movimientos.". Español.
```

### 5.7 Registrar movimiento (diálogo)
```
Diálogo modal para registrar un movimiento de stock, reutilizando el tema. Un control
segmentado arriba: "Entrada" / "Salida" (con iconos de flecha). Desplegable "Insumo *"
que muestra el nombre y el stock actual de cada insumo. Desplegable "Área *" (para
administrador; para empleado, el área aparece fija e informativa, no editable). Campo
"Cantidad *" numérico y campo "Observaciones". Botones "Cancelar" y "Registrar". Diseño
claro y rápido de usar con una mano en el móvil. Español.
```

### 5.8 Proveedores — listado + formulario
```
Pantalla de proveedores (solo administrador), reutilizando el tema. Lista de tarjetas
con icono de camión, nombre del proveedor, subtítulo "teléfono · dirección", y un
interruptor (switch) activo/inactivo a la derecha; tocar la tarjeta abre edición. Botón
flotante "Nuevo proveedor". Incluye el diálogo de formulario con campos "Nombre *",
"Teléfono" y "Dirección", y botones "Cancelar"/"Guardar". Español.
```

### 5.9 Áreas — listado
```
Pantalla de áreas de la clínica (solo administrador), reutilizando el tema. Lista simple
de tarjetas con icono de edificio, nombre del área y un interruptor activo/inactivo;
tocar abre un diálogo pequeño para renombrar. Botón flotante "Nueva área" que abre un
diálogo con un solo campo "Nombre". Muy limpio y minimalista. Español.
```

### 5.10 Usuarios — listado + formulario (admin)
```
Pantalla de gestión de usuarios (solo administrador), reutilizando el tema. Lista de
tarjetas; cada una con avatar (icono de escudo para administrador, persona para
empleado), nombre (marca "(tú)" en el usuario actual), subtítulo "correo · rol · área ·
estado", y un menú de tres puntos con "Editar", "Restablecer contraseña", "Desactivar/
Reactivar". Botón flotante "Nuevo usuario". Incluye el diálogo de alta con campos
"Nombre completo *", "Correo *", "Contraseña temporal *" (con nota "Deberá cambiarla en
su primer acceso"), desplegable "Rol *" (Administrador/Empleado) y, si es empleado,
desplegable "Área *". Español.
```

### 5.11 Reportes
```
Pantalla de generación de reportes, reutilizando el tema. Tarjeta centrada con título
"Generar reporte" y un grupo de opciones (radio): "Inventario actual", "Insumos bajo
stock", "Movimientos por rango de fechas". Si se elige movimientos, aparece un selector
de rango de fechas. Abajo, dos botones grandes lado a lado: "PDF" (primario, icono de
PDF) y "CSV (Excel)" (tonal, icono de tabla), con una barra de progreso mientras genera.
Sobrio y directo. Español.
```

---

## 6. Reglas transversales para todas las pantallas

- **Responsive**: móvil (una columna, FAB, drawer) y escritorio (rail lateral, contenido
  con ancho máximo cómodo, tarjetas en cuadrícula donde aplique).
- **Modo claro y oscuro** (ambos definidos en el tema).
- **Estados siempre visibles**: cargando (esqueleto o spinner), vacío (mensaje amable),
  error (mensaje + botón "Reintentar"). No dejar pantallas "muertas".
- **Accesibilidad**: contraste AA, objetivos táctiles ≥ 44px, no comunicar solo por
  color (el stock bajo lleva icono + texto, no solo rojo).
- **Consistencia**: mismos componentes (tarjeta de lista, chip de filtro, FAB, diálogo)
  reutilizados en todas las secciones.

---

## 7. Lo que NO debe cambiar (para que el rediseño encaje con el backend)

Son datos/contratos ya construidos; el diseño puede reordenarlos pero no inventar otros:

- Entidades y campos: insumos (nombre, descripción, unidad, stock, stock mínimo,
  proveedor, activo), movimientos (tipo entrada/salida/ajuste, cantidad, fecha, insumo,
  área, usuario, observaciones), proveedores, áreas, usuarios (nombre, correo, rol, área).
- Roles: administrador y empleado, con las restricciones descritas.
- Textos de acciones clave (los botones y etiquetas en español de arriba).

---

## 8. Qué haré yo con el resultado

Cuando tengas los diseños de Stitch (Figma o capturas/HTML), yo:
1. Extraigo tokens (colores, tipografía, radios, sombras) y actualizo `lib/core/theme.dart`.
2. Ajusto los widgets de cada pantalla a la nueva composición.
3. Empaqueto la tipografía elegida como asset local (sin descargas en runtime).
4. Verifico `flutter analyze`, tests y `flutter build web`, y lo vemos corriendo.
```
```
```
