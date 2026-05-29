-- MySQL dump 10.13  Distrib 8.0.19, for Win64 (x86_64)
--
-- Host: localhost    Database: lovecode
-- ------------------------------------------------------
-- Server version	8.0.44

/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!50503 SET NAMES utf8mb4 */;
/*!40103 SET @OLD_TIME_ZONE=@@TIME_ZONE */;
/*!40103 SET TIME_ZONE='+00:00' */;
/*!40014 SET @OLD_UNIQUE_CHECKS=@@UNIQUE_CHECKS, UNIQUE_CHECKS=0 */;
/*!40014 SET @OLD_FOREIGN_KEY_CHECKS=@@FOREIGN_KEY_CHECKS, FOREIGN_KEY_CHECKS=0 */;
/*!40101 SET @OLD_SQL_MODE=@@SQL_MODE, SQL_MODE='NO_AUTO_VALUE_ON_ZERO' */;
/*!40111 SET @OLD_SQL_NOTES=@@SQL_NOTES, SQL_NOTES=0 */;

--
-- Table structure for table `likes`
--

DROP TABLE IF EXISTS `likes`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `likes` (
  `idLike` int NOT NULL AUTO_INCREMENT,
  `idEmisorLike` int NOT NULL,
  `idReceptorLike` int NOT NULL,
  `fechaLike` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`idLike`),
  UNIQUE KEY `unique_like` (`idEmisorLike`,`idReceptorLike`),
  KEY `fk_like_receptor` (`idReceptorLike`),
  CONSTRAINT `fk_like_emisor` FOREIGN KEY (`idEmisorLike`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_like_receptor` FOREIGN KEY (`idReceptorLike`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=8 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `likes`
--

LOCK TABLES `likes` WRITE;
/*!40000 ALTER TABLE `likes` DISABLE KEYS */;
INSERT INTO `likes` VALUES (1,9,1,'2026-05-27 18:06:45'),(2,10,9,'2026-05-27 18:12:00'),(3,9,10,'2026-05-27 18:12:22'),(5,1,10,'2026-05-28 09:45:34'),(6,9,11,'2026-05-28 11:08:44'),(7,11,9,'2026-05-28 11:10:08');
/*!40000 ALTER TABLE `likes` ENABLE KEYS */;
UNLOCK TABLES;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
/*!50003 CREATE*/ /*!50017 DEFINER=`root`@`%`*/ /*!50003 TRIGGER `trg_crear_match` AFTER INSERT ON `likes` FOR EACH ROW BEGIN
    IF EXISTS (
        SELECT 1 FROM likes
        WHERE idEmisorLike = NEW.idReceptorLike
          AND idReceptorLike = NEW.idEmisorLike
    ) THEN
        IF NOT EXISTS (
            SELECT 1 FROM matches
            WHERE (idEmisorMatch = NEW.idEmisorLike AND idReceptorMatch = NEW.idReceptorLike)
               OR (idEmisorMatch = NEW.idReceptorLike AND idReceptorMatch = NEW.idEmisorLike)
        ) THEN
            INSERT INTO matches (idEmisorMatch, idReceptorMatch)
            VALUES (NEW.idEmisorLike, NEW.idReceptorLike);
        END IF;
    END IF;
END */;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;

--
-- Table structure for table `matches`
--

DROP TABLE IF EXISTS `matches`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `matches` (
  `idMatch` int NOT NULL AUTO_INCREMENT,
  `idEmisorMatch` int NOT NULL,
  `idReceptorMatch` int NOT NULL,
  `fechaMatch` datetime DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`idMatch`),
  UNIQUE KEY `unique_match` (`idEmisorMatch`,`idReceptorMatch`),
  KEY `fk_match_receptor` (`idReceptorMatch`),
  CONSTRAINT `fk_match_emisor` FOREIGN KEY (`idEmisorMatch`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE,
  CONSTRAINT `fk_match_receptor` FOREIGN KEY (`idReceptorMatch`) REFERENCES `usuario` (`idUsuario`) ON DELETE CASCADE ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=6 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `matches`
--

LOCK TABLES `matches` WRITE;
/*!40000 ALTER TABLE `matches` DISABLE KEYS */;
INSERT INTO `matches` VALUES (1,9,10,'2026-05-27 18:12:22'),(4,11,9,'2026-05-28 11:10:08');
/*!40000 ALTER TABLE `matches` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `tecnologia`
--

DROP TABLE IF EXISTS `tecnologia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `tecnologia` (
  `idTecno` int NOT NULL AUTO_INCREMENT,
  `nomTecno` varchar(120) NOT NULL,
  PRIMARY KEY (`idTecno`)
) ENGINE=InnoDB AUTO_INCREMENT=23 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `tecnologia`
--

LOCK TABLES `tecnologia` WRITE;
/*!40000 ALTER TABLE `tecnologia` DISABLE KEYS */;
INSERT INTO `tecnologia` VALUES (1,'Java'),(2,'Python'),(3,'JavaScript'),(4,'TypeScript'),(5,'SQL'),(6,'Spring Boot'),(7,'XML'),(8,'Docker'),(9,'Git'),(10,'Git'),(11,'Python'),(12,'Docker'),(13,'Git'),(14,'Java'),(15,'Linux'),(16,'Python'),(17,'MySQL'),(18,'PHP'),(19,'Docker'),(20,'Git'),(21,'Java'),(22,'Linux');
/*!40000 ALTER TABLE `tecnologia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario`
--

DROP TABLE IF EXISTS `usuario`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario` (
  `idUsuario` int NOT NULL AUTO_INCREMENT,
  `nomUsuario` varchar(50) NOT NULL,
  `fechRegistro` date NOT NULL,
  `apellido1` varchar(50) NOT NULL,
  `apellido2` varchar(50) NOT NULL,
  `email` varchar(200) NOT NULL,
  `ciudad` varchar(50) NOT NULL,
  `estado` varchar(50) NOT NULL,
  `contrasenia_has` varchar(100) DEFAULT NULL,
  PRIMARY KEY (`idUsuario`),
  UNIQUE KEY `email` (`email`)
) ENGINE=InnoDB AUTO_INCREMENT=13 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario`
--

LOCK TABLES `usuario` WRITE;
/*!40000 ALTER TABLE `usuario` DISABLE KEYS */;
INSERT INTO `usuario` VALUES (1,'carlos92','2024-01-15','García','López','carlos.garcia@email.com','Madrid','activo','has_carlos'),(2,'lauradev','2024-02-03','Martínez','Sánchez','laura.martinez@email.com','Barcelona','activo','has_laura'),(3,'miguelcode','2024-02-20','Fernández','Torres','miguel.fernandez@email.com','Valencia','activo','has_miguel'),(4,'anapython','2024-03-08','Ruiz','Gómez','ana.ruiz@email.com','Sevilla','activo','has_ana'),(5,'jorgeswift','2024-03-22','Pérez','Díaz','jorge.perez@email.com','Bilbao','activo','has_jorge'),(6,'sofiajs','2024-04-10','Romero','Vega','sofia.romero@email.com','Málaga','activo','has_sofia'),(7,'davidkotlin','2024-04-28','Jiménez','Morales','david.jimenez@email.com','Zaragoza','activo','has_david'),(8,'luciareact','2024-05-14','Alonso','Navarro','lucia.alonso@email.com','Madrid','activo','has_lucia'),(9,'Manuel','2026-05-27','Rossi','López','renoadictoalwow@gmail.com','Valencia','estudiante','1234'),(10,'Colmillo','2026-05-27','Helado','Jabalí','colmillohelado@gmail.com','Draenor','fullstack','1234'),(11,'Don','2026-05-28','Prueba','primero','donprueba@gmail.com','Pruebalandia','frontend','1234'),(12,'Don','2026-05-29','Prueba','Segundo','donpruebasegundo@gmail.com','Pruebalandia','fullstack','03ac674216f3e15c761ee1a5e255f067953623c8b388b4459e13f978d7c846f4');
/*!40000 ALTER TABLE `usuario` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Table structure for table `usuario_tecnologia`
--

DROP TABLE IF EXISTS `usuario_tecnologia`;
/*!40101 SET @saved_cs_client     = @@character_set_client */;
/*!50503 SET character_set_client = utf8mb4 */;
CREATE TABLE `usuario_tecnologia` (
  `idUsTecno` int NOT NULL AUTO_INCREMENT,
  `idUsuario` int NOT NULL,
  `idTecno` int NOT NULL,
  PRIMARY KEY (`idUsTecno`),
  KEY `fk_usuario_tecnologia` (`idUsuario`),
  KEY `fk_tecnologia_usuario` (`idTecno`),
  CONSTRAINT `fk_tecnologia_usuario` FOREIGN KEY (`idTecno`) REFERENCES `tecnologia` (`idTecno`) ON DELETE RESTRICT ON UPDATE CASCADE,
  CONSTRAINT `fk_usuario_tecnologia` FOREIGN KEY (`idUsuario`) REFERENCES `usuario` (`idUsuario`) ON DELETE RESTRICT ON UPDATE CASCADE
) ENGINE=InnoDB AUTO_INCREMENT=15 DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_0900_ai_ci;
/*!40101 SET character_set_client = @saved_cs_client */;

--
-- Dumping data for table `usuario_tecnologia`
--

LOCK TABLES `usuario_tecnologia` WRITE;
/*!40000 ALTER TABLE `usuario_tecnologia` DISABLE KEYS */;
INSERT INTO `usuario_tecnologia` VALUES (1,9,9),(2,10,9),(3,11,2),(4,11,8),(5,11,9),(6,11,1),(7,11,15),(8,12,2),(9,12,17),(10,12,18),(11,12,8),(12,12,9),(13,12,1),(14,12,15);
/*!40000 ALTER TABLE `usuario_tecnologia` ENABLE KEYS */;
UNLOCK TABLES;

--
-- Dumping routines for database 'lovecode'
--
/*!50003 DROP PROCEDURE IF EXISTS `dar_baja_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `dar_baja_usuario`(IN b_idUsuario INT)
BEGIN
    UPDATE usuario
    SET estado = 'DADO DE BAJA'
    WHERE idUsuario = b_idUsuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `eliminar_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `eliminar_usuario`(IN e_idUsuario INT)
BEGIN
    DELETE FROM usuario
    WHERE idUsuario = e_idUsuario;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!50003 DROP PROCEDURE IF EXISTS `insertar_nuevo_usuario` */;
/*!50003 SET @saved_cs_client      = @@character_set_client */ ;
/*!50003 SET @saved_cs_results     = @@character_set_results */ ;
/*!50003 SET @saved_col_connection = @@collation_connection */ ;
/*!50003 SET character_set_client  = utf8mb4 */ ;
/*!50003 SET character_set_results = utf8mb4 */ ;
/*!50003 SET collation_connection  = utf8mb4_0900_ai_ci */ ;
/*!50003 SET @saved_sql_mode       = @@sql_mode */ ;
/*!50003 SET sql_mode              = 'ONLY_FULL_GROUP_BY,STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION' */ ;
DELIMITER ;;
CREATE DEFINER=`root`@`%` PROCEDURE `insertar_nuevo_usuario`(
    IN i_nombre VARCHAR(50),
    IN i_fecha_reg DATE,
    IN i_apellido1 VARCHAR(50),
    IN i_apellido2 VARCHAR(50),
    IN i_email VARCHAR(200),
    IN i_ciudad VARCHAR(50)
)
BEGIN
    -- Comprobar si el procedimiento almacenado ya existe
    IF EXISTS (
        SELECT 1 FROM information_schema.ROUTINES 
        WHERE ROUTINE_NAME = 'insertar_nuevo_usuario' 
        AND ROUTINE_TYPE = 'PROCEDURE'
        AND ROUTINE_SCHEMA = DATABASE()
    ) THEN
        SELECT 'El procedimiento almacenado ya existe' AS mensaje;
    ELSE
        INSERT INTO usuario(nomUsuario, fechRegistro, apellido1, apellido2, email, ciudad, estado)
        VALUES(i_nombre, i_fecha_reg, i_apellido1, i_apellido2, i_email, i_ciudad, 'DADO DE ALTA');
        SELECT 'Usuario insertado correctamente' AS mensaje;
    END IF;
END ;;
DELIMITER ;
/*!50003 SET sql_mode              = @saved_sql_mode */ ;
/*!50003 SET character_set_client  = @saved_cs_client */ ;
/*!50003 SET character_set_results = @saved_cs_results */ ;
/*!50003 SET collation_connection  = @saved_col_connection */ ;
/*!40103 SET TIME_ZONE=@OLD_TIME_ZONE */;

/*!40101 SET SQL_MODE=@OLD_SQL_MODE */;
/*!40014 SET FOREIGN_KEY_CHECKS=@OLD_FOREIGN_KEY_CHECKS */;
/*!40014 SET UNIQUE_CHECKS=@OLD_UNIQUE_CHECKS */;
/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
/*!40111 SET SQL_NOTES=@OLD_SQL_NOTES */;

-- Dump completed on 2026-05-29 10:40:22
