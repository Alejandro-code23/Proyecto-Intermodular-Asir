# 3. Desarrollo

Este documento recoge el **diseño funcional y modelo de datos** (Punto 2), la **organización del desarrollo colaborativo** (Punto 4) y la **planificación inicial en Trello** (Punto 5) correspondientes a la fase de análisis y diseño técnico.

---

## 3.1. Módulos principales del sistema

La plataforma se organiza en nueve módulos funcionales coherentes con los requisitos y perfiles definidos:

| Módulo | Acceso | Descripción |
| :--- | :--- | :--- |
| **1. Acceso público por comunidad** | Externo (sin login) y autenticados | Punto de entrada directo mediante enlace propio de cada comunidad (ej. `/comunidad/mirasol`) que muestra el tablón de anuncios públicos. |
| **2. Autenticación y sesión** | Vecino, Presidente, Administrador | Inicio de sesión (`login`), validación de contraseña cifrada, mantenimiento de sesión y cierre de sesión (`logout`). |
| **3. Tablón de anuncios** | Externo (solo públicos) / Autenticados (todos) | Publicación y consulta de avisos oficiales diferenciados en `público` e `interno`. |
| **4. Reservas de zonas comunes** | Vecino, Presidente, Administrador | Consulta de disponibilidad y reserva por franjas horarias de **pista de pádel**, **piscina** y **sala social**, bloqueando solapamientos. |
| **5. Partes de incidencias** | Vecino, Presidente, Administrador | Alta de incidencias en texto (título, descripción, ubicación) y seguimiento de estado (`abierta`, `en_proceso`, `resuelta`) con respuesta de gestión. |
| **6. Aviso de reuniones** | Vecino, Presidente, Administrador | Convocatorias de juntas con fecha, hora, lugar y orden del día. |
| **7. Documentos clave** | Vecino, Presidente, Administrador | Repositorio en formato **PDF** clasificado en `acta`, `factura`, `presupuesto` y `normativa`. |
| **8. Zona de contactos** | Vecino, Presidente, Administrador | Directorio con teléfonos, correos y horarios de presidencia, administración de fincas, mantenimiento y emergencias. |
| **9. Administración de vecinos y multicomunidad** | Presidente (su comunidad) / Administrador (todas) | Gestión de viviendas (`portal`, `piso_puerta`, `num_personas`), altas/bajas/edición de vecinos, traspaso del rol de **Presidente** (exclusivo del Administrador) y gestión de múltiples comunidades. |

---

## 3.2. Diagrama de casos de uso

```mermaid
flowchart LR
    EXT["Usuario Externo"]
    VEC["Vecino / Propietario"]
    PRE["Presidente"]
    ADM["Administrador"]

    UC1["Ver anuncios públicos por enlace de comunidad"]
    UC2["Iniciar y cerrar sesión (Login / Logout)"]
    UC3["Consultar anuncios internos, reuniones y contactos"]
    UC4["Descargar documentos clave (PDF)"]
    UC5["Reservar zonas comunes (Pádel, Piscina, Sala social)"]
    UC6["Crear y consultar partes de incidencias (texto)"]
    UC7["Publicar anuncios, reuniones y contactos"]
    UC8["Subir y gestionar documentos PDF"]
    UC9["Actualizar estado y respuesta de incidencias"]
    UC10["Gestionar vecinos y viviendas (alta, baja, edición)"]
    UC11["Gestionar múltiples comunidades"]
    UC12["Asignar o traspasar rol de Presidente"]

    EXT --> UC1

    VEC --> UC1
    VEC --> UC2
    VEC --> UC3
    VEC --> UC4
    VEC --> UC5
    VEC --> UC6

    PRE -.->|"Hereda permisos"| VEC
    PRE --> UC7
    PRE --> UC8
    PRE --> UC9
    PRE --> UC10

    ADM -.->|"Hereda permisos por comunidad"| PRE
    ADM --> UC11
    ADM --> UC12
```

---

## 3.3. Modelo Entidad-Relación (E-R)

El modelo de datos soporta múltiples comunidades gestionadas por administradores, viviendas identificadas por portal y piso/puerta, control de acceso por roles, reservas sin solapamiento por zona/fecha/franja y gestión integral de anuncios, reuniones, incidencias, documentos PDF y contactos.

