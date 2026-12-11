# 1. Introducción

## 1.1. Título del reto

Digitalización de la gestión de la Comunidad de Vecinos Mirasol

## 1.2. Contexto

La Comunidad de Vecinos Mirasol es una urbanización residencial formada por 3 portales y 48 viviendas. Cuenta con varias zonas comunes: piscina, pista de pádel y zonas ajardinadas.

La comunidad está gestionada por un presidente, elegido cada año entre los propietarios, con el apoyo de un administrador de fincas externo.

Actualmente, la comunicación y la gestión diaria se realizan de la siguiente forma:

- Los avisos se cuelgan en papel en los portales.
- Los vecinos se comunican a través de un grupo de WhatsApp.
- Las reservas de la piscina y de la pista de pádel se apuntan en una hoja en papel.
- Los documentos (actas, facturas, presupuestos) se envían por correo electrónico o se entregan en papel.

## 1.3. Problemática o necesidad

La forma actual de gestionar la Comunidad de Vecinos Mirasol presenta varios problemas:

- **Comunicación poco eficaz:** los avisos en papel no llegan a todos los vecinos, se pierden o se retiran antes de tiempo.
- **Información desordenada:** en el grupo de WhatsApp se mezclan avisos importantes con conversaciones informales, y los mensajes relevantes se pierden.
- **Reservas poco fiables:** la hoja de reservas en papel provoca solapamientos, confusiones y obliga a desplazarse para consultarla.
- **Documentación dispersa:** las actas, facturas y presupuestos están repartidos entre correos y papeles, lo que dificulta consultarlos y reduce la transparencia.
- **Sobrecarga del presidente:** la mayor parte de la gestión recae en una sola persona, que debe atender avisos, reservas y dudas por distintos canales.

Por tanto, existe la **necesidad** de centralizar la comunicación, las reservas y la documentación de la comunidad en un único punto de acceso, fiable y disponible para todos los vecinos.

## 1.4. Objetivos

### Objetivo general

Desarrollar e implantar una plataforma digital que centralice la comunicación, las reservas y la documentación de la Comunidad de Vecinos Mirasol, facilitando su gestión y mejorando la transparencia.

### Objetivos específicos

1. Facilitar la publicación de avisos para que lleguen a todos los vecinos de forma rápida y ordenada.
2. Separar la información oficial de la comunidad de las conversaciones informales entre vecinos.
3. Permitir la reserva de la piscina y de la pista de pádel evitando solapamientos.
4. Centralizar las actas, facturas y presupuestos en un único lugar accesible para los vecinos.
5. Reducir la carga de trabajo del presidente en la gestión diaria de la comunidad.
6. Garantizar que el acceso a la plataforma sea seguro y que la información esté protegida frente a pérdidas.

---

## 1.5. Perfiles de usuario

El sistema contempla cuatro perfiles diferenciados con control de acceso basado en roles (RBAC):

| Perfil | Autenticación | Descripción y capacidades principales |
| :--- | :---: | :--- |
| **Usuario externo (visitante)** | No | Accede mediante el enlace público de una comunidad concreta. Únicamente puede consultar los **anuncios públicos** publicados en el tablón. |
| **Vecino / Propietario** | Sí | Asociado a una vivienda concreta. Puede iniciar y cerrar sesión, consultar el tablón completo (anuncios públicos e internos), reservar zonas comunes, registrar y consultar partes de incidencias, ver avisos de reuniones, descargar documentos clave (PDF) y consultar la zona de contactos. |
| **Presidente** | Sí | Vecino que ejerce el cargo de forma temporal/rotatoria. Hereda todos los permisos de propietario y además puede publicar anuncios (públicos o internos), convocar avisos de reuniones, subir/gestionar documentos PDF, actualizar el estado de incidencias y gestionar los vecinos/viviendas de su comunidad (alta, baja y edición de piso o número de personas). |
| **Administrador de fincas** | Sí | Perfil gestor con capacidad **multicomunidad** (puede administrar varias comunidades de vecinos simultáneamente). Dispone de los mismos permisos de gestión que el presidente en cada comunidad asignada y es el **único rol autorizado para asignar o traspasar el cargo de presidente** de un vecino a otro. |

!!! info "Alta controlada de cuentas"
    No existe registro abierto al público. Todas las cuentas de propietarios son dadas de alta exclusivamente por el **Presidente** de la comunidad o por el **Administrador**, garantizando que solo los vecinos reales de las viviendas acceden al área privada.

---

## 1.6. Alcance del proyecto

### Funcionalidades imprescindibles (Versión 1.0 / MVP)

Para disponer de una primera versión operativa sencilla y funcional, el sistema incluirá:

