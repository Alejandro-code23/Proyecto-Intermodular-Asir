# 2. Marco tecnológico

En este apartado se detallan las tecnologías seleccionadas para la plataforma de gestión de la Comunidad de Vecinos Mirasol, el diseño de la arquitectura en tres máquinas virtuales y la justificación técnica de viabilidad del proyecto.

---

## 2.1. Selección de tecnologías

### Lenguajes de programación y desarrollo web

| Capa / Máquina | Tecnología elegida | Descripción y uso |
| :--- | :--- | :--- |
| **Frontend (`mv1`)** | **HTML5 y CSS3** | Estructura semántica accesible (WCAG), diseño *mobile-first* y *responsive* sin dependencias ni frameworks externos pesados. |
| **Backend (`mv2`)** | **PHP y Python** | **PHP** (con PDO nativo y sesiones) atiende la lógica de negocio, autenticación, control de roles y consultas a la base de datos sin frameworks ni librerías externas. **Python** se emplea en scripts de automatización, carga inicial y tareas de mantenimiento/copias de seguridad. |
| **Base de datos (`mv3`)** | **SQL (MySQL 8.0)** | Definición del esquema relacional, restricciones de integridad referencial, consultas preparadas y copias de seguridad lógicas. |

!!! note "Evolución desde la maqueta inicial de conectividad"
    En las pruebas preliminares de conectividad entre máquinas virtuales se utilizó un contenedor mínimo `node:18-alpine` en `mv2` exclusivamente para comprobar que el proxy inverso de `mv1` respondía en `/api/`. Para el desarrollo definitivo del proyecto se sustituye Node.js por **PHP y Python** (sin Express.js ni librerías externas), ajustándose a las tecnologías que domina el equipo.

### Sistema gestor de bases de datos

- **MySQL 8.0** (imagen oficial `mysql:8.0`, totalmente compatible con **MariaDB**).
- Almacenamiento persistente mediante volúmenes Docker (`db_data` montado en `/var/lib/mysql`) para evitar pérdida de información al reiniciar o actualizar el contenedor.
- Acceso restringido exclusivamente a la interfaz interna (`192.168.100.30:3306`) para impedir conexiones externas directas.

### Servidores y servicios necesarios

- **Servidor web y Proxy Inverso (`mv1`):** **Nginx** (`nginx:alpine`) configurado para servir los archivos estáticos del frontend en `/` y redirigir las peticiones dinámicas (`/api/` o `/app/`) al backend en `mv2` mediante `proxy_pass`, además de gestionar el cifrado **HTTPS** en el punto de entrada público.
- **Servidor de aplicación (`mv2`):** Contenedor **PHP** (PHP-FPM / servidor web interno o Apache-PHP) y entorno **Python 3** ejecutando la lógica del sistema y conectando con `mv3` por red interna.
- **Contenedorización y orquestación local:** **Docker Engine** y **Docker Compose** en las tres máquinas virtuales para aislar cada servicio, versionar su configuración y facilitar despliegues reproducibles.

### Sistemas operativos y entornos de desarrollo

- **Máquinas virtuales (Infraestructura):** **Ubuntu Server 24.04.5 LTS (`noble`)** virtualizado sobre **VMware**.
- **Equipos de desarrollo (Puestos individuales):** **Windows**.
- **Asistentes / entornos de trabajo:**
  - **Alejandro Romero:** Antigravity.
  - **Alejandro Alcover:** Claude.

### Herramientas adicionales

- **Git y GitHub:** control de versiones distribuido, trazabilidad individual de commits y alojamiento del código fuente y documentación.
- **MkDocs (tema Material) + GitHub Actions:** generación y publicación automática de la documentación técnica en GitHub Pages (`gh-pages`).
- **Trello:** tablero colaborativo para la planificación, asignación de responsabilidades, prioridades, dependencias y seguimiento de hitos.

---

## 2.2. Diseño de la arquitectura

La infraestructura se estructura en **tres máquinas virtuales independientes** comunicadas mediante una red interna privada (`192.168.100.0/24`), mientras que únicamente `mv1` dispone de exposición controlada hacia el exterior (`192.168.182.0/24`).

### Esquema de red y direccionamiento

