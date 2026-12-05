-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Generation Time: Dec 01, 2026 at 05:09 PM
-- Server version: 10.4.32-MariaDB
-- PHP Version: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Database: `datossommus`
--

-- --------------------------------------------------------

--
-- Table structure for table `correo`
--

CREATE TABLE `correo` (
  `idUsuario` int(11) NOT NULL,
  `correo` varchar(100) NOT NULL,
  `contrasenaHash` varchar(60) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `correo`
--

INSERT INTO `correo` (`idUsuario`, `correo`, `contrasenaHash`) VALUES
(2, 'usuario.prueba@somnus.local', 'TEST_ONLY_NOT_A_REAL_PASSWORD_HASH');

-- --------------------------------------------------------

--
-- Table structure for table `dispositivo`
--

CREATE TABLE `dispositivo` (
  `macAddress` varchar(17) NOT NULL,
  `modelo` varchar(30) NOT NULL,
  `fechaRegistro` date NOT NULL,
  `idPaciente` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `dispositivo`
--

INSERT INTO `dispositivo` (`macAddress`, `modelo`, `fechaRegistro`, `idPaciente`) VALUES
('8C:94:DF:48:EB:94', 'ESP32-S', '2026-11-30', 2);

-- --------------------------------------------------------

--
-- Table structure for table `medicionfrecuenciacardiaca`
--

CREATE TABLE `medicionfrecuenciacardiaca` (
  `macAddress` varchar(17) NOT NULL,
  `timestamp` datetime NOT NULL,
  `frecuenciaCardiaca` smallint(5) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `medicionfrecuenciacardiaca`
--

INSERT INTO `medicionfrecuenciacardiaca` (`macAddress`, `timestamp`, `frecuenciaCardiaca`) VALUES
('8C:94:DF:48:EB:94', '2026-11-30 12:00:39', 166),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:34', 78),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:46', 166),
('8C:94:DF:48:EB:94', '2026-11-30 12:33:36', 187),
('8C:94:DF:48:EB:94', '2026-12-01 09:49:32', 166),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:04', 136),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:27', 150);

-- --------------------------------------------------------

--
-- Table structure for table `medicionmovimiento`
--

CREATE TABLE `medicionmovimiento` (
  `macAddress` varchar(17) NOT NULL,
  `timestamp` datetime NOT NULL,
  `movimiento` tinyint(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `medicionmovimiento`
--

INSERT INTO `medicionmovimiento` (`macAddress`, `timestamp`, `movimiento`) VALUES
('8C:94:DF:48:EB:94', '2026-11-30 12:00:39', 0),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:34', 0),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:46', 0),
('8C:94:DF:48:EB:94', '2026-11-30 12:33:36', 0),
('8C:94:DF:48:EB:94', '2026-12-01 09:49:32', 0),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:04', 0),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:27', 0);

-- --------------------------------------------------------

--
-- Table structure for table `medicionoximetria`
--

CREATE TABLE `medicionoximetria` (
  `macAddress` varchar(17) NOT NULL,
  `timestamp` datetime NOT NULL,
  `oximetria` tinyint(3) UNSIGNED NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `medicionoximetria`
--

INSERT INTO `medicionoximetria` (`macAddress`, `timestamp`, `oximetria`) VALUES
('8C:94:DF:48:EB:94', '2026-11-30 12:00:39', 96),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:34', 94),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:46', 99),
('8C:94:DF:48:EB:94', '2026-11-30 12:33:36', 26),
('8C:94:DF:48:EB:94', '2026-12-01 09:49:32', 96),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:04', 96),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:27', 98);

-- --------------------------------------------------------

--
-- Table structure for table `mediciontemperatura`
--