1. **Acceso público por enlace directo de comunidad:** visualización de anuncios públicos sin necesidad de iniciar sesión ni selector global.
2. **Autenticación (Login / Logout) y control de roles:** acceso privado para vecinos, presidentes y administradores con gestión de sesión segura.
3. **Tablón de anuncios:** publicaciones diferenciadas por visibilidad (`público` para externos y vecinos, `interno` solo para propietarios autenticados).
4. **Reserva de zonas comunes:** reserva por franjas horarias de **pista de pádel**, **piscina** y **sala social**, evitando solapamientos por fecha y hora.
5. **Partes de incidencias:** creación y seguimiento de incidencias en formato texto (título, descripción, ubicación, estado `abierta` / `en proceso` / `resuelta` y respuesta del gestor).
6. **Aviso de reuniones:** consulta y publicación de convocatorias de juntas (título, fecha/hora, lugar y orden del día).
7. **Documentos clave:** repositorio de actas, facturas, presupuestos y normativa en formato **PDF**.
8. **Zona de contactos:** directorio útil con datos de contacto de presidencia, administración de fincas, mantenimiento y emergencias.
9. **Gestión de vecinos, rotación de presidente y multicomunidad:** administración de viviendas (portal, piso/puerta, número de personas), altas/bajas/edición de propietarios, traspaso del rol de presidente por parte del administrador y soporte para múltiples comunidades.

### Funcionalidades previstas para futuras versiones (v2)

- Envío automático de notificaciones por correo electrónico ante nuevos avisos, reuniones o cambios en incidencias.
- Sistema de votaciones online para acuerdos en juntas de propietarios.
- Panel de estadísticas de uso (ocupación de instalaciones, volumen de incidencias resueltas por mes).

### Limitaciones y aspectos fuera de alcance

Con el fin de mantener una solución simple, viable y ajustada al alcance del proyecto, quedan **fuera del alcance** en esta versión:

- Pasarelas de pago, domiciliación bancaria, cobro de recibos o contabilidad fiscal.
- Chat en tiempo real entre vecinos o integración con APIs externas de mensajería (WhatsApp).
- Aplicaciones móviles nativas (iOS / Android); el acceso se realiza vía web responsive.
- Integración con dispositivos IoT o hardware físico (cerraduras inteligentes, videoporteros, sensores).
- Adjuntos multimedia pesados (imágenes o vídeos) en los partes de incidencias.

---

## 1.7. Requisitos funcionales y no funcionales

### Requisitos funcionales (RF)

| Código | Descripción |
| :--- | :--- |
| **RF-01** | El sistema permitirá acceder a la vista pública de una comunidad mediante su enlace directo y mostrar únicamente sus anuncios públicos. |
| **RF-02** | Los usuarios registrados podrán iniciar sesión (login) con correo y contraseña y cerrarla (logout) de forma segura. |
| **RF-03** | El sistema restringirá el acceso a cada funcionalidad según el rol (`vecino`, `presidente`, `administrador`). |
| **RF-04** | Solo el Presidente y el Administrador podrán dar de alta, editar o dar de baja cuentas de vecinos y asignarles una vivienda (`portal`, `piso/puerta`, `número de personas`). |
| **RF-05** | Únicamente el Administrador podrá gestionar múltiples comunidades y transferir el rol de Presidente de un vecino a otro dentro de una comunidad. |
| **RF-06** | Los vecinos autenticados podrán consultar y reservar zonas comunes (`pista de pádel`, `piscina`, `sala social`) por franjas horarias, impidiendo el sistema reservas duplicadas en la misma zona, fecha y franja. |
| **RF-07** | Los vecinos podrán registrar partes de incidencias en texto y consultar su estado (`abierta`, `en proceso`, `resuelta`); el Presidente y el Administrador podrán actualizar el estado y añadir respuesta. |
| **RF-08** | El Presidente y el Administrador podrán publicar anuncios (marcando si son públicos o internos), convocar reuniones y actualizar la zona de contactos. |
| **RF-09** | El Presidente y el Administrador podrán subir y gestionar documentos clave en formato PDF clasificados por categoría (`acta`, `factura`, `presupuesto`, `normativa`), y los vecinos podrán consultarlos y descargarlos. |

### Requisitos no funcionales (RNF)

| Código | Categoría | Descripción |
| :--- | :--- | :--- |
| **RNF-01** | Arquitectura de red y aislamiento | La aplicación se desplegará en 3 máquinas virtuales separadas (`mv1` Frontend, `mv2` Backend, `mv3` Base de datos). La máquina `mv1` contará con **dos tarjetas de red**: una orientada al exterior para acceso público y otra interna hacia `mv2` mediante **proxy inverso** (Nginx), aislando `mv2` y `mv3` de Internet para reducir la superficie de ataque. |
| **RNF-02** | Seguridad en comunicaciones | El proxy inverso de `mv1` implementará cifrado **HTTPS** (mediante certificado autofirmado en laboratorio o Let's Encrypt en producción) para proteger credenciales y datos en tránsito. |
| **RNF-03** | Seguridad de autenticación | Las contraseñas se almacenarán cifradas mediante funciones hash seguras (nunca en texto plano) y las consultas SQL emplearán sentencias preparadas (PDO) para prevenir inyección SQL. |
| **RNF-04** | Disponibilidad y copias de seguridad | La base de datos en `mv3` contará con almacenamiento persistente mediante volúmenes Docker y copias de seguridad periódicas automatizadas (`mysqldump`). |
| **RNF-05** | Usabilidad y diseño adaptable | La interfaz HTML5/CSS3 seguirá un enfoque *mobile-first* y diseño *responsive*, usable desde ordenador, tablet y teléfono móvil. |
| **RNF-06** | Mantenibilidad y portabilidad | Los servicios de las tres MVs se gestionarán mediante contenedores Docker y archivos `docker-compose.yml` versionados en GitHub. |