```mermaid
erDiagram
    COMUNIDADES ||--o{ VIVIENDAS : "tiene"
    COMUNIDADES ||--o{ ZONAS_COMUNES : "dispone_de"
    COMUNIDADES ||--o{ ANUNCIOS : "publica"
    COMUNIDADES ||--o{ REUNIONES : "convoca"
    COMUNIDADES ||--o{ DOCUMENTOS : "almacena"
    COMUNIDADES ||--o{ INCIDENCIAS : "registra"
    COMUNIDADES ||--o{ CONTACTOS : "incluye"
    COMUNIDADES ||--o{ ADMIN_COMUNIDADES : "gestionada_por"

    VIVIENDAS ||--o{ USUARIOS : "residen"
    VIVIENDAS ||--o{ RESERVAS : "realiza"

    USUARIOS ||--o{ ADMIN_COMUNIDADES : "administra"
    USUARIOS ||--o{ RESERVAS : "solicita"
    USUARIOS ||--o{ INCIDENCIAS : "abre"
    USUARIOS ||--o{ ANUNCIOS : "redacta"
    USUARIOS ||--o{ REUNIONES : "crea"
    USUARIOS ||--o{ DOCUMENTOS : "sube"

    ZONAS_COMUNES ||--o{ RESERVAS : "se_reserva_en"

    COMUNIDADES {
        int id_comunidad PK
        varchar nombre
        varchar slug UK
        varchar direccion
        int num_portales
        int num_viviendas
        datetime fecha_alta
    }

    VIVIENDAS {
        int id_vivienda PK
        int id_comunidad FK
        varchar portal
        varchar piso_puerta
        int num_personas
    }

    USUARIOS {
        int id_usuario PK
        int id_vivienda FK
        varchar nombre
        varchar apellidos
        varchar email UK
        varchar password_hash
        enum rol
        boolean activo
        datetime fecha_creacion
    }

    ADMIN_COMUNIDADES {
        int id_usuario PK,FK
        int id_comunidad PK,FK
    }

    ZONAS_COMUNES {
        int id_zona PK
        int id_comunidad FK
        varchar nombre
        text descripcion
        int aforo_maximo
        boolean activa
    }

    RESERVAS {
        int id_reserva PK
        int id_zona FK
        int id_usuario FK
        int id_vivienda FK
        date fecha
        time hora_inicio
        time hora_fin
        enum estado
        datetime fecha_creacion
    }

    INCIDENCIAS {
        int id_incidencia PK
        int id_comunidad FK
        int id_usuario FK
        varchar titulo
        text descripcion
        varchar ubicacion
        enum estado
        text respuesta
        datetime fecha_creacion
        datetime fecha_actualizacion
    }

    ANUNCIOS {
        int id_anuncio PK
        int id_comunidad FK
        int id_autor FK
        varchar titulo
        text contenido
        enum visibilidad
        datetime fecha_publicacion
    }

    REUNIONES {
        int id_reunion PK
        int id_comunidad FK
        int id_creador FK
        varchar titulo
        text orden_del_dia
        varchar lugar
        datetime fecha_hora
        datetime fecha_creacion
    }

    DOCUMENTOS {
        int id_documento PK
        int id_comunidad FK
        int id_subido_por FK
        varchar titulo
        enum categoria
        varchar ruta_archivo
        datetime fecha_subida
    }

    CONTACTOS {
        int id_contacto PK
        int id_comunidad FK
        varchar nombre
        varchar cargo_servicio
        varchar telefono
        varchar email
        varchar horario
    }
```

---

## 3.4. Modelo relacional

A continuación se especifican las tablas relacionales con sus claves primarias (**PK**), claves foráneas (**FK**) y restricciones clave:

1. **`comunidades`**
   - **PK:** `id_comunidad` (`INT AUTO_INCREMENT`)
   - **Atributos:** `nombre` (`VARCHAR(120) NOT NULL`), `slug` (`VARCHAR(80) NOT NULL UNIQUE`), `direccion` (`VARCHAR(200)`), `num_portales` (`INT`), `num_viviendas` (`INT`), `fecha_alta` (`DATETIME DEFAULT CURRENT_TIMESTAMP`).
   - *Nota:* El campo `slug` permite el acceso directo por enlace a cada comunidad (por ejemplo, `/comunidad/mirasol`).