CREATE TABLE `mediciontemperatura` (
  `macAddress` varchar(17) NOT NULL,
  `timestamp` datetime NOT NULL,
  `temperatura` decimal(4,1) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `mediciontemperatura`
--

INSERT INTO `mediciontemperatura` (`macAddress`, `timestamp`, `temperatura`) VALUES
('8C:94:DF:48:EB:94', '2026-11-30 12:00:39', 23.1),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:34', 20.4),
('8C:94:DF:48:EB:94', '2026-11-30 12:01:46', 19.9),
('8C:94:DF:48:EB:94', '2026-11-30 12:33:36', 20.5),
('8C:94:DF:48:EB:94', '2026-12-01 09:49:32', 23.6),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:04', 26.5),
('8C:94:DF:48:EB:94', '2026-12-01 10:03:27', 26.9);

-- --------------------------------------------------------

--
-- Table structure for table `paciente`
--

CREATE TABLE `paciente` (
  `idPaciente` int(11) NOT NULL,
  `fechaNacimiento` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `paciente`
--

INSERT INTO `paciente` (`idPaciente`, `fechaNacimiento`) VALUES
(2, '2000-01-01');

-- --------------------------------------------------------

--
-- Table structure for table `telefonospaciente`
--

CREATE TABLE `telefonospaciente` (
  `idPaciente` int(11) NOT NULL,
  `telefono` varchar(10) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

-- --------------------------------------------------------

--
-- Table structure for table `usuario`
--

CREATE TABLE `usuario` (
  `idUsuario` int(11) NOT NULL,
  `nombre` varchar(50) NOT NULL,
  `apellidos` varchar(60) NOT NULL,
  `rol` enum('paciente','administrador') NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Dumping data for table `usuario`
--

INSERT INTO `usuario` (`idUsuario`, `nombre`, `apellidos`, `rol`) VALUES
(2, 'Usuario', 'Prueba', 'paciente');

--
-- Indexes for dumped tables
--

--
-- Indexes for table `correo`
--
ALTER TABLE `correo`
  ADD PRIMARY KEY (`correo`),
  ADD KEY `idUsuario` (`idUsuario`);

--
-- Indexes for table `dispositivo`
--
ALTER TABLE `dispositivo`
  ADD PRIMARY KEY (`macAddress`),
  ADD KEY `fk_dispositivo_paciente` (`idPaciente`);

--
-- Indexes for table `medicionfrecuenciacardiaca`
--
ALTER TABLE `medicionfrecuenciacardiaca`
  ADD PRIMARY KEY (`macAddress`,`timestamp`);

--
-- Indexes for table `medicionmovimiento`
--
ALTER TABLE `medicionmovimiento`
  ADD PRIMARY KEY (`macAddress`,`timestamp`);

--
-- Indexes for table `medicionoximetria`
--
ALTER TABLE `medicionoximetria`
  ADD PRIMARY KEY (`macAddress`,`timestamp`);

--
-- Indexes for table `mediciontemperatura`
--
ALTER TABLE `mediciontemperatura`
  ADD PRIMARY KEY (`macAddress`,`timestamp`);

--
-- Indexes for table `paciente`
--
ALTER TABLE `paciente`
  ADD PRIMARY KEY (`idPaciente`);

--
-- Indexes for table `telefonospaciente`
--
ALTER TABLE `telefonospaciente`
  ADD PRIMARY KEY (`idPaciente`,`telefono`);

--
-- Indexes for table `usuario`
--
ALTER TABLE `usuario`
  ADD PRIMARY KEY (`idUsuario`);

--
-- AUTO_INCREMENT for dumped tables
--

--
-- AUTO_INCREMENT for table `usuario`
--
ALTER TABLE `usuario`
  MODIFY `idUsuario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- Constraints for dumped tables
--

--
-- Constraints for table `correo`
--
ALTER TABLE `correo`
  ADD CONSTRAINT `correo_ibfk_1` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`);

--
-- Constraints for table `dispositivo`
--
ALTER TABLE `dispositivo`
  ADD CONSTRAINT `fk_dispositivo_paciente` FOREIGN KEY (`idPaciente`) REFERENCES `paciente` (`idPaciente`) ON UPDATE CASCADE;

--
-- Constraints for table `medicionfrecuenciacardiaca`
--
ALTER TABLE `medicionfrecuenciacardiaca`
  ADD CONSTRAINT `fk_fc_dispositivo` FOREIGN KEY (`macAddress`) REFERENCES `dispositivo` (`macAddress`) ON UPDATE CASCADE;

--
-- Constraints for table `medicionmovimiento`
--
ALTER TABLE `medicionmovimiento`
  ADD CONSTRAINT `fk_movimiento_dispositivo` FOREIGN KEY (`macAddress`) REFERENCES `dispositivo` (`macAddress`) ON UPDATE CASCADE;

--
-- Constraints for table `medicionoximetria`
--
ALTER TABLE `medicionoximetria`
  ADD CONSTRAINT `fk_oximetria_dispositivo` FOREIGN KEY (`macAddress`) REFERENCES `dispositivo` (`macAddress`) ON UPDATE CASCADE;

--
-- Constraints for table `mediciontemperatura`
--
ALTER TABLE `mediciontemperatura`
  ADD CONSTRAINT `fk_temperatura_dispositivo` FOREIGN KEY (`macAddress`) REFERENCES `dispositivo` (`macAddress`) ON UPDATE CASCADE;

--
-- Constraints for table `paciente`
--
ALTER TABLE `paciente`
  ADD CONSTRAINT `fk_paciente_usuario` FOREIGN KEY (`idPaciente`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE;

--
-- Constraints for table `telefonospaciente`
--
ALTER TABLE `telefonospaciente`
  ADD CONSTRAINT `fk_telefonos_paciente` FOREIGN KEY (`idPaciente`) REFERENCES `paciente` (`idPaciente`) ON DELETE CASCADE ON UPDATE CASCADE;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
