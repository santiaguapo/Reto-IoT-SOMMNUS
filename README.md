# Reto-IoT-SOMMNUS
## Prototipo Wearable IoT de Monitoreo Biomédico

## 📌 Descripción del Proyecto
**SOMMNUS CARE** es un sistema IoT *wearable* diseñado para el monitoreo continuo y no invasivo de variables biomédicas (oximetría $SpO_2$, frecuencia cardíaca, temperatura corporal y detección de movimiento/caídas) utilizando el microcontrolador **ESP32-DevKit1**, con visualización en tiempo real y alertas automáticas para prevención en adultos mayores o personas que viven solas.

> **Aviso de Alcance:** Este proyecto es un prototipo académico y preventivo. No cuenta con certificación médica ni realiza diagnósticos clínicos automáticos.

---

## Integrantes del Equipo
- **Alexis Leonardo Bojórquez García** - A01799749
- **Diego Hernández Larriva** - A01799452
- **Iván Santiago Díaz Vázquez** - A01799469

**Profesor:** David Higuera Rosales  
**Materia:** TC1004B - Implementación de Internet de las Cosas (Grupo 503)  
**Institución:** Tecnológico de Monterrey, Campus Estado de México

---

## Arquitectura del Sistema
1. **Percepción (Hardware):** Sensores **MAX30102** (`0x57` - oximetría y pulso), **TMP102 / WCMCU-9808** (`0x48` - temperatura corporal) y **MPU-6050** (`0x68` - acelerómetro/giroscopio) conectados al **ESP32-DevKit1** mediante bus $\text{I}^2\text{C}$ (`GPIO 21` SDA / `GPIO 22` SCL) y alimentados de forma autónoma mediante Powerbank ADATA de $5\,\text{V}$.
2. **Red y Transporte:** Transmisión inalámbrica por Wi-Fi ($2.4\,\text{GHz}$) sobre protocolo **TCP/IP** enviando lecturas validadas en el borde (*Edge*) mediante peticiones **HTTP POST** cada 5 segundos.
3. **Procesamiento y Almacenamiento:** Recepción, validación de rangos fisiológicos e inserción transaccional atómica en base de datos relacional **MariaDB** (`datossommus`, 9 tablas normalizadas) mediante endpoints en **PHP / PDO** (`conexion.php` y `recibirmediciones.php`).
4. **Visualización y Alertas:** Monitoreo histórico y en tiempo real mediante **Grafana** con notificaciones automáticas de emergencia hacia **Telegram** ante umbrales críticos ($SpO_2 < 90\%$, $\text{FC} < 50$ o $> 100\text{ lpm}$, $\text{Temp} \ge 37.5\,^\circ\text{C}$ o $< 35\,^\circ\text{C}$, caídas e inactividad).

---

## Diseño de Hardware (Fritzing)
El circuito integra los tres sensores sobre un bus $\text{I}^2\text{C}$ compartido alimentado a $3.3\,\text{V}$, validado tanto en prototipo como en diseño de tarjeta de circuito impreso (PCB) compacta de doble capa.

### Vista Protoboard (Conexiones de Prototipo)
![Diagrama Protoboard SOMMNUS](docs/IoT%20Somnus%20Fritzing_pb.png)

### Vista PCB Compacta (Doble Capa)
![Diseño PCB SOMMNUS](docs/IoT%20Somnus%20Fritzing_pcb.png)

> El archivo editable de Fritzing (`IoT Somnus Fritzing.fzz`) se encuentra disponible en la carpeta [`/docs`](docs/IoT%20Somnus%20Fritzing.fzz).

---

## Evidencias de Funcionamiento (Flujo Completo)

### 1. Persistencia Sincronizada en MariaDB (phpMyAdmin)
Cada lectura validada por el ESP32 (`MAC: 8C:94:DF:48:EB:94`) se inserta mediante transacciones atómicas en PHP con la misma marca de tiempo (`timestamp`) en las cuatro tablas de medición (`medicionfrecuenciacardiaca`, `medicionoximetria`, `mediciontemperatura`, `medicionmovimiento`).