2. **`viviendas`**
   - **PK:** `id_vivienda` (`INT AUTO_INCREMENT`)
   - **FK:** `id_comunidad` -> `comunidades(id_comunidad)` (`ON DELETE CASCADE`)
   - **Atributos:** `portal` (`VARCHAR(20) NOT NULL`), `piso_puerta` (`VARCHAR(20) NOT NULL`), `num_personas` (`INT NOT NULL DEFAULT 1`).
   - **Restricción:** `UNIQUE (id_comunidad, portal, piso_puerta)`.

3. **`usuarios`**
   - **PK:** `id_usuario` (`INT AUTO_INCREMENT`)
   - **FK:** `id_vivienda` -> `viviendas(id_vivienda)` (`NULL` para administradores externos, `ON DELETE SET NULL`)
   - **Atributos:** `nombre` (`VARCHAR(80) NOT NULL`), `apellidos` (`VARCHAR(120) NOT NULL`), `email` (`VARCHAR(150) NOT NULL UNIQUE`), `password_hash` (`VARCHAR(255) NOT NULL`), `rol` (`ENUM('vecino','presidente','administrador') NOT NULL`), `activo` (`BOOLEAN DEFAULT TRUE`), `fecha_creacion` (`DATETIME DEFAULT CURRENT_TIMESTAMP`).
   - *Regla de negocio:* Solo puede existir un usuario activo con `rol = 'presidente'` por comunidad (validado en backend al transferir la presidencia).

4. **`admin_comunidades`** *(tabla puente N:M para multicomunidad)*
   - **PK compuesta:** `(id_usuario, id_comunidad)`
   - **FK:** `id_usuario` -> `usuarios(id_usuario)` (`ON DELETE CASCADE`), `id_comunidad` -> `comunidades(id_comunidad)` (`ON DELETE CASCADE`).

5. **`zonas_comunes`**
   - **PK:** `id_zona` (`INT AUTO_INCREMENT`)
   - **FK:** `id_comunidad` -> `comunidades(id_comunidad)` (`ON DELETE CASCADE`)
   - **Atributos:** `nombre` (`VARCHAR(80) NOT NULL`, ej. `Pista de pádel`, `Piscina`, `Sala social`), `descripcion` (`TEXT`), `aforo_maximo` (`INT`), `activa` (`BOOLEAN DEFAULT TRUE`).

6. **`reservas`**
   - **PK:** `id_reserva` (`INT AUTO_INCREMENT`)
   - **FK:** `id_zona` -> `zonas_comunes(id_zona)`, `id_usuario` -> `usuarios(id_usuario)`, `id_vivienda` -> `viviendas(id_vivienda)`.
   - **Atributos:** `fecha` (`DATE NOT NULL`), `hora_inicio` (`TIME NOT NULL`), `hora_fin` (`TIME NOT NULL`), `estado` (`ENUM('confirmada','cancelada') DEFAULT 'confirmada'`), `fecha_creacion` (`DATETIME DEFAULT CURRENT_TIMESTAMP`).
   - *Control de solapamiento:* Antes de insertar una reserva confirmada se verifica que no exista otra activa para el mismo `id_zona` y `fecha` con intervalo horario solapado (`hora_inicio < existente.hora_fin AND hora_fin > existente.hora_inicio`).

7. **`incidencias`**
   - **PK:** `id_incidencia` (`INT AUTO_INCREMENT`)
   - **FK:** `id_comunidad` -> `comunidades(id_comunidad)`, `id_usuario` -> `usuarios(id_usuario)`.
   - **Atributos:** `titulo` (`VARCHAR(150) NOT NULL`), `descripcion` (`TEXT NOT NULL`), `ubicacion` (`VARCHAR(120)`), `estado` (`ENUM('abierta','en_proceso','resuelta') DEFAULT 'abierta'`), `respuesta` (`TEXT`), `fecha_creacion` (`DATETIME DEFAULT CURRENT_TIMESTAMP`), `fecha_actualizacion` (`DATETIME`).

