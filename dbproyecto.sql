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


-- Volcando estructura de base de datos para dbproyecto
CREATE DATABASE IF NOT EXISTS `salome_dbproyecto` /*!40100 DEFAULT CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci */ /*!80016 DEFAULT ENCRYPTION='N' */;
USE `salome_dbproyecto`;

-- Volcando estructura para tabla dbproyecto.auth_group
DROP TABLE IF EXISTS `auth_group`;
CREATE TABLE IF NOT EXISTS `auth_group` (
  `id` int NOT NULL AUTO_INCREMENT,
  `name` varchar(150) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `name` (`name`)
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.auth_group: ~5 rows (aproximadamente)
DELETE FROM `auth_group`;
INSERT INTO `auth_group` (`id`, `name`) VALUES
	(1, 'Administración'),
	(5, 'Clientes Finales'),
	(3, 'Comercial'),
	(2, 'Contabilidad'),
	(4, 'Técnicos');

-- Volcando estructura para tabla dbproyecto.auth_group_permissions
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

-- Volcando datos para la tabla dbproyecto.auth_group_permissions: ~0 rows (aproximadamente)
DELETE FROM `auth_group_permissions`;

-- Volcando estructura para tabla dbproyecto.auth_permission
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

-- Volcando datos para la tabla dbproyecto.auth_permission: ~48 rows (aproximadamente)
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

-- Volcando estructura para tabla dbproyecto.auth_user
DROP TABLE IF EXISTS `auth_user`;
CREATE TABLE IF NOT EXISTS `auth_user` (
  `id` int NOT NULL AUTO_INCREMENT,
  `password` varchar(128) NOT NULL,
  `last_login` datetime(6) DEFAULT NULL,
  `is_superuser` tinyint(1) NOT NULL,
  `username` varchar(150) NOT NULL,
  `first_name` varchar(150) NOT NULL,
  `last_name` varchar(150) NOT NULL,
  `email` varchar(254) NOT NULL,
  `is_staff` tinyint(1) NOT NULL,
  `is_active` tinyint(1) NOT NULL,
  `date_joined` datetime(6) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `username` (`username`)
) ENGINE=InnoDB AUTO_INCREMENT=105 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.auth_user: ~3 rows (aproximadamente)
DELETE FROM `auth_user`;
INSERT INTO `auth_user` (`id`, `password`, `last_login`, `is_superuser`, `username`, `first_name`, `last_name`, `email`, `is_staff`, `is_active`, `date_joined`) VALUES
	(1, 'pbkdf2_sha256$1500000$1XiE6p4seq72TNWV6CjIVg$uEcFCLuS012lhLEgxGdC2HCeylixQHg2Ry23nQygRlY=', '2026-12-07 14:01:24.126271', 1, 'admin', '', '', 'hedwig.cotu@gmail.com', 1, 1, '2026-10-27 15:49:59.006357'),
	(103, 'pbkdf2_sha256$1500000$vywDseRaRd96EhYCGR89YQ$qrcrgR6WZb6PtSEbL/HMRv/riKpdGhV8rhB8Iuz6U38=', '2026-10-30 11:44:57.449121', 0, 'urko', 'Urko', 'Belarri', 'mushu.cotu@gmail.com', 0, 1, '2026-10-29 11:34:09.133132'),
	(104, 'pbkdf2_sha256$1500000$7QI7kUtchRl23Rqxgy0fpM$aEKA8JTqoOaJlVTFiPkdoDd9/4c/AzRTQt0984Pr28Q=', NULL, 0, 'Balú', '', '', 'fawkes.cotu@gmail.com', 0, 1, '2026-10-29 14:08:28.759856');

-- Volcando estructura para tabla dbproyecto.auth_user_groups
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
) ENGINE=InnoDB AUTO_INCREMENT=56 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.auth_user_groups: ~2 rows (aproximadamente)
DELETE FROM `auth_user_groups`;
INSERT INTO `auth_user_groups` (`id`, `user_id`, `group_id`) VALUES
	(1, 1, 1),
	(2, 1, 5),
	(54, 103, 5),
	(55, 104, 4);

-- Volcando estructura para tabla dbproyecto.auth_user_user_permissions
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

-- Volcando datos para la tabla dbproyecto.auth_user_user_permissions: ~0 rows (aproximadamente)
DELETE FROM `auth_user_user_permissions`;