![Tabla Frecuencia Cardíaca](docs/evidencias/03_phpmyadmin_tablas.png.jpeg)
![Tabla Movimiento](docs/evidencias/04_phpmyadmin_tablas.png.jpeg)
![Tabla Oximetría](docs/evidencias/05_phpmyadmin_tablas.png.jpeg)
![Tabla Temperatura](docs/evidencias/06_phpmyadmin_tablas.png.jpeg)

### 2. Visualización en Tiempo Real e Indicadores (Grafana)
Tablero conectado directamente a MariaDB con actualización cada 5 segundos para monitoreo continuo de series de tiempo y promedios acumulados por sesión.

![Series de Tiempo Grafana](docs/evidencias/02_grafana_series_tiempo.pn.jpeg)
![Promedios Grafana](docs/evidencias/02_grafana_promedios.png.jpeg)

### 3. Sistema de Alertas Automáticas (Telegram)
Notificaciones instantáneas configuradas en Grafana Alerting ante valores fuera de rango fisiológico (hipoxia, taquicardia, temperatura anormal o inmovilidad prolongada).

![Alertas Telegram 1](docs/evidencias/07_telegram_alertas.png.jpeg)
![Alertas Telegram 2](docs/evidencias/08_telegram_alertas.png.jpeg)
![Alertas Telegram 3](docs/evidencias/09_telegram_alertas.png.jpeg)

---

## Estructura del Repositorio
- `/firmware`: Código fuente en C++ para el ESP32 (`somnus_esp32_http` con la integración multisensor $\text{I}^2\text{C}$, filtrado infrarrojo de contacto y envío HTTP POST).
- `/backend_php`: Scripts de conexión PDO a MariaDB (`conexion.php`) y recepción transaccional de mediciones (`recibirmediciones.php`).
- `/docs`:
  - [`Evidencia 1. Examen Argumentativo.pdf`](docs/Evidencia%201.%20Examen%20Argumentativo.pdf) — Reporte técnico final del proyecto.
  - [`Presentacion_SOMMNUS.pdf`](docs/Presentacion_SOMMNUS.pdf) — Presentación ejecutiva del examen oral.
  - [`GANTT_Reto_IoT_FINAL.xlsx`](docs/GANTT_Reto_IoT_FINAL.xlsx) — Cronograma final y desglose de costos (`$1,011.95 MXN`).
  - Diagramas de Fritzing (`IoT Somnus Fritzing.fzz`, `IoT Somnus Fritzing_pb.png`, `IoT Somnus Fritzing_pcb.png`) y carpeta `/evidencias` con capturas reales del sistema.

---

## Guía Rápida de Despliegue
1. **Base de Datos:** Iniciar Apache y MySQL en XAMPP y crear la base de datos `datossommus` en phpMyAdmin con sus 9 tablas normalizadas.
2. **Backend:** Copiar la carpeta `/backend_php` dentro del directorio `htdocs` de XAMPP.
3. **Firmware:** Abrir el código de `/firmware/somnus_esp32_http` en Arduino IDE, configurar las credenciales Wi-Fi y la dirección IPv4 local del servidor, y cargar al ESP32-DevKit1.
4. **Visualización:** Conectar Grafana al origen de datos MySQL/MariaDB (`datossommus`) y configurar las reglas de alerta vinculadas al bot de Telegram.

---

## Requisitos de Hardware y Software
- **Hardware:** ESP32-DevKit1 (38 pines), MAX30102, TMP102 / WCMCU-9808, MPU-6050, Powerbank ADATA 5V.
- **Software:** Arduino IDE, Fritzing, XAMPP (Apache, PHP 8+, MariaDB 10.4), Grafana y Telegram Bot API.