8. **`anuncios`**
   - **PK:** `id_anuncio` (`INT AUTO_INCREMENT`)
   - **FK:** `id_comunidad` -> `comunidades(id_comunidad)`, `id_autor` -> `usuarios(id_usuario)`.
   - **Atributos:** `titulo` (`VARCHAR(150) NOT NULL`), `contenido` (`TEXT NOT NULL`), `visibilidad` (`ENUM('publico','interno') NOT NULL DEFAULT 'interno'`), `fecha_publicacion` (`DATETIME DEFAULT CURRENT_TIMESTAMP`).

9. **`reuniones`**
   - **PK:** `id_reunion` (`INT AUTO_INCREMENT`)
   - **FK:** `id_comunidad` -> `comunidades(id_comunidad)`, `id_creador` -> `usuarios(id_usuario)`.
   - **Atributos:** `titulo` (`VARCHAR(150) NOT NULL`), `orden_del_dia` (`TEXT NOT NULL`), `lugar` (`VARCHAR(120) NOT NULL`), `fecha_hora` (`DATETIME NOT NULL`), `fecha_creacion` (`DATETIME DEFAULT CURRENT_TIMESTAMP`).

10. **`documentos`**
    - **PK:** `id_documento` (`INT AUTO_INCREMENT`)
    - **FK:** `id_comunidad` -> `comunidades(id_comunidad)`, `id_subido_por` -> `usuarios(id_usuario)`.
    - **Atributos:** `titulo` (`VARCHAR(150) NOT NULL`), `categoria` (`ENUM('acta','factura','presupuesto','normativa') NOT NULL`), `ruta_archivo` (`VARCHAR(255) NOT NULL`), `fecha_subida` (`DATETIME DEFAULT CURRENT_TIMESTAMP`).

11. **`contactos`**
    - **PK:** `id_contacto` (`INT AUTO_INCREMENT`)
    - **FK:** `id_comunidad` -> `comunidades(id_comunidad)`.
    - **Atributos:** `nombre` (`VARCHAR(120) NOT NULL`), `cargo_servicio` (`VARCHAR(100) NOT NULL`), `telefono` (`VARCHAR(30)`), `email` (`VARCHAR(150)`), `horario` (`VARCHAR(100)`).

---

## 3.5. Organización del desarrollo colaborativo

### Estructura del repositorio GitHub

El repositorio conjunto `Alejandro-code23/Proyecto-Intermodular-Asir` sigue una estructura modular para separar documentación, código fuente, scripts de sistemas y anexos:

```text
Proyecto-Intermodular-Asir/
├── .github/workflows/deploy.yml   # Publicación automática de MkDocs en GitHub Pages
├── docs/                          # Memoria técnica en Markdown (MkDocs Material)
├── src/                           # Código fuente de la aplicación y configs Docker
│   ├── frontend/                  # HTML5, CSS3 y nginx.conf (mv1)
│   ├── backend/                   # Endpoints PHP + utilidades Python (mv2)
│   └── database/                  # Scripts SQL y docker-compose de MySQL (mv3)
├── scripts/                       # Scripts de automatización, backups y despliegue
├── anexos/                        # Diagramas exportados, capturas de red y pruebas
└── mkdocs.yml                     # Configuración de navegación y tema de MkDocs
```

### Trazabilidad individual y flujo en GitHub

- **Colaboración con cuentas individuales:** El propietario del repositorio (`Alejandro-code23` / Alejandro Alcover) y el colaborador (`Alejandro Romero <jandry18@gmail.com>`) suben sus aportaciones con su propia cuenta de Git configurada localmente, permitiendo a la tutora verificar la autoría individual de cada commit en el historial del repositorio.
- **Convención de ramas y commits:**
  - La rama `main` mantiene la versión integrada y dispara automáticamente el despliegue de MkDocs en GitHub Pages.
  - Para funcionalidades nuevas se trabaja en ramas descriptivas (por ejemplo `feature/auth-multicomunidad`, `feature/frontend-reservas`) o commits atómicos con mensajes claros (`docs:`, `feat:`, `fix:`, `chore:`).
  - Antes de subir cambios a `main`, se ejecuta `git pull --rebase` o fusión revisada para evitar conflictos.