| Máquina | Rol | Interfaz exterior (`ens33`) | Interfaz interna (`ens34` / `ens37`) | Servicio / Puerto expuesto |
| :--- | :--- | :--- | :--- | :--- |
| **`mv1`** | Frontend + Proxy Inverso | `192.168.182.132/24` (DHCP) | `192.168.100.10/24` | Nginx (`0.0.0.0:80` / `:443`) |
| **`mv2`** | Backend (PHP + Python) | `192.168.182.133/24` *(solo gestión SSH)* | `192.168.100.20/24` | Backend API/App (`192.168.100.20:5000` / `:8080`) |
| **`mv3`** | Base de datos (MySQL 8.0) | `192.168.182.134/24` *(solo gestión SSH)* | `192.168.100.30/24` | MySQL (`192.168.100.30:3306`) |

### Diagrama de arquitectura

```mermaid
flowchart LR
    U["Usuario / Navegador (Red Pública)"] -->|"HTTP/HTTPS (:80 / :443)"| NIC1["mv1 - ens33 (192.168.182.132)"]

    subgraph MV1["MV1 - Frontend (Ubuntu 24.04.5 LTS + Docker)"]
        NIC1 --> NGX["Nginx Proxy Inverso + HTML5/CSS3 (frontend_web)"]
        NGX --> NIC2["mv1 - ens34 (192.168.100.10)"]
    end

    NIC2 -->|"Red Interna 192.168.100.0/24 (proxy_pass)"| MV2NIC["mv2 - ens37 (192.168.100.20)"]

    subgraph MV2["MV2 - Backend (Ubuntu 24.04.5 LTS + Docker)"]
        MV2NIC --> APP["Backend PHP (PDO) + Scripts Python"]
    end

    APP -->|"Red Interna 192.168.100.0/24 (TCP :3306)"| MV3NIC["mv3 - ens37 (192.168.100.30)"]

    subgraph MV3["MV3 - Base de Datos (Ubuntu 24.04.5 LTS + Docker)"]
        MV3NIC --> DB["MySQL 8.0 (mysql_db)"]
        DB --> VOL["Volumen Persistente (db_data) + Backups Python/mysqldump"]
    end
```

### Seguridad en el diseño de red

- **Doble tarjeta de red en `mv1`:** separa físicamente el tráfico público (`ens33`) del tráfico privado de aplicación (`ens34`). Ningún cliente externo puede conectarse directamente a `mv2` ni a `mv3`.
- **Proxy inverso en Nginx:** oculta la topología interna, centraliza el cifrado TLS/HTTPS y filtra las rutas expuestas al público.
- **Principio de mínimo privilegio por puerto:** tanto el backend en `mv2` como MySQL en `mv3` escuchan únicamente en sus IPs internas (`192.168.100.20` y `192.168.100.30`), nunca en `0.0.0.0`.

---

## 2.3. Justificación tecnológica y análisis de viabilidad

| Criterio | Valoración y justificación |
| :--- | :--- |
| **Conocimientos del equipo** | Ambos integrantes cuentan con un nivel **medio** en administración de Linux, redes, Docker, HTML/CSS, PHP, Python y SQL/MySQL, y un conocimiento **bajo o nulo** en Node.js/Express. Elegir **HTML5/CSS3 + PHP/Python + MySQL** elimina la curva de aprendizaje de frameworks complejos y evita dependencias externas innecesarias. |
| **Recursos disponibles** | La infraestructura ya está desplegada en **tres máquinas virtuales Ubuntu 24.04.5 LTS sobre VMware** con conectividad interna comprobada y Docker funcionando. Solo requiere adaptar el contenedor de `mv2` de la prueba inicial al stack PHP/Python y cargar el esquema en `mv3`. |
| **Tiempo de desarrollo** | El alcance MVP (7 módulos esenciales + multicomunidad sin pagos ni IoT) es asumible dentro del calendario del proyecto intermodular. La fase actual (Tarea 3) se centra en dejar cerrado el análisis y diseño en un plazo máximo de **3 días**, antes de pasar a la implementación real. |
| **Mantenibilidad y despliegue** | Al utilizar contenedores Docker y archivos `docker-compose.yml` versionados en GitHub, cualquier cambio en configuración o código se replica con rapidez entre entornos de desarrollo y las MVs. |
