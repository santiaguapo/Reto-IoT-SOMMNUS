
<?php

// ==========================================
// SOMNUS - ESP32 DATA RECEIVER
// ==========================================

header('Content-Type: application/json; charset=utf-8');

date_default_timezone_set('America/Mexico_City');

require_once 'conexion.php';

try {

    // ======================================
    // 1. RECEIVE DATA
    // ======================================

    $mac = $_POST['mac'] ?? null;
    $bpmInput = $_POST['bpm'] ?? null;
    $spo2Input = $_POST['spo2'] ?? null;
    $temperatureInput = $_POST['temperatura'] ?? null;
    $movementInput = $_POST['movimiento'] ?? null;


    // ======================================
    // 2. VALIDATE MAC ADDRESS
    // ======================================

    if (
        !$mac ||
        !preg_match('/^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$/', $mac)
    ) {
        throw new Exception("Invalid or missing MAC address.");
    }


    // ======================================
    // 3. CHECK RECEIVED MEASUREMENTS
    // ======================================

    if (
        $bpmInput === null &&
        $spo2Input === null &&
        $temperatureInput === null &&
        $movementInput === null
    ) {
        throw new Exception("No measurements received.");
    }


    // ======================================
    // 4. VALIDATE HEART RATE (BPM)
    // ======================================

    if ($bpmInput !== null) {

        if (filter_var($bpmInput, FILTER_VALIDATE_INT) === false) {
            throw new Exception("Invalid BPM value.");
        }

        $bpm = (int)$bpmInput;

        if ($bpm < 30 || $bpm > 220) {
            throw new Exception("BPM must be between 30 and 220.");
        }
    }


    // ======================================
    // 5. VALIDATE OXYGEN SATURATION (SpO2)
    // ======================================

    if ($spo2Input !== null) {

        if (filter_var($spo2Input, FILTER_VALIDATE_INT) === false) {
            throw new Exception("Invalid SpO2 value.");
        }

        $spo2 = (int)$spo2Input;

        if ($spo2 < 0 || $spo2 > 100) {
            throw new Exception("SpO2 must be between 0 and 100.");
        }
    }


    // ======================================
    // 6. VALIDATE TEMPERATURE
    // ======================================

    if ($temperatureInput !== null) {

        if (!is_numeric($temperatureInput)) {
            throw new Exception("Invalid temperature value.");
        }

        $temperature = (float)$temperatureInput;

        if ($temperature < -40 || $temperature > 125) {
            throw new Exception("Temperature outside accepted range.");
        }
    }


    // ======================================
    // 7. VALIDATE MOVEMENT
    // ======================================

    if ($movementInput !== null) {

        if ($movementInput !== '0' && $movementInput !== '1') {
            throw new Exception("Movement must be 0 or 1.");
        }

        $movement = (int)$movementInput;
    }


    // ======================================
    // 8. GENERATE TIMESTAMP
    // ======================================

    $timestamp = date('Y-m-d H:i:s');


    // ======================================
    // 9. INSERT INTO DATABASE
    // ======================================

    $pdo->beginTransaction();


    // --------------------------------------
    // HEART RATE
    // --------------------------------------

    if ($bpmInput !== null) {

        $sql = "INSERT INTO MedicionFrecuenciaCardiaca
                (macAddress, `timestamp`, frecuenciaCardiaca)
                VALUES (?, ?, ?)";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            $mac,
            $timestamp,
            $bpm
        ]);
    }


    // --------------------------------------
    // OXYGEN SATURATION
    // --------------------------------------

    if ($spo2Input !== null) {

        $sql = "INSERT INTO MedicionOximetria
                (macAddress, `timestamp`, oximetria)
                VALUES (?, ?, ?)";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            $mac,
            $timestamp,
            $spo2
        ]);
    }


    // --------------------------------------
    // TEMPERATURE
    // --------------------------------------

    if ($temperatureInput !== null) {

        $sql = "INSERT INTO MedicionTemperatura
                (macAddress, `timestamp`, temperatura)
                VALUES (?, ?, ?)";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            $mac,
            $timestamp,
            $temperature
        ]);
    }


    // --------------------------------------
    // MOVEMENT
    // --------------------------------------

    if ($movementInput !== null) {

        $sql = "INSERT INTO MedicionMovimiento
                (macAddress, `timestamp`, movimiento)
                VALUES (?, ?, ?)";

        $stmt = $pdo->prepare($sql);

        $stmt->execute([
            $mac,
            $timestamp,
            $movement
        ]);
    }


    // ======================================
    // 10. COMMIT TRANSACTION
    // ======================================

    $pdo->commit();


    // ======================================
    // 11. SEND SUCCESS RESPONSE
    // ======================================

    echo json_encode([

        "status" => "success",

        "message" => "Measurements saved successfully.",

        "mac" => $mac,

        "timestamp" => $timestamp,

        "measurements" => [

            "bpm" => $bpmInput !== null ? $bpm : null,

            "spo2" => $spo2Input !== null ? $spo2 : null,

            "temperature" => $temperatureInput !== null ? $temperature : null,

            "movement" => $movementInput !== null ? $movement : null

        ]

    ]);


} catch (Throwable $e) {

    // Roll back if an insertion fails

    if (isset($pdo) && $pdo->inTransaction()) {
        $pdo->rollBack();
    }

    http_response_code(400);

    echo json_encode([

        "status" => "error",

        "message" => $e->getMessage()

    ]);

}

?>
