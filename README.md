# Reto-IoT-SOMMNUS
## Prototipo Wearable IoT de Monitoreo Biomédico

## 📌 Descripción del Proyecto
Este proyecto consiste en un sistema IoT *wearable* diseñado para el monitoreo continuo y no invasivo de variables biomédicas (oximetría $SpO_2$, frecuencia cardíaca, temperatura corporal y detección de movimiento/caídas) utilizando el microcontrolador **ESP32-DevKit1**.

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
1. **Percepción:** Sensores **MAX30102** (oximetría y pulso), **MCP9808** (temperatura de alta precisión) y **MPU-6050** (acelerómetro/giroscopio) conectados al microcontrolador ESP32 mediante bus I2C (`GPIO 21` SDA / `GPIO 22` SCL).
2. **Red:** Transmisión inalámbrica mediante WiFi (802.11 b/g/n) empaquetando telemetría en formato JSON.
3. **Procesamiento / Middleware:** Ingesta mediante Broker MQTT (`reto2026/eq02/data`), procesamiento y lógica de alertas en Node-RED, y almacenamiento en InfluxDB2/MongoDB.
4. **Aplicación:** Visualización en tiempo real mediante un Dashboard en Grafana con indicadores biomédicos.
5. **Negocio:** Sistema automático de alertas e historial clínico con políticas de privacidad de datos de salud.

---

## Diseño de Hardware (Fritzing)
El circuito integra los tres sensores sobre un bus I2C compartido alimentado a $3.3\,\text{V}$, validado tanto en prototipo como en diseño de tarjeta de circuito impreso (PCB) compacta de doble capa sin errores de DRC.

### Vista Protoboard (Conexiones de Prototipo)
![Diagrama Protoboard SOMMNUS](docs/IoT%20Somnus%20Fritzing_pb.png)

### Vista PCB Compacta (Doble Capa)
![Diseño PCB SOMMNUS](docs/IoT%20Somnus%20Fritzing_pcb.png)

> El archivo editable de Fritzing (`IoT Somnus Fritzing.fzz`) se encuentra disponible en la carpeta [`/docs`](docs/IoT%20Somnus%20Fritzing.fzz).

---

## Contrato de Datos MQTT (JSON)
**Tópico de publicación:** `reto2026/eq02/data`

```json
{
  "device": "ESP32_SOMMNUS",
  "spo2": 98,
  "bpm": 72,
  "temp_c": 36.6,
  "accel_g": 1.02,
  "fall_alert": false
}
