# Reto-IoT-SOMMNUS
## Prototipo Wearable IoT de Monitoreo Biomédico

## 📌 Descripción del Proyecto
Este proyecto consiste en un sistema IoT *wearable* diseñado para el monitoreo continuo y no invasivo de variables biomédicas (oximetría $SpO_2$, frecuencia cardíaca, temperatura corporal y detección de movimiento/actividad física) utilizando el microcontrolador **ESP32-DevKit1**.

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
1. **Percepción:** Sensores **MAX30102** (oximetría y pulso), **TMP102** en dirección I2C `0x48` (temperatura) y **MPU-6050** en dirección `0x68` (acelerómetro/giroscopio) conectados al microcontrolador ESP32 mediante bus I2C compartido (`GPIO 21` SDA / `GPIO 22` SCL).
2. **Validación en Borde (Edge):** El firmware valida la presencia de contacto físico (`averageIR >= 50000`) y rangos fisiológicos ($30\text{--}220\text{ lpm}$ y $1\text{--}100\%\,SpO_2$) antes de transmitir, evitando registros vacíos o ruidosos.
3. **Red y Almacenamiento:** Transmisión inalámbrica mediante WiFi (`HTTP POST`) hacia endpoints en PHP (`conexion.php` y `recibirmediciones.php`), que validan los parámetros e insertan transacciones atómicas en MySQL (`datossommus`), con evolución planeada hacia broker MQTT (`reto2026/eq02/data`) y Node-RED.
4. **Aplicación:** Visualización de registros históricos e indicadores biomédicos.
5. **Negocio:** Esquema de monitoreo continuo con manejo confidencial de credenciales mediante variables de entorno y políticas de privacidad de datos de salud.

---

## Diseño de Hardware (Fritzing)
El circuito integra los tres sensores sobre un bus I2C compartido alimentado a $3.3\,\text{V}$, validado tanto en prototipo como en diseño de tarjeta de circuito impreso (PCB) compacta de doble capa sin errores de DRC.

> **Nota de modelado:** En los diagramas de Fritzing se emplea el módulo breakout **MCP9808** como representación física equivalente para el sensor de temperatura I2C **TMP102** utilizado en el firmware.

### Vista Protoboard (Conexiones de Prototipo)
![Diagrama Protoboard SOMMNUS](docs/IoT%20Somnus%20Fritzing_pb.png)

### Vista PCB Compacta (Doble Capa)
![Diseño PCB SOMMNUS](docs/IoT%20Somnus%20Fritzing_pcb.png)

> El archivo editable de Fritzing (`IoT Somnus Fritzing.fzz`) se encuentra disponible en la carpeta [`/docs`](docs/IoT%20Somnus%20Fritzing.fzz).

---

## Estructura del Repositorio
- `/firmware`: Código fuente para el ESP32 (`somnus_esp32_http/mandarabasedatosFINAL.ino` con integración multisensor por HTTP POST y prácticas previas de lectura).
- `/backend_php`: Scripts de conexión PDO a MySQL (`conexion.php`) y recepción/validación transaccional de mediciones (`recibirmediciones.php`).
- `/docs`: Archivo editable de Fritzing (`.fzz`), diagrama de protoboard, diseño PCB de doble capa, diagrama de arquitectura, bitácora y reportes de etapa.

---

## Requisitos de Hardware y Software
- **Hardware:** ESP32-DevKit1 (38 pines), MAX30102, TMP102 (representado como MCP9808 en Fritzing), MPU-6050.
- **Software:** Arduino IDE, Fritzing, PHP 8+ / MySQL (XAMPP), Broker MQTT / Node-RED (siguiente etapa).