### Reparto de responsabilidades entre integrantes

| Integrante | Responsabilidades en Tarea 3 (Análisis y Diseño) | Responsabilidades en Desarrollo posterior |
| :--- | :--- | :--- |
| **Alejandro Romero** (`jandry18@gmail.com`) | Selección de tecnologías, diagrama de arquitectura en 3 MVs, diseño de red (doble NIC + proxy inverso + HTTPS), modelo E-R y modelo relacional. | Infraestructura Docker en `mv1`/`mv2`/`mv3`, configuración de Nginx/HTTPS, base de datos MySQL y scripts Python de backup, autenticación/roles y soporte multicomunidad en backend. |
| **Alejandro Alcover** (`Alejandro-code23`) | Revisión de requisitos, perfiles y alcance, casos de uso, estructura base de MkDocs, organización colaborativa y planificación en Trello. | Maquetación HTML5/CSS3 del frontend, módulos funcionales (reservas, incidencias, tablón, reuniones, documentos PDF, contactos), scripts y configuraciones en `src/` y `scripts/`. |

### Gestión compartida de cambios en la base de datos

Para evitar desincronizaciones en MySQL entre entornos e integrantes:

1. Todo cambio de esquema se guarda como archivo SQL versionado y numerado dentro de `src/database/migrations/` (por ejemplo `001_init_schema.sql`, `002_seed_mirasol.sql`, `003_add_reservas_idx.sql`).
2. Nunca se modifican tablas manualmente en `mv3` sin reflejarlo en el repositorio mediante el script SQL correspondiente.
3. Un script Python de inicialización/migración en `scripts/` permite aplicar el esquema y datos de prueba de forma reproducible en `mv3`.

### Configuración de entornos individuales

Cada integrante trabaja desde su puesto **Windows** con el repositorio clonado localmente y su asistente de desarrollo:

- **Alejandro Romero:** Antigravity + Git configurado como `Alejandro Romero <jandry18@gmail.com>` + acceso SSH por red de gestión (`192.168.182.x`) a `mv1`, `mv2` y `mv3`.
- **Alejandro Alcover:** Claude + VS Code + Git configurado con su usuario `Alejandro-code23` para subir configuraciones, frontend, módulos funcionales y scripts a `src/` y `scripts/`.

### Integración y comprobación de funcionalidades

1. Verificación local de sintaxis y coherencia entre el frontend HTML/CSS, las consultas SQL y los endpoints PHP/Python.
2. Despliegue en el entorno integrado de las tres MVs (`mv1` -> `mv2` -> `mv3`) tras completar la fase de diseño.
3. Pruebas funcionales por rol (`externo`, `vecino`, `presidente`, `administrador`) verificando aislamiento de red, bloqueo de rutas sin sesión, prevención de solapamiento en reservas y descarga de PDFs.

---

## 3.6. Planificación inicial del desarrollo (Trello)

Toda la planificación de la **Tarea 3** y de las primeras fases de implementación queda centralizada en el tablero colaborativo de Trello:

- **Enlace al tablero:** [Tablero Trello - Grupo 4](https://trello.com/b/uejZMNeI/dns-tajo-informatica-grupo-4)

### Hitos principales del proyecto

| Hito | Objetivo | Ventana prevista |
| :--- | :--- | :--- |
| **Hito 1 — Entrega Tarea 3** | Análisis funcional, requisitos, diseño técnico, modelo de datos, arquitectura, organización y Trello publicados en MkDocs. | **11/12/2026 – 14/12/2026** *(plazo máx. 3 días)* |
| **Hito 2 — Infraestructura y BD** | Adaptación de contenedores en `mv1` (Nginx HTTPS), `mv2` (PHP/Python) y creación del esquema MySQL + backups en `mv3`. | **15/12/2026 – 19/12/2026** |
| **Hito 3 — Autenticación y Multicomunidad** | Login/logout, roles (`vecino`, `presidente`, `administrador`), alta de viviendas y traspaso de presidencia. | **20/12/2026 – 27/12/2026** |
| **Hito 4 — Módulos funcionales v1** | Tablón público/interno, reservas de zonas comunes, incidencias, reuniones, documentos PDF y contactos en HTML/CSS + PHP. | **28/12/2026 – 04/01/2027** |
| **Hito 5 — Integración y pruebas** | Pruebas end-to-end por rol, verificación de seguridad en proxy inverso y cierre documental en MkDocs. | **05/01/2027 – 10/01/2027** |

### Actividades planificadas para el tablero Trello

| ID | Tarea | Responsable | Prioridad | Fecha prevista | Dependencias | Criterio de terminado |
| :--- | :--- | :--- | :---: | :---: | :--- | :--- |
| **T3-01** | Configurar acceso colaborador en GitHub y estructura de MkDocs | Alejandro Alcover | Alta | 11/12/2026 | — | Colaborador añadido; `mkdocs.yml` y workflow `deploy.yml` activos en `main`. |
| **T3-02** | Definir requisitos, perfiles, MVP y fuera de alcance (`01_introduccion.md`) | Alejandro Alcover / Alejandro Romero | Alta | 12/12/2026 | T3-01 | Apartados 1.5–1.7 publicados en MkDocs sin inconsistencias. |
| **T3-03** | Documentar selección tecnológica, arquitectura 3 MVs y viabilidad (`02_marco_tecnologico.md`) | Alejandro Romero | Alta | 12/12/2026 | T3-02 | Diagrama Mermaid y tabla de red revisados y visibles en GitHub Pages. |
| **T3-04** | Elaborar casos de uso, diagrama E-R y modelo relacional (`03_desarrollo.md`) | Alejandro Romero | Alta | 13/12/2026 | T3-02 | Las 11 tablas con PK/FK cubren todos los requisitos funcionales. |
| **T3-05** | Documentar organización colaborativa, Trello e hitos y revisar entrega | Alejandro Alcover / Alejandro Romero | Alta | 14/12/2026 | T3-03, T3-04 | Tarjetas creadas en Trello, enlaces verificados y MkDocs actualizado. |
| **DEV-01** | Preparar scripts SQL iniciales (`001_init_schema.sql`, `002_seed_mirasol.sql`) | Alejandro Romero | Alta | 16/12/2026 | T3-04 | Scripts ejecutados sin errores en MySQL 8.0 (`mv3`) con datos semilla. |
| **DEV-02** | Configurar stack PHP/Python en `mv2` y conexión PDO a `mv3` | Alejandro Romero | Alta | 18/12/2026 | DEV-01 | Contenedor en `mv2` responde en `192.168.100.20` y consulta `appdb`. |
| **DEV-03** | Configurar proxy inverso HTTPS en `mv1` y script Python de backup en `mv3` | Alejandro Romero | Media | 19/12/2026 | DEV-02 | Acceso HTTPS por `ens33` redirige a `mv2`; backup `.sql` generado en `mv3`. |
| **DEV-04** | Crear maquetación base HTML5/CSS3 responsive y acceso público por comunidad | Alejandro Alcover | Alta | 22/12/2026 | T3-02 | Plantilla móvil/escritorio en `src/frontend/` mostrando anuncios públicos. |
| **DEV-05** | Implementar autenticación (login/logout), roles y gestión multicomunidad | Alejandro Romero | Alta | 27/12/2026 | DEV-02, DEV-04 | Login seguro con hash, RBAC operativo y traspaso de presidente solo por admin. |
| **DEV-06** | Implementar módulos de tablón, reuniones, contactos y documentos PDF | Alejandro Alcover | Media | 31/12/2026 | DEV-04, DEV-05 | Altas/consultas funcionales y descarga de PDF operativa por comunidad. |
| **DEV-07** | Implementar reservas de zonas comunes y partes de incidencias | Alejandro Alcover | Media | 04/01/2027 | DEV-05 | Bloqueo de solapamientos en reservas y cambio de estado de incidencias. |
| **DEV-08** | Pruebas integrales de sistema y seguridad entre las 3 MVs | Ambos | Alta | 10/01/2027 | DEV-03, DEV-06, DEV-07 | Checklist de pruebas por rol superado y documentación final publicada. |
