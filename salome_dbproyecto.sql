-- --------------------------------------------------------
-- Host:                         127.0.0.1
-- Versión del servidor:         26.10.0 - MySQL Community Server - GPL
-- SO del servidor:              Win64
-- HeidiSQL Versión:             12.1.0.6537
-- --------------------------------------------------------

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET NAMES utf8 */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;


-- Volcando estructura de base de datos para salome_dbproyecto
CREATE DATABASE IF NOT EXISTS `salome_dbproyecto` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `salome_dbproyecto`;

-- Volcando estructura para tabla salome_dbproyecto.auth_group
DROP TABLE IF EXISTS `auth_group`;
CREATE TABLE IF NOT EXISTS `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.auth_group: ~5 rows (aproximadamente)
DELETE FROM `auth_group`;
INSERT INTO `auth_group` (`id`, `name`) VALUES
	(1, 'Administración'),
	(5, 'Clientes Finales'),
	(3, 'Comercial'),
	(2, 'Contabilidad'),
	(4, 'Técnicos');

-- Volcando estructura para tabla salome_dbproyecto.auth_group_permissions
DROP TABLE IF EXISTS `auth_group_permissions`;
CREATE TABLE IF NOT EXISTS `auth_group_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `group_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_group_permissions_group_id_permission_id_0cd325b0_uniq` (`group_id`,`permission_id`),
  KEY `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_group_permissio_permission_id_84c5c92e_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_group_permissions_group_id_b120cbf9_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.auth_group_permissions: ~0 rows (aproximadamente)
DELETE FROM `auth_group_permissions`;

-- Volcando estructura para tabla salome_dbproyecto.auth_permission
DROP TABLE IF EXISTS `auth_permission`;
CREATE TABLE IF NOT EXISTS `auth_permission` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(255) NOT NULL,
  `content_type_id` int NOT NULL,
  `codename` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_permission_content_type_id_codename_01ab375a_uniq` (`content_type_id`,`codename`),
  CONSTRAINT `auth_permission_content_type_id_2f476e4b_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=76 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.auth_permission: ~48 rows (aproximadamente)
DELETE FROM `auth_permission`;
INSERT INTO `auth_permission` (`id`, `name`, `content_type_id`, `codename`) VALUES
	(1, 'Añadir Pedidos', 1, 'add_pedidos'),
	(2, 'Editar Pedidos', 1, 'edit_pedidos'),
	(3, 'Borrar Pedidos', 1, 'del_pedidos'),
	(4, 'Listar Pedidos', 1, 'list_pedidos'),
	(5, 'Añdir Usuarios', 3, 'add_usuarios'),
	(6, 'Editar Usuarios', 3, 'edit_usuarios'),
	(7, 'Borrar Usuarios', 3, 'del_usuarios'),
	(8, 'Listar Usuarios', 3, 'listl_usuarios'),
	(9, 'Añadir Productos', 2, 'add_productos'),
	(10, 'Editar Productos', 2, 'edit_productos'),
	(11, 'Borrar Productos', 2, 'del_productos'),
	(12, 'Listar Productos', 2, 'list_productos'),
	(13, 'Añadir Clientes', 4, 'add_clientes'),
	(14, 'Editar Clientes', 4, 'edit_clientes'),
	(15, 'Borrar Clientes', 4, 'del_clientes'),
	(16, 'Listar Clientes', 4, 'list_clientes'),
	(17, 'Añadir Incidencias', 5, 'add_incidencias'),
	(18, 'Editar Incidencias', 5, 'edit_incidencias'),
	(19, 'Borrar Incidencias', 5, 'del_incidencias'),
	(20, 'Listar Incidencias', 5, 'list_incidencias'),
	(21, 'Añadir Grupos', 6, 'add_grupos'),
	(22, 'Editar Grupos', 6, 'edit_grupos'),
	(23, 'Borrar Grupos', 6, 'del_grupos'),
	(24, 'Listar Grupos', 6, 'list_grupos'),
	(52, 'Can add log entry', 1, 'add_logentry'),
	(53, 'Can change log entry', 1, 'change_logentry'),
	(54, 'Can delete log entry', 1, 'delete_logentry'),
	(55, 'Can view log entry', 1, 'view_logentry'),
	(56, 'Can add permission', 3, 'add_permission'),
	(57, 'Can change permission', 3, 'change_permission'),
	(58, 'Can delete permission', 3, 'delete_permission'),
	(59, 'Can view permission', 3, 'view_permission'),
	(60, 'Can add group', 2, 'add_group'),
	(61, 'Can change group', 2, 'change_group'),
	(62, 'Can delete group', 2, 'delete_group'),
	(63, 'Can view group', 2, 'view_group'),
	(64, 'Can add user', 4, 'add_user'),
	(65, 'Can change user', 4, 'change_user'),
	(66, 'Can delete user', 4, 'delete_user'),
	(67, 'Can view user', 4, 'view_user'),
	(68, 'Can add content type', 5, 'add_contenttype'),
	(69, 'Can change content type', 5, 'change_contenttype'),
	(70, 'Can delete content type', 5, 'delete_contenttype'),
	(71, 'Can view content type', 5, 'view_contenttype'),
	(72, 'Can add session', 6, 'add_session'),
	(73, 'Can change session', 6, 'change_session'),
	(74, 'Can delete session', 6, 'delete_session'),
	(75, 'Can view session', 6, 'view_session');

-- Volcando estructura para tabla salome_dbproyecto.auth_user
DROP TABLE IF EXISTS `auth_user`;
CREATE TABLE IF NOT EXISTS `auth_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `password` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `email` varchar(100) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=105 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.auth_user: ~3 rows (aproximadamente)
DELETE FROM `auth_user`;
INSERT INTO `auth_user` (`id`, `password`, `last_login`, `is_superuser`, `username`, `first_name`, `last_name`, `email`, `is_staff`, `is_active`, `date_joined`) VALUES
	(1, 'pbkdf2_sha256$1500000$1XiE6p4seq72TNWV6CjIVg$uEcFCLuS012lhLEgxGdC2HCeylixQHg2Ry23nQygRlY=', '2026-12-07 14:01:24.126271', 1, 'admin', '', '', 'hedwig.cotu@gmail.com', 1, 1, '2026-10-27 15:49:59.006357'),
	(4, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-01-29 14:00:00.000000', 0, 'elena.dominguez4', 'Elena', 'Domínguez Navarro', 'elena.dominguez4@example.com', 0, 1, '2025-01-19 14:00:00.000000'),
	(5, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-01-30 15:00:00.000000', 0, 'pedro.gil5', 'Pedro', 'Gil Serrano', 'pedro.gil5@example.com', 0, 1, '2025-01-20 15:00:00.000000'),
	(6, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-01-31 16:00:00.000000', 0, 'elena.ramos6', 'Elena', 'Ramos Jiménez', 'elena.ramos6@example.com', 0, 1, '2025-01-21 16:00:00.000000'),
	(7, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-01 17:00:00.000000', 0, 'alberto.gutierrez7', 'Alberto', 'Gutiérrez Gómez', 'alberto.gutierrez7@example.com', 0, 1, '2025-01-22 17:00:00.000000'),
	(8, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-02 10:00:00.000000', 0, 'rocio.rodriguez8', 'Rocío', 'Rodríguez Romero', 'rocio.rodriguez8@example.com', 0, 1, '2025-01-23 18:00:00.000000'),
	(9, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-03 11:00:00.000000', 0, 'alberto.alonso9', 'Alberto', 'Alonso Sánchez', 'alberto.alonso9@example.com', 0, 1, '2025-01-24 19:00:00.000000'),
	(10, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-04 12:00:00.000000', 0, 'cristina.rodriguez10', 'Cristina', 'Rodríguez Serrano', 'cristina.rodriguez10@example.com', 0, 1, '2025-01-25 20:00:00.000000'),
	(11, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-05 13:00:00.000000', 0, 'alberto.ruiz11', 'Alberto', 'Ruiz Sánchez', 'alberto.ruiz11@example.com', 0, 1, '2025-01-26 21:00:00.000000'),
	(12, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-06 14:00:00.000000', 0, 'lorena.navarro12', 'Lorena', 'Navarro Martínez', 'lorena.navarro12@example.com', 0, 1, '2025-01-27 10:00:00.000000'),
	(13, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-07 15:00:00.000000', 0, 'pedro.molina13', 'Pedro', 'Molina Navarro', 'pedro.molina13@example.com', 0, 1, '2025-01-28 11:00:00.000000'),
	(14, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-08 16:00:00.000000', 0, 'carmen.perez14', 'Carmen', 'Pérez Ramírez', 'carmen.perez14@example.com', 0, 1, '2025-01-29 12:00:00.000000'),
	(15, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-09 17:00:00.000000', 0, 'jose.molina15', 'José', 'Molina Alonso', 'jose.molina15@example.com', 0, 1, '2025-01-30 13:00:00.000000'),
	(16, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-10 10:00:00.000000', 0, 'paula.lopez16', 'Paula', 'López Pérez', 'paula.lopez16@example.com', 0, 1, '2025-01-31 14:00:00.000000'),
	(17, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-11 11:00:00.000000', 0, 'fernando.blanco17', 'Fernando', 'Blanco Alonso', 'fernando.blanco17@example.com', 0, 1, '2025-02-01 15:00:00.000000'),
	(18, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-12 12:00:00.000000', 0, 'alba.rodriguez18', 'Alba', 'Rodríguez Ramos', 'alba.rodriguez18@example.com', 0, 1, '2025-02-02 16:00:00.000000'),
	(19, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-13 13:00:00.000000', 0, 'fernando.gutierrez19', 'Fernando', 'Gutiérrez Rodríguez', 'fernando.gutierrez19@example.com', 0, 1, '2025-02-03 17:00:00.000000'),
	(20, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-14 14:00:00.000000', 0, 'paula.romero20', 'Paula', 'Romero Serrano', 'paula.romero20@example.com', 0, 1, '2025-02-04 18:00:00.000000'),
	(21, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-15 15:00:00.000000', 0, 'daniel.fernandez21', 'Daniel', 'Fernández Martín', 'daniel.fernandez21@example.com', 0, 1, '2025-02-05 19:00:00.000000'),
	(22, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-16 16:00:00.000000', 0, 'paula.alvarez22', 'Paula', 'Álvarez Ramos', 'paula.alvarez22@example.com', 0, 1, '2025-02-06 20:00:00.000000'),
	(23, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-17 17:00:00.000000', 0, 'alejandro.ramirez23', 'Alejandro', 'Ramírez Navarro', 'alejandro.ramirez23@example.com', 0, 1, '2025-02-07 21:00:00.000000'),
	(24, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-18 10:00:00.000000', 0, 'marta.romero24', 'Marta', 'Romero Ramos', 'marta.romero24@example.com', 0, 1, '2025-02-08 10:00:00.000000'),
	(25, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-19 11:00:00.000000', 0, 'carlos.fernandez25', 'Carlos', 'Fernández Molina', 'carlos.fernandez25@example.com', 0, 1, '2025-02-09 11:00:00.000000'),
	(26, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-20 12:00:00.000000', 0, 'ana.vazquez26', 'Ana', 'Vázquez Muñoz', 'ana.vazquez26@example.com', 0, 1, '2025-02-10 12:00:00.000000'),
	(27, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-21 13:00:00.000000', 0, 'pablo.romero27', 'Pablo', 'Romero Martínez', 'pablo.romero27@example.com', 0, 1, '2025-02-11 13:00:00.000000'),
	(28, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-22 14:00:00.000000', 0, 'natalia.ramos28', 'Natalia', 'Ramos Vázquez', 'natalia.ramos28@example.com', 0, 1, '2025-02-12 14:00:00.000000'),
	(29, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-23 15:00:00.000000', 0, 'alberto.moreno29', 'Alberto', 'Moreno Blanco', 'alberto.moreno29@example.com', 0, 1, '2025-02-13 15:00:00.000000'),
	(30, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-24 16:00:00.000000', 0, 'ana.jimenez30', 'Ana', 'Jiménez García', 'ana.jimenez30@example.com', 0, 1, '2025-02-14 16:00:00.000000'),
	(31, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-25 17:00:00.000000', 0, 'javier.perez31', 'Javier', 'Pérez Rodríguez', 'javier.perez31@example.com', 0, 1, '2025-02-15 17:00:00.000000'),
	(32, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-26 10:00:00.000000', 0, 'paula.torres32', 'Paula', 'Torres Muñoz', 'paula.torres32@example.com', 0, 1, '2025-02-16 18:00:00.000000'),
	(33, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-27 11:00:00.000000', 0, 'enrique.alonso33', 'Enrique', 'Alonso Muñoz', 'enrique.alonso33@example.com', 0, 1, '2025-02-17 19:00:00.000000'),
	(34, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-02-28 12:00:00.000000', 0, 'laura.torres34', 'Laura', 'Torres Díaz', 'laura.torres34@example.com', 0, 1, '2025-02-18 20:00:00.000000'),
	(35, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-01 13:00:00.000000', 0, 'javier.torres35', 'Javier', 'Torres Navarro', 'javier.torres35@example.com', 0, 1, '2025-02-19 21:00:00.000000'),
	(36, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-02 14:00:00.000000', 0, 'elena.sanchez36', 'Elena', 'Sánchez Romero', 'elena.sanchez36@example.com', 0, 1, '2025-02-20 10:00:00.000000'),
	(37, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-03 15:00:00.000000', 0, 'jorge.perez37', 'Jorge', 'Pérez Serrano', 'jorge.perez37@example.com', 0, 1, '2025-02-21 11:00:00.000000'),
	(38, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-04 16:00:00.000000', 0, 'natalia.ramirez38', 'Natalia', 'Ramírez García', 'natalia.ramirez38@example.com', 0, 1, '2025-02-22 12:00:00.000000'),
	(39, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-05 17:00:00.000000', 0, 'pablo.sanchez39', 'Pablo', 'Sánchez Serrano', 'pablo.sanchez39@example.com', 0, 1, '2025-02-23 13:00:00.000000'),
	(40, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-06 10:00:00.000000', 0, 'rocio.gomez40', 'Rocío', 'Gómez Molina', 'rocio.gomez40@example.com', 0, 1, '2025-02-24 14:00:00.000000'),
	(41, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-07 11:00:00.000000', 0, 'pablo.lopez41', 'Pablo', 'López Sánchez', 'pablo.lopez41@example.com', 0, 1, '2025-02-25 15:00:00.000000'),
	(42, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-08 12:00:00.000000', 0, 'natalia.gonzalez42', 'Natalia', 'González Vázquez', 'natalia.gonzalez42@example.com', 0, 1, '2025-02-26 16:00:00.000000'),
	(43, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-09 13:00:00.000000', 0, 'adrian.molina43', 'Adrián', 'Molina Serrano', 'adrian.molina43@example.com', 0, 1, '2025-02-27 17:00:00.000000'),
	(44, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-10 14:00:00.000000', 0, 'marta.rodriguez44', 'Marta', 'Rodríguez Gutiérrez', 'marta.rodriguez44@example.com', 0, 1, '2025-02-28 18:00:00.000000'),
	(45, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-11 15:00:00.000000', 0, 'enrique.perez45', 'Enrique', 'Pérez Alonso', 'enrique.perez45@example.com', 0, 1, '2025-03-01 19:00:00.000000'),
	(46, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-12 16:00:00.000000', 0, 'irene.jimenez46', 'Irene', 'Jiménez Molina', 'irene.jimenez46@example.com', 0, 1, '2025-03-02 20:00:00.000000'),
	(47, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-13 17:00:00.000000', 0, 'juan.gomez47', 'Juan', 'Gómez Hernández', 'juan.gomez47@example.com', 0, 1, '2025-03-03 21:00:00.000000'),
	(48, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-14 10:00:00.000000', 0, 'beatriz.molina48', 'Beatriz', 'Molina Ramos', 'beatriz.molina48@example.com', 0, 1, '2025-03-04 10:00:00.000000'),
	(49, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-15 11:00:00.000000', 0, 'david.rodriguez49', 'David', 'Rodríguez Romero', 'david.rodriguez49@example.com', 0, 1, '2025-03-05 11:00:00.000000'),
	(50, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-16 12:00:00.000000', 0, 'pilar.blanco50', 'Pilar', 'Blanco Rodríguez', 'pilar.blanco50@example.com', 0, 1, '2025-03-06 12:00:00.000000'),
	(51, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-17 13:00:00.000000', 0, 'alejandro.gutierrez51', 'Alejandro', 'Gutiérrez Gil', 'alejandro.gutierrez51@example.com', 0, 1, '2025-03-07 13:00:00.000000'),
	(52, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-18 14:00:00.000000', 0, 'cristina.molina52', 'Cristina', 'Molina Torres', 'cristina.molina52@example.com', 0, 1, '2025-03-08 14:00:00.000000'),
	(53, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-19 15:00:00.000000', 0, 'david.vazquez53', 'David', 'Vázquez Romero', 'david.vazquez53@example.com', 0, 1, '2025-03-09 15:00:00.000000'),
	(54, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-20 16:00:00.000000', 0, 'beatriz.sanchez54', 'Beatriz', 'Sánchez Torres', 'beatriz.sanchez54@example.com', 0, 1, '2025-03-10 16:00:00.000000'),
	(55, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-21 17:00:00.000000', 0, 'javier.rodriguez55', 'Javier', 'Rodríguez Navarro', 'javier.rodriguez55@example.com', 0, 1, '2025-03-11 17:00:00.000000'),
	(56, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-22 10:00:00.000000', 0, 'paula.martinez56', 'Paula', 'Martínez Vázquez', 'paula.martinez56@example.com', 0, 1, '2025-03-12 18:00:00.000000'),
	(57, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-23 11:00:00.000000', 0, 'carlos.fernandez57', 'Carlos', 'Fernández Rodríguez', 'carlos.fernandez57@example.com', 0, 1, '2025-03-13 19:00:00.000000'),
	(58, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-24 12:00:00.000000', 0, 'silvia.romero58', 'Silvia', 'Romero López', 'silvia.romero58@example.com', 0, 1, '2025-03-14 20:00:00.000000'),
	(59, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-25 13:00:00.000000', 0, 'javier.blanco59', 'Javier', 'Blanco Ruiz', 'javier.blanco59@example.com', 0, 1, '2025-03-15 21:00:00.000000'),
	(60, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-03-26 14:00:00.000000', 0, 'pilar.ramos60', 'Pilar', 'Ramos Romero', 'pilar.ramos60@example.com', 0, 1, '2025-03-16 10:00:00.000000'),
	(61, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-01-26 11:00:00.000000', 0, 'david.garcia1', 'David', 'García Vázquez', 'david.garcia1@example.com', 0, 1, '2025-01-16 11:00:00.000000'),
	(62, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-01-27 12:00:00.000000', 0, 'laura.torres2', 'Laura', 'Torres Vázquez', 'laura.torres2@example.com', 0, 1, '2025-01-17 12:00:00.000000'),
	(63, 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', '2025-01-28 13:00:00.000000', 0, 'carlos.rodriguez3', 'Carlos', 'Rodríguez Sánchez', 'carlos.rodriguez3@example.com', 0, 1, '2025-01-18 13:00:00.000000'),
	(103, 'pbkdf2_sha256$1500000$vywDseRaRd96EhYCGR89YQ$qrcrgR6WZb6PtSEbL/HMRv/riKpdGhV8rhB8Iuz6U38=', '2026-10-30 11:44:57.449121', 0, 'urko', 'Urko', 'Belarri', 'mushu.cotu@gmail.com', 0, 1, '2026-10-29 11:34:09.133132'),
	(104, 'pbkdf2_sha256$1500000$7QI7kUtchRl23Rqxgy0fpM$aEKA8JTqoOaJlVTFiPkdoDd9/4c/AzRTQt0984Pr28Q=', NULL, 0, 'Balú', '', '', 'fawkes.cotu@gmail.com', 0, 1, '2026-10-29 14:08:28.759856');

-- Volcando estructura para tabla salome_dbproyecto.auth_user_groups
DROP TABLE IF EXISTS `auth_user_groups`;
CREATE TABLE IF NOT EXISTS `auth_user_groups` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `group_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_user_groups_user_id_group_id_94350c0c_uniq` (`user_id`,`group_id`),
  KEY `auth_user_groups_group_id_97559544_fk_auth_group_id` (`group_id`),
  CONSTRAINT `auth_user_groups_group_id_97559544_fk_auth_group_id` FOREIGN KEY (`group_id`) REFERENCES `auth_group` (`id`),
  CONSTRAINT `auth_user_groups_user_id_6a12ed8b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=65 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.auth_user_groups: ~4 rows (aproximadamente)
DELETE FROM `auth_user_groups`;
INSERT INTO `auth_user_groups` (`id`, `user_id`, `group_id`) VALUES
	(1, 1, 1),
	(2, 1, 5),
	(64, 4, 5),
	(5, 5, 5),
	(6, 6, 5),
	(7, 7, 5),
	(8, 8, 5),
	(9, 9, 5),
	(10, 10, 5),
	(11, 11, 5),
	(12, 12, 5),
	(13, 13, 5),
	(14, 14, 5),
	(15, 15, 5),
	(16, 16, 5),
	(17, 17, 5),
	(18, 18, 5),
	(19, 19, 5),
	(20, 20, 5),
	(21, 21, 5),
	(22, 22, 5),
	(23, 23, 5),
	(24, 24, 5),
	(25, 25, 5),
	(26, 26, 5),
	(27, 27, 5),
	(28, 28, 5),
	(29, 29, 5),
	(30, 30, 5),
	(31, 31, 5),
	(32, 32, 5),
	(33, 33, 5),
	(34, 34, 5),
	(35, 35, 5),
	(36, 36, 5),
	(37, 37, 5),
	(38, 38, 5),
	(39, 39, 5),
	(40, 40, 5),
	(41, 41, 5),
	(42, 42, 5),
	(43, 43, 5),
	(44, 44, 5),
	(45, 45, 5),
	(46, 46, 5),
	(47, 47, 5),
	(48, 48, 5),
	(49, 49, 5),
	(50, 50, 5),
	(51, 51, 5),
	(52, 52, 5),
	(53, 53, 5),
	(54, 54, 5),
	(55, 55, 5),
	(56, 56, 5),
	(57, 57, 5),
	(58, 58, 5),
	(59, 59, 5),
	(60, 60, 5),
	(61, 61, 5),
	(62, 62, 5),
	(63, 63, 5),
	(3, 103, 5),
	(4, 104, 4);

-- Volcando estructura para tabla salome_dbproyecto.auth_user_user_permissions
DROP TABLE IF EXISTS `auth_user_user_permissions`;
CREATE TABLE IF NOT EXISTS `auth_user_user_permissions` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `permission_id` int NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `auth_user_user_permissions_user_id_permission_id_14a6b632_uniq` (`user_id`,`permission_id`),
  KEY `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` (`permission_id`),
  CONSTRAINT `auth_user_user_permi_permission_id_1fbb5f2c_fk_auth_perm` FOREIGN KEY (`permission_id`) REFERENCES `auth_permission` (`id`),
  CONSTRAINT `auth_user_user_permissions_user_id_a95ead1b_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.auth_user_user_permissions: ~0 rows (aproximadamente)
DELETE FROM `auth_user_user_permissions`;

-- Volcando estructura para tabla salome_dbproyecto.clientes
DROP TABLE IF EXISTS `clientes`;
CREATE TABLE IF NOT EXISTS `clientes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `dni` varchar(100) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(150) CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci NOT NULL,
  `nombre` varchar(50) DEFAULT NULL,
  `apellidos` varchar(100) DEFAULT NULL,
  `razon_social` varchar(100) DEFAULT NULL,
  `direccion` varchar(150) DEFAULT NULL,
  `cp` varchar(5) DEFAULT NULL,
  `localidad` varchar(150) DEFAULT NULL,
  `provincia` varchar(75) DEFAULT NULL,
  `pais` varchar(50) DEFAULT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`),
  KEY `FK_clientes_user` (`user_id`),
  CONSTRAINT `FK_clientes_user` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`) ON DELETE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=64 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.clientes: ~0 rows (aproximadamente)
DELETE FROM `clientes`;
INSERT INTO `clientes` (`id`, `user_id`, `dni`, `email`, `password`, `nombre`, `apellidos`, `razon_social`, `direccion`, `cp`, `localidad`, `provincia`, `pais`) VALUES
	(1, 103, '1234567L', 'mushu.cotu@gmail.com', '', 'Urko', 'Belarri', 'Cliente Urko', 'C/Calle, 55 ', '24010', 'León', 'León', 'España'),
	(4, 4, '14938268K', 'elena.dominguez4@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Elena', 'Domínguez Navarro', NULL, 'Avenida Colón, 76', '18063', 'Granada', 'Granada', 'España'),
	(5, 5, '16172835V', 'pedro.gil5@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pedro', 'Gil Serrano', 'Comercial Gil S.A.', 'Ronda Real, 44', '28030', 'Madrid', 'Madrid', 'España'),
	(6, 6, '17407402J', 'elena.ramos6@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Elena', 'Ramos Jiménez', NULL, 'Plaza Mayor, 46', '41021', 'Sevilla', 'Sevilla', 'España'),
	(7, 7, '18641969D', 'alberto.gutierrez7@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alberto', 'Gutiérrez Gómez', NULL, 'Camino Mayor, 119', '08068', 'Barcelona', 'Barcelona', 'España'),
	(8, 8, '19876536M', 'rocio.rodriguez8@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Rocío', 'Rodríguez Romero', NULL, 'Camino Jacinto Benavente, 111', '48090', 'Bilbao', 'Vizcaya', 'España'),
	(9, 9, '21111103R', 'alberto.alonso9@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alberto', 'Alonso Sánchez', NULL, 'Ronda San Fernando, 99', '46015', 'Valencia', 'Valencia', 'España'),
	(10, 10, '22345670C', 'cristina.rodriguez10@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Cristina', 'Rodríguez Serrano', 'Logística Rodríguez S.A.', 'Plaza Castellana, 59', '07022', 'Palma', 'Baleares', 'España'),
	(11, 11, '23580237Q', 'alberto.ruiz11@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alberto', 'Ruiz Sánchez', NULL, 'Ronda Andalucía, 10', '35099', 'Las Palmas', 'Las Palmas', 'España'),
	(12, 12, '24814804N', 'lorena.navarro12@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Lorena', 'Navarro Martínez', NULL, 'Avenida Colón, 49', '18041', 'Granada', 'Granada', 'España'),
	(13, 13, '26049371P', 'pedro.molina13@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pedro', 'Molina Navarro', NULL, 'Ronda Constitución, 108', '18038', 'Granada', 'Granada', 'España'),
	(14, 14, '27283938G', 'carmen.perez14@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Carmen', 'Pérez Ramírez', NULL, 'Plaza Castellana, 9', '08050', 'Barcelona', 'Barcelona', 'España'),
	(15, 15, '28518505T', 'jose.molina15@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'José', 'Molina Alonso', 'Suministros Molina S.A.', 'Ronda Colón, 51', '03037', 'Alicante', 'Alicante', 'España'),
	(16, 16, '29753072L', 'paula.lopez16@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Paula', 'López Pérez', NULL, 'Paseo España, 75', '18078', 'Granada', 'Granada', 'España'),
	(17, 17, '30987639S', 'fernando.blanco17@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Fernando', 'Blanco Alonso', NULL, 'Avenida Alcalá, 66', '47056', 'Valladolid', 'Valladolid', 'España'),
	(18, 18, '32222206B', 'alba.rodriguez18@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alba', 'Rodríguez Ramos', NULL, 'Avenida Andalucía, 21', '08024', 'Barcelona', 'Barcelona', 'España'),
	(19, 19, '33456773F', 'fernando.gutierrez19@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Fernando', 'Gutiérrez Rodríguez', NULL, 'Camino Colón, 68', '47058', 'Valladolid', 'Valladolid', 'España'),
	(20, 20, '34691340A', 'paula.romero20@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Paula', 'Romero Serrano', 'Talleres Romero Pyme S.L.', 'Ronda Mayor, 88', '28097', 'Madrid', 'Madrid', 'España'),
	(21, 21, '35925907E', 'daniel.fernandez21@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Daniel', 'Fernández Martín', NULL, 'Plaza Gran Vía, 93', '36230', 'Vigo', 'Pontevedra', 'España'),
	(22, 22, '37160474H', 'paula.alvarez22@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Paula', 'Álvarez Ramos', NULL, 'Calle Prado, 81', '29074', 'Málaga', 'Málaga', 'España'),
	(23, 23, '38395041Z', 'alejandro.ramirez23@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alejandro', 'Ramírez Navarro', NULL, 'Avenida Alcalá, 48', '15087', 'A Coruña', 'A Coruña', 'España'),
	(24, 24, '39629608X', 'marta.romero24@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Marta', 'Romero Ramos', NULL, 'Camino Constitución, 63', '15010', 'A Coruña', 'A Coruña', 'España'),
	(25, 25, '40864175Y', 'carlos.fernandez25@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Carlos', 'Fernández Molina', 'Asesoría Fernández S.L.', 'Avenida Gran Vía, 31', '14049', 'Córdoba', 'Córdoba', 'España'),
	(26, 26, '42098742W', 'ana.vazquez26@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Ana', 'Vázquez Muñoz', NULL, 'Avenida Alcalá, 85', '46078', 'Valencia', 'Valencia', 'España'),
	(27, 27, '43333309K', 'pablo.romero27@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pablo', 'Romero Martínez', NULL, 'Camino Real, 28', '35077', 'Las Palmas', 'Las Palmas', 'España'),
	(28, 28, '44567876V', 'natalia.ramos28@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Natalia', 'Ramos Vázquez', NULL, 'Plaza Andalucía, 84', '30049', 'Murcia', 'Murcia', 'España'),
	(29, 29, '45802443J', 'alberto.moreno29@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alberto', 'Moreno Blanco', NULL, 'Calle San Fernando, 29', '15067', 'A Coruña', 'A Coruña', 'España'),
	(30, 30, '47037010D', 'ana.jimenez30@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Ana', 'Jiménez García', 'Servicios Jiménez S.L.', 'Avenida Cervantes, 29', '03280', 'Elche', 'Alicante', 'España'),
	(31, 31, '48271577M', 'javier.perez31@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Javier', 'Pérez Rodríguez', NULL, 'Calle Goya, 31', '08052', 'Barcelona', 'Barcelona', 'España'),
	(32, 32, '49506144R', 'paula.torres32@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Paula', 'Torres Muñoz', NULL, 'Avenida España, 120', '30079', 'Murcia', 'Murcia', 'España'),
	(33, 33, '50740711C', 'enrique.alonso33@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Enrique', 'Alonso Muñoz', NULL, 'Plaza San Fernando, 13', '07070', 'Palma', 'Baleares', 'España'),
	(34, 34, '51975278Q', 'laura.torres34@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Laura', 'Torres Díaz', NULL, 'Plaza Colón, 111', '14064', 'Córdoba', 'Córdoba', 'España'),
	(35, 35, '53209845N', 'javier.torres35@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Javier', 'Torres Navarro', 'Distribuciones Torres S.A.', 'Plaza España, 44', '41017', 'Sevilla', 'Sevilla', 'España'),
	(36, 36, '54444412P', 'elena.sanchez36@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Elena', 'Sánchez Romero', NULL, 'Plaza Alcalá, 36', '33227', 'Gijón', 'Asturias', 'España'),
	(37, 37, '55678979G', 'jorge.perez37@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Jorge', 'Pérez Serrano', NULL, 'Camino Mayor, 7', '46066', 'Valencia', 'Valencia', 'España'),
	(38, 38, '56913546T', 'natalia.ramirez38@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Natalia', 'Ramírez García', NULL, 'Avenida Real, 63', '46040', 'Valencia', 'Valencia', 'España'),
	(39, 39, '58148113L', 'pablo.sanchez39@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pablo', 'Sánchez Serrano', NULL, 'Avenida Real, 1', '47017', 'Valladolid', 'Valladolid', 'España'),
	(40, 40, '59382680S', 'rocio.gomez40@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Rocío', 'Gómez Molina', 'Talleres Gómez Norte S.A.', 'Plaza España, 94', '33246', 'Gijón', 'Asturias', 'España'),
	(41, 41, '60617247B', 'pablo.lopez41@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pablo', 'López Sánchez', NULL, 'Calle Cervantes, 95', '48037', 'Bilbao', 'Vizcaya', 'España'),
	(42, 42, '61851814F', 'natalia.gonzalez42@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Natalia', 'González Vázquez', NULL, 'Calle Cervantes, 62', '03017', 'Alicante', 'Alicante', 'España'),
	(43, 43, '63086381A', 'adrian.molina43@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Adrián', 'Molina Serrano', NULL, 'Calle Goya, 11', '15030', 'A Coruña', 'A Coruña', 'España'),
	(44, 44, '64320948E', 'marta.rodriguez44@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Marta', 'Rodríguez Gutiérrez', NULL, 'Avenida Real, 16', '46096', 'Valencia', 'Valencia', 'España'),
	(45, 45, '65555515H', 'enrique.perez45@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Enrique', 'Pérez Alonso', 'Asesoría Pérez Iberia S.L.', 'Camino Mayor, 54', '33015', 'Oviedo', 'Asturias', 'España'),
	(46, 46, '66790082Z', 'irene.jimenez46@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Irene', 'Jiménez Molina', NULL, 'Ronda España, 41', '35036', 'Las Palmas', 'Las Palmas', 'España'),
	(47, 47, '68024649X', 'juan.gomez47@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Juan', 'Gómez Hernández', NULL, 'Ronda Castellana, 59', '50095', 'Zaragoza', 'Zaragoza', 'España'),
	(48, 48, '69259216Y', 'beatriz.molina48@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Beatriz', 'Molina Ramos', NULL, 'Plaza Cervantes, 73', '46011', 'Valencia', 'Valencia', 'España'),
	(49, 49, '70493783W', 'david.rodriguez49@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'David', 'Rodríguez Romero', NULL, 'Paseo Alcalá, 120', '30074', 'Murcia', 'Murcia', 'España'),
	(50, 50, '71728350K', 'pilar.blanco50@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pilar', 'Blanco Rodríguez', 'Talleres Blanco Norte S.A.', 'Paseo Alcalá, 57', '07057', 'Palma', 'Baleares', 'España'),
	(51, 51, '72962917V', 'alejandro.gutierrez51@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Alejandro', 'Gutiérrez Gil', NULL, 'Ronda Prado, 71', '15011', 'A Coruña', 'A Coruña', 'España'),
	(52, 52, '74197484J', 'cristina.molina52@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Cristina', 'Molina Torres', NULL, 'Paseo Mayor, 114', '41027', 'Sevilla', 'Sevilla', 'España'),
	(53, 53, '75432051D', 'david.vazquez53@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'David', 'Vázquez Romero', NULL, 'Paseo Cervantes, 27', '50044', 'Zaragoza', 'Zaragoza', 'España'),
	(54, 54, '76666618M', 'beatriz.sanchez54@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Beatriz', 'Sánchez Torres', NULL, 'Plaza Castellana, 116', '35074', 'Las Palmas', 'Las Palmas', 'España'),
	(55, 55, '77901185R', 'javier.rodriguez55@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Javier', 'Rodríguez Navarro', 'Soluciones Rodríguez Norte S.A.', 'Calle Gran Vía, 43', '36245', 'Vigo', 'Pontevedra', 'España'),
	(56, 56, '79135752C', 'paula.martinez56@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Paula', 'Martínez Vázquez', NULL, 'Ronda Real, 72', '33280', 'Gijón', 'Asturias', 'España'),
	(57, 57, '80370319Q', 'carlos.fernandez57@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Carlos', 'Fernández Rodríguez', NULL, 'Calle Prado, 48', '50079', 'Zaragoza', 'Zaragoza', 'España'),
	(58, 58, '81604886N', 'silvia.romero58@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Silvia', 'Romero López', NULL, 'Calle Castellana, 47', '36226', 'Vigo', 'Pontevedra', 'España'),
	(59, 59, '82839453P', 'javier.blanco59@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Javier', 'Blanco Ruiz', NULL, 'Avenida Andalucía, 14', '30097', 'Murcia', 'Murcia', 'España'),
	(60, 60, '84074020G', 'pilar.ramos60@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Pilar', 'Ramos Romero', 'Tecnología Ramos S.A.', 'Ronda Alcalá, 119', '36289', 'Vigo', 'Pontevedra', 'España'),
	(61, 61, '11234567X', 'david.garcia1@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'David', 'García Vázquez', NULL, 'Avenida Alcalá, 95', '35041', 'Las Palmas', 'Las Palmas', 'España'),
	(62, 62, '12469134Y', 'laura.torres2@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Laura', 'Torres Vázquez', NULL, 'Camino Real, 5', '18021', 'Granada', 'Granada', 'España'),
	(63, 63, '13703701W', 'carlos.rodriguez3@example.com', 'pbkdf2_sha256$320000$demoSalt123$e8B/x4k9J3zK9L0mN1oP2qR3sT4uV5wX6yZ7a8b9c0d=', 'Carlos', 'Rodríguez Sánchez', NULL, 'Camino Gran Vía, 72', '07074', 'Palma', 'Baleares', 'España');

-- Volcando estructura para tabla salome_dbproyecto.django_admin_log
DROP TABLE IF EXISTS `django_admin_log`;
CREATE TABLE IF NOT EXISTS `django_admin_log` (
  `id` int NOT NULL AUTO_INCREMENT,
  `action_time` datetime(6) NOT NULL,
  `object_id` longtext,
  `object_repr` varchar(200) NOT NULL,
  `action_flag` smallint unsigned NOT NULL,
  `change_message` longtext NOT NULL,
  `content_type_id` int DEFAULT NULL,
  `user_id` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `django_admin_log_content_type_id_c4bce8eb_fk_django_co` (`content_type_id`),
  KEY `django_admin_log_user_id_c564eba6_fk_auth_user_id` (`user_id`),
  CONSTRAINT `django_admin_log_content_type_id_c4bce8eb_fk_django_co` FOREIGN KEY (`content_type_id`) REFERENCES `django_content_type` (`id`),
  CONSTRAINT `django_admin_log_user_id_c564eba6_fk_auth_user_id` FOREIGN KEY (`user_id`) REFERENCES `auth_user` (`id`),
  CONSTRAINT `django_admin_log_chk_1` CHECK ((`action_flag` >= 0))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.django_admin_log: ~0 rows (aproximadamente)
DELETE FROM `django_admin_log`;

-- Volcando estructura para tabla salome_dbproyecto.django_content_type
DROP TABLE IF EXISTS `django_content_type`;
CREATE TABLE IF NOT EXISTS `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.django_content_type: ~6 rows (aproximadamente)
DELETE FROM `django_content_type`;
INSERT INTO `django_content_type` (`id`, `app_label`, `model`) VALUES
	(1, 'admin', 'logentry'),
	(2, 'auth', 'group'),
	(3, 'auth', 'permission'),
	(4, 'auth', 'user'),
	(5, 'contenttypes', 'contenttype'),
	(6, 'sessions', 'session');

-- Volcando estructura para tabla salome_dbproyecto.django_migrations
DROP TABLE IF EXISTS `django_migrations`;
CREATE TABLE IF NOT EXISTS `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.django_migrations: ~18 rows (aproximadamente)
DELETE FROM `django_migrations`;
INSERT INTO `django_migrations` (`id`, `app`, `name`, `applied`) VALUES
	(1, 'contenttypes', '0001_initial', '2026-10-27 15:48:20.019645'),
	(2, 'auth', '0001_initial', '2026-10-27 15:48:31.958773'),
	(3, 'admin', '0001_initial', '2026-10-27 15:48:34.730544'),
	(4, 'admin', '0002_logentry_remove_auto_add', '2026-10-27 15:48:34.832541'),
	(5, 'admin', '0003_logentry_add_action_flag_choices', '2026-10-27 15:48:34.963073'),
	(6, 'contenttypes', '0002_remove_content_type_name', '2026-10-27 15:48:37.400296'),
	(7, 'auth', '0002_alter_permission_name_max_length', '2026-10-27 15:48:38.861131'),
	(8, 'auth', '0003_alter_user_email_max_length', '2026-10-27 15:48:39.103955'),
	(9, 'auth', '0004_alter_user_username_opts', '2026-10-27 15:48:39.199533'),
	(10, 'auth', '0005_alter_user_last_login_null', '2026-10-27 15:48:40.267333'),
	(11, 'auth', '0006_require_contenttypes_0002', '2026-10-27 15:48:40.346545'),
	(12, 'auth', '0007_alter_validators_add_error_messages', '2026-10-27 15:48:40.461281'),
	(13, 'auth', '0008_alter_user_username_max_length', '2026-10-27 15:48:41.727982'),
	(14, 'auth', '0009_alter_user_last_name_max_length', '2026-10-27 15:48:42.916627'),
	(15, 'auth', '0010_alter_group_name_max_length', '2026-10-27 15:48:43.243883'),
	(16, 'auth', '0011_update_proxy_permissions', '2026-10-27 15:48:43.485917'),
	(17, 'auth', '0012_alter_user_first_name_max_length', '2026-10-27 15:48:44.688183'),
	(18, 'sessions', '0001_initial', '2026-10-27 15:48:45.440169');

-- Volcando estructura para tabla salome_dbproyecto.django_session
DROP TABLE IF EXISTS `django_session`;
CREATE TABLE IF NOT EXISTS `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.django_session: ~11 rows (aproximadamente)
DELETE FROM `django_session`;
INSERT INTO `django_session` (`session_key`, `session_data`, `expire_date`) VALUES
	('ctve3maqevop9y7t4jfjf466peb5l9av', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xaZHQ:kcj8dMnDYiU7SD-xMcU0wExWcTbRFpq7lvPeFcaA-6U', '2026-12-21 14:01:24.242401'),
	('gv3ilct7svt542uii0wid8i88go6bsf8', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xM0TP:XvTb96NnSfJd7NsYS86HDBJgzxjmsYEGyDvyduC858I', '2026-11-11 10:01:35.548579'),
	('itsf60tmnw7yqkfebsedsamltqm992ie', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xM0ao:l-y0Ehuit4FLKfIUhoqPzh7rop7yB0-YehpmDXpQTqA', '2026-11-11 10:09:14.584025'),
	('lk2pixruoycwkfgxh8wj5ij59s9vp94o', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xM2JF:BH5pz8-V2Qs3rbYH2vU6p2jZC0_kVwszc-XGtKlCgs0', '2026-11-11 11:59:13.829892'),
	('m6ag2bzj8ko42ppzttubf58bx41wpq2v', '.eJxVjDsOwjAQRO_iGll24lVsSnrOYO16d3EAJVI-VcTdSaQUUEwz781sJuO61LzOMuWezdV415rLb0tYXjIciJ84PEZbxmGZerKHYk862_vI8r6d7t9Bxbnu6wKOBYImAVDuSmSG5LENhKp7KGlE7zBSI1Qaxq5pVUOi5AEFi_l8AW0sOkQ:1xMl2X:_OeIOnkqw2ieXhWql5yu51vSTyfgGY05d4E479Lk7CU', '2026-11-13 11:44:57.618635'),
	('msuyg5dk264vhvgxwlz7n3zk5gnm91n1', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xM2JE:WS2ZWevISvmIxX0pIOIecMwFpFMbMdR7eUdGBx5Ezdg', '2026-11-11 11:59:12.000766'),
	('s9op4hrnxpsjkv2oksjs096mv88y6brh', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xa8hb:FNhf_YctH5d5Ne2P40nmBsqvh5sl22x1BGDmZ3OIdjU', '2026-12-20 09:38:39.856581'),
	('tpk7290arsp01zjjj6r1gm3hycjsggte', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xaZGj:vXw2xdHA3wFsa-V3VbURR31xKWWDsP4ewt-A2qQBrLs', '2026-12-21 14:00:41.984793'),
	('twz0zhfgvqg09mrth9ici0ykd3gegpq7', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xa8hd:8UTN_XZO8zJCPk5E7WL3A-g1L8M7PoCmqExaYUwCva0', '2026-12-20 09:38:41.343552'),
	('vaofhnl7dcje5u069uawze3c535v17n4', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xM0dH:E4Ne717Cu5qpR8_cFai_bJAqMwsO-bLdFcb0Mt7Q_GA', '2026-11-11 10:11:47.570128'),
	('wbhbylnrooekuc2xs37i7ldc6bgin6zr', '.eJxVjMsOwiAQRf-FtSHDKxSX7v0GwgyDVA0kpV0Z_12bdKHbe865LxHTtta4DV7inMVZKHH63TDRg9sO8j21W5fU27rMKHdFHnTIa8_8vBzu30FNo35rq0ohZULQHti7qWBg45wDzMwwccDCVLQ3DsEkmyxpE4gZgU0AAPH-AOwJOC4:1xaZHO:VlVv_vhiMU6uPDdxsoot_z-lKChUbbSKfuEDD7vXrWg', '2026-12-21 14:01:22.600561');

-- Volcando estructura para tabla salome_dbproyecto.incidencias
DROP TABLE IF EXISTS `incidencias`;
CREATE TABLE IF NOT EXISTS `incidencias` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_incidencia_padre` int DEFAULT NULL COMMENT 'Si es una reapertura, se crea una incidencia nueva pero tendra una incidencia padre que será original',
  `id_cliente` int NOT NULL,
  `id_tecnico` int NOT NULL,
  `fecha_apertura` datetime DEFAULT NULL,
  `fecha_cierre` datetime DEFAULT NULL,
  `descripcion` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `solucion` mediumtext CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci,
  `estado` tinyint(1) NOT NULL DEFAULT '1' COMMENT '1 Pendiente, 2 Procesando, 3 Cerrado',
  PRIMARY KEY (`id`),
  KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.incidencias: ~2 rows (aproximadamente)
DELETE FROM `incidencias`;
INSERT INTO `incidencias` (`id`, `id_incidencia_padre`, `id_cliente`, `id_tecnico`, `fecha_apertura`, `fecha_cierre`, `descripcion`, `solucion`, `estado`) VALUES
	(1, NULL, 52, 104, '2026-10-29 14:15:09', '2026-10-29 14:17:23', 'Prueba', 'Se cerro sin mirar', 3),
	(2, 1, 52, 104, '2026-10-29 14:24:13', NULL, 'REABIERTO: Prueba', NULL, 1);

-- Volcando estructura para tabla salome_dbproyecto.pedidos
DROP TABLE IF EXISTS `pedidos`;
CREATE TABLE IF NOT EXISTS `pedidos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_cliente` int NOT NULL,
  `token` varchar(50) NOT NULL,
  `fecha` datetime DEFAULT NULL,
  `descripcion` varchar(250) DEFAULT NULL,
  `estado` tinyint DEFAULT '1' COMMENT '1 Pendiente, 2 Procesando, 3 Entregado, 4 Cancelado',
  `total` decimal(10,2) NOT NULL,
  PRIMARY KEY (`id`),
  KEY `id` (`id`),
  KEY `FKClientes` (`id_cliente`),
  CONSTRAINT `FKClientes` FOREIGN KEY (`id_cliente`) REFERENCES `clientes` (`id`) ON DELETE RESTRICT
) ENGINE=InnoDB AUTO_INCREMENT=54 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.pedidos: ~3 rows (aproximadamente)
DELETE FROM `pedidos`;
INSERT INTO `pedidos` (`id`, `id_cliente`, `token`, `fecha`, `descripcion`, `estado`, `total`) VALUES
	(1, 52, '', NULL, NULL, 1, 0.00),
	(2, 52, '', NULL, NULL, 1, 0.00),
	(3, 52, 'e2dee1c2-753a-474f-ab50-a4ca33130082', NULL, NULL, 2, 0.00);

-- Volcando estructura para tabla salome_dbproyecto.pedidos_productos
DROP TABLE IF EXISTS `pedidos_productos`;
CREATE TABLE IF NOT EXISTS `pedidos_productos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `id_pedido` int NOT NULL,
  `id_producto` int NOT NULL,
  `precio` float NOT NULL,
  `cantidad` int NOT NULL,
  PRIMARY KEY (`id`),
  KEY `id_producto` (`id_producto`),
  KEY `id_pedido` (`id_pedido`),
  KEY `id` (`id`),
  CONSTRAINT `FKPedidos` FOREIGN KEY (`id_pedido`) REFERENCES `pedidos` (`id`),
  CONSTRAINT `FKProductos` FOREIGN KEY (`id_producto`) REFERENCES `productos` (`id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.pedidos_productos: ~2 rows (aproximadamente)
DELETE FROM `pedidos_productos`;

-- Volcando estructura para tabla salome_dbproyecto.productos
DROP TABLE IF EXISTS `productos`;
CREATE TABLE IF NOT EXISTS `productos` (
  `id` int NOT NULL AUTO_INCREMENT,
  `nombre` varchar(100) DEFAULT NULL,
  `descripcion` mediumtext,
  `img` varchar(50) DEFAULT NULL,
  `precio` float DEFAULT NULL,
  `stock` int DEFAULT '0',
  PRIMARY KEY (`id`),
  UNIQUE KEY `id` (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=4 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla salome_dbproyecto.productos: ~2 rows (aproximadamente)
DELETE FROM `productos`;
INSERT INTO `productos` (`id`, `nombre`, `descripcion`, `img`, `precio`, `stock`) VALUES
	(2, 'Teclado', '', 'productos/dam1.PNG', 10, 200),
	(3, 'Monitor', 'monitor 24 "', 'productos/dam2_uwSrAG4.PNG', 100, 120);

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
