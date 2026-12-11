# Digitalización de la gestión de la Comunidad de Vecinos Mirasol

**Proyecto Intermodular — 2.º CFGS Administración de Sistemas Informáticos en Red (ASIR)**

| | |
|---|---|
| **Alumnos** | Alejandro Alcover · Alejandro Romero |
| **Ciclo** | CFGS Administración de Sistemas Informáticos en Red |
| **Centro** | IES Ribera del Tajo (Talavera de la Reina) |
| **Tutora** | María Lidia Amor Pintado |
| **Fecha** | Diciembre de 2026 |

## Resumen

La Comunidad de Vecinos Mirasol, formada por 3 portales y 48 viviendas con piscina, pista de pádel y zonas ajardinadas, gestiona actualmente sus avisos, reservas y documentos mediante papel, correo electrónico y un grupo de WhatsApp. Esta forma de trabajar provoca que los avisos no lleguen a todos los vecinos, que las reservas se solapen, que la documentación esté dispersa y que la mayor parte de la gestión recaiga sobre el presidente.

Este proyecto propone diseñar e implantar una plataforma web propia (HTML5/CSS3, PHP/Python y MySQL 8.0) que centralice en un único punto la publicación de avisos, la reserva de zonas comunes, los partes de incidencias, las reuniones, los contactos y la consulta de actas, facturas y presupuestos en PDF, con acceso diferenciado según el perfil de cada usuario y soporte multicomunidad.

La plataforma se despliega sobre una infraestructura de tres máquinas virtuales Ubuntu 24.04.5 LTS con Docker, con Nginx como proxy inverso HTTPS con doble tarjeta de red en el frontend (`mv1`), lógica de negocio aislada en el backend (`mv2`) y base de datos en `mv3`, garantizando la seguridad mediante aislamiento de red, cifrado de contraseñas y copias de seguridad automáticas.

## Equipo de trabajo

- **Alejandro Romero** (`jandry18@gmail.com`) — Arquitectura, infraestructura en 3 MVs, base de datos, seguridad/proxy inverso, autenticación y multicomunidad.
- **Alejandro Alcover** (`Alejandro-code23`) — Requisitos funcionales, diseño de interfaz (HTML/CSS), módulos funcionales, scripts y organización de tareas.

## Enlaces del proyecto

- **Repositorio GitHub:** [Alejandro-code23/Proyecto-Intermodular-Asir](https://github.com/Alejandro-code23/Proyecto-Intermodular-Asir)
- **Documentación publicada (MkDocs):** [GitHub Pages](https://alejandro-code23.github.io/Proyecto-Intermodular-Asir/)
- **Tablero colaborativo (Trello):** [Comunidad de vecinos (Trello)](https://trello.com/b/Y8aJuS0o)

## Contenido de la documentación

1. **[1. Introducción](01_introduccion.md):** Contexto, problemática, objetivos, alcance (MVP y v2), perfiles de usuario y requisitos funcionales y no funcionales.
2. **[2. Marco tecnológico](02_marco_tecnologico.md):** Selección de tecnologías (HTML/CSS, PHP, Python, MySQL, Nginx, Docker), diseño de arquitectura en 3 MVs con doble tarjeta de red y análisis de viabilidad.
3. **[3. Desarrollo](03_desarrollo.md):** Módulos principales, casos de uso, modelo E-R y relacional, organización del trabajo colaborativo en GitHub y planificación inicial en Trello.