-- Volcando estructura para tabla dbproyecto.clientes
DROP TABLE IF EXISTS `clientes`;
CREATE TABLE IF NOT EXISTS `clientes` (
  `id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `dni` varchar(100) DEFAULT NULL,
  `email` varchar(100) NOT NULL,
  `password` varchar(30) NOT NULL,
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
) ENGINE=InnoDB AUTO_INCREMENT=53 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.clientes: ~0 rows (aproximadamente)
DELETE FROM `clientes`;
INSERT INTO `clientes` (`id`, `user_id`, `dni`, `email`, `password`, `nombre`, `apellidos`, `razon_social`, `direccion`, `cp`, `localidad`, `provincia`, `pais`) VALUES
	(52, 103, '1234567L', 'mushu.cotu@gmail.com', '', 'Urko', 'Belarri', 'Cliente Urko', 'C/Calle, 55 ', '24010', 'León', 'León', 'España');

-- Volcando estructura para tabla dbproyecto.django_admin_log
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

-- Volcando datos para la tabla dbproyecto.django_admin_log: ~0 rows (aproximadamente)
DELETE FROM `django_admin_log`;

-- Volcando estructura para tabla dbproyecto.django_content_type
DROP TABLE IF EXISTS `django_content_type`;
CREATE TABLE IF NOT EXISTS `django_content_type` (
  `id` int NOT NULL AUTO_INCREMENT,
  `app_label` varchar(100) NOT NULL,
  `model` varchar(100) NOT NULL,
  PRIMARY KEY (`id`),
  UNIQUE KEY `django_content_type_app_label_model_76bd3d3b_uniq` (`app_label`,`model`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.django_content_type: ~6 rows (aproximadamente)
DELETE FROM `django_content_type`;
INSERT INTO `django_content_type` (`id`, `app_label`, `model`) VALUES
	(1, 'admin', 'logentry'),
	(2, 'auth', 'group'),
	(3, 'auth', 'permission'),
	(4, 'auth', 'user'),
	(5, 'contenttypes', 'contenttype'),
	(6, 'sessions', 'session');

-- Volcando estructura para tabla dbproyecto.django_migrations
DROP TABLE IF EXISTS `django_migrations`;
CREATE TABLE IF NOT EXISTS `django_migrations` (
  `id` bigint NOT NULL AUTO_INCREMENT,
  `app` varchar(255) NOT NULL,
  `name` varchar(255) NOT NULL,
  `applied` datetime(6) NOT NULL,
  PRIMARY KEY (`id`)
) ENGINE=InnoDB AUTO_INCREMENT=52 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.django_migrations: ~18 rows (aproximadamente)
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

-- Volcando estructura para tabla dbproyecto.django_session
DROP TABLE IF EXISTS `django_session`;
CREATE TABLE IF NOT EXISTS `django_session` (
  `session_key` varchar(40) NOT NULL,
  `session_data` longtext NOT NULL,
  `expire_date` datetime(6) NOT NULL,
  PRIMARY KEY (`session_key`),
  KEY `django_session_expire_date_a5c62663` (`expire_date`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.django_session: ~11 rows (aproximadamente)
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

-- Volcando estructura para tabla dbproyecto.incidencias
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

-- Volcando datos para la tabla dbproyecto.incidencias: ~1 rows (aproximadamente)
DELETE FROM `incidencias`;
INSERT INTO `incidencias` (`id`, `id_incidencia_padre`, `id_cliente`, `id_tecnico`, `fecha_apertura`, `fecha_cierre`, `descripcion`, `solucion`, `estado`) VALUES
	(1, NULL, 52, 104, '2026-10-29 14:15:09', '2026-10-29 14:17:23', 'Prueba', 'Se cerro sin mirar', 3),
	(2, 1, 52, 104, '2026-10-29 14:24:13', NULL, 'REABIERTO: Prueba', NULL, 1);

-- Volcando estructura para tabla dbproyecto.pedidos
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
) ENGINE=InnoDB AUTO_INCREMENT=3 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;

-- Volcando datos para la tabla dbproyecto.pedidos: ~2 rows (aproximadamente)
DELETE FROM `pedidos`;
INSERT INTO `pedidos` (`id`, `id_cliente`, `token`, `fecha`, `descripcion`, `estado`, `total`) VALUES
	(1, 52, '', NULL, NULL, 1, 0.00),
	(2, 52, '', NULL, NULL, 1, 0.00);

-- Volcando estructura para tabla dbproyecto.pedidos_productos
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

-- Volcando datos para la tabla dbproyecto.pedidos_productos: ~0 rows (aproximadamente)
DELETE FROM `pedidos_productos`;

-- Volcando estructura para tabla dbproyecto.productos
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

-- Volcando datos para la tabla dbproyecto.productos: ~2 rows (aproximadamente)
DELETE FROM `productos`;
INSERT INTO `productos` (`id`, `nombre`, `descripcion`, `img`, `precio`, `stock`) VALUES
	(2, 'Teclado', '', 'productos/dam1.PNG', 10, 200),
	(3, 'Monitor', 'monitor 24 "', 'productos/dam2_uwSrAG4.PNG', 100, 120);

/*!40103 SET TIME_ZONE=IFNULL(@OLD_TIME_ZONE, 'system') */;
/*!40101 SET SQL_MODE=IFNULL(@OLD_SQL_MODE, '') */;
/*!40014 SET FOREIGN_KEY_CHECKS=IFNULL(@OLD_FOREIGN_KEY_CHECKS, 1) */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40111 SET SQL_NOTES=IFNULL(@OLD_SQL_NOTES, 1) */;
