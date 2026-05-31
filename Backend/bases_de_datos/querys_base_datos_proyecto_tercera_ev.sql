CREATE DATABASE lovecode;
USE lovecode;

CREATE TABLE usuario (idUsuario INT PRIMARY KEY AUTO_INCREMENT,
nomUsuario VARCHAR(50) NOT NULL,
fechRegistro DATE NOT NULL,
apellido1 VARCHAR(50) NOT NULL,
apellido2 VARCHAR(50) NOT NULL,
email VARCHAR(200) UNIQUE NOT NULL,
ciudad VARCHAR(50) NOT NULL,
estado VARCHAR(50) NOT NULL,
contrasenia_has VARCHAR(50) NOT NULL);

CREATE TABLE tecnologia (idTecno INT PRIMARY KEY AUTO_INCREMENT,
nomTecno VARCHAR(120) NOT NULL);


CREATE TABLE usuario_tecnologia (idUsTecno INT PRIMARY KEY AUTO_INCREMENT,
idUsuario INT NOT NULL,
idTecno INT NOT NULL,
CONSTRAINT fk_usuario_tecnologia 
FOREIGN KEY (idUsuario) REFERENCES usuario (idUsuario)
ON UPDATE CASCADE
ON DELETE RESTRICT,
CONSTRAINT fk_tecnologia_usuario
FOREIGN KEY (idTecno) REFERENCES tecnologia (idTecno)
ON UPDATE CASCADE
ON DELETE RESTRICT);

CREATE TABLE likes (idLike INT PRIMARY KEY AUTO_INCREMENT,
idEmisorLike INT NOT NULL,
idReceptorLike INT NOT NULL,
fechaLike DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_like_emisor
        FOREIGN KEY (idEmisorLike)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_like_receptor
        FOREIGN KEY (idReceptorLike)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT unique_like UNIQUE (idEmisorLike, idReceptorLike));

CREATE TABLE matches (
    idMatch INT AUTO_INCREMENT PRIMARY KEY,
    idEmisorMatch INT NOT NULL,
    idReceptorMatch INT NOT NULL,
    fechaMatch DATETIME DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_match_emisor
        FOREIGN KEY (idEmisorMatch)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT fk_match_receptor
        FOREIGN KEY (idReceptorMatch)
        REFERENCES usuario(idUsuario)
        ON DELETE CASCADE
        ON UPDATE CASCADE,

    CONSTRAINT unique_match UNIQUE (idEmisorMatch, idReceptorMatch));
	
CREATE USER 'desarrolador_proyecto'@'%' IDENTIFIED BY '1234';
GRANT SELECT, INSERT, UPDATE, DELETE, CREATE, ALTER, DROP ON lovecode.* TO 'desarrolador_proyecto'@'%';
FLUSH PRIVILEGES;

CREATE USER 'lector_proyecto'@'%' IDENTIFIED BY '1234';
GRANT SELECT ON lovecode.* TO 'lector_proyecto'@'%';
FLUSH PRIVILEGES;

CREATE PROCEDURE insertar_nuevo_usuario(
    IN i_nombre VARCHAR(50),
    IN i_apellido1 VARCHAR(50),
    IN i_apellido2 VARCHAR(50),
    IN i_email VARCHAR(200),
    IN i_ciudad VARCHAR(50),
    IN i_contrasenia VARCHAR(255))
BEGIN
    INSERT INTO usuario(nomUsuario,
        fechRegistro,
        apellido1,
        apellido2,
        email,
        ciudad,
        estado,
        contrasenia_has)
		VALUES(i_nombre,
        CURRENT_DATE(),
        i_apellido1,
        i_apellido2,
        i_email,
        i_ciudad,
        'DADO DE ALTA',
        i_contrasenia);
END


CREATE PROCEDURE dar_baja_usuario(IN b_idUsuario INT)
BEGIN
    UPDATE usuario
    SET estado = 'DADO DE BAJA'
    WHERE idUsuario = b_idUsuario;
END //

CREATE PROCEDURE eliminar_usuario(IN e_idUsuario INT)
BEGIN
    DELETE FROM usuario
    WHERE idUsuario = e_idUsuario;
END //


CREATE TRIGGER trg_crear_match
AFTER INSERT ON likes
FOR EACH ROW
BEGIN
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
END


INSERT INTO tecnologia (nomTecno) VALUES
('Java'),
('Python'),
('JavaScript'),
('TypeScript'),
('SQL'),
('Spring Boot'),
('XML'),
('Docker');

INSERT INTO usuario (nomUsuario, fechRegistro, apellido1, apellido2, email, ciudad, estado, contrasenia_has) VALUES
('carlos92',    '2024-01-15', 'García',    'López',    'carlos.garcia@email.com',   'Madrid',    'activo', 'has_carlos'),
('lauradev',    '2024-02-03', 'Martínez',  'Sánchez',  'laura.martinez@email.com',  'Barcelona', 'activo', 'has_laura'),
('miguelcode',  '2024-02-20', 'Fernández', 'Torres',   'miguel.fernandez@email.com','Valencia',  'activo', 'has_miguel'),
('anapython',   '2024-03-08', 'Ruiz',      'Gómez',    'ana.ruiz@email.com',        'Sevilla',   'activo', 'has_ana'),
('jorgeswift',  '2024-03-22', 'Pérez',     'Díaz',     'jorge.perez@email.com',     'Bilbao',    'activo', 'has_jorge'),
('sofiajs',     '2024-04-10', 'Romero',    'Vega',     'sofia.romero@email.com',    'Málaga',    'activo', 'has_sofia'),
('davidkotlin', '2024-04-28', 'Jiménez',   'Morales',  'david.jimenez@email.com',   'Zaragoza',  'activo', 'has_david'),
('luciareact',  '2024-05-14', 'Alonso',    'Navarro',  'lucia.alonso@email.com',    'Madrid',    'activo', 'has_lucia');

-- Backup hecho desde terminal en sistema operativo Linux

mysqldump -u root -p lovecode > backup.sql

mysql -u root -p lovecode < backup.sql -- Este es para restaurar el backup

-- Scripts automáticos para crear un backup de la base de datos y para iniciar la aplicación

--Script backup
@echo off
SET FECHA=%date:~6,4%%date:~3,2%%date:~0,2%
SET HORA=%time:~0,2%%time:~3,2%%time:~6,2%
SET HORA=%HORA: =0%
SET NOMBRE_BACKUP=lovecode_backup_%FECHA%_%HORA%.sql
SET RUTA_BACKUP=C:\Users\Miguel\Documents\lovecode\backups\%NOMBRE_BACKUP%

REM Crear carpeta de backups si no existe
IF NOT EXIST "C:\Users\Miguel\Documents\lovecode\backups" (
    mkdir "C:\Users\Miguel\Documents\lovecode\backups"
    echo Carpeta de backups creada.
)

echo Realizando backup de la base de datos...

docker exec mysqlLoveCode mysqldump -u root -p1234 lovecode > "%RUTA_BACKUP%"

IF %ERRORLEVEL% == 0 (
    echo Backup realizado correctamente: %NOMBRE_BACKUP%
) ELSE (
    echo Error al realizar el backup.
)

--Script iniciar aplicación
@echo off
echo Iniciando LoveCode...

REM 1. Iniciar contenedor MySQL
echo Iniciando base de datos...
docker start mysqlLoveCode

REM 2. Esperar a que MySQL esté listo
echo Esperando a que MySQL arranque...
timeout /t 5 /nobreak > nul

REM 3. Verificar que MySQL está listo
:check
docker exec mysqlLoveCode mysqladmin -u root -p1234 ping --silent > nul 2>&1
IF %ERRORLEVEL% NEQ 0 (
    echo Esperando MySQL...
    timeout /t 2 /nobreak > nul
    GOTO check
)
echo Base de datos lista.

REM 4. Iniciar el backend en una nueva ventana
echo Iniciando backend...
SET RUTA=C:\Users\Miguel\Documents\Backend\proyecto_backend\backend
start "LoveCode - Backend" cmd /k "cd %RUTA% && mvn exec:java"

REM 5. Esperar a que el backend arranque
timeout /t 5 /nobreak > nul

REM 6. Iniciar Jetty en una nueva ventana
echo Iniciando servidor web...
start "LoveCode - Jetty" cmd /k "cd %RUTA% && mvn jetty:run"

echo.
echo LoveCode iniciado correctamente.
echo Frontend: http://localhost:8080/login.html
echo Backend:  http://localhost:8081

-- Comandos para iniciar el backend y frontend del proyecto en diferentes terminales (hay que hacer primero cd proyecto_backend y cd backend)

mvn jetty:run -- Frontend
mvn exec:java -- Backend

-- Levantar el Docker

docker run --name mysqlLoveCode -p 3308:3306 -v "C:\Users\Miguel\Documents\Backend\dockerMysql:/var/lib/mysql" -e MYSQL_ROOT_PASSWORD=1234 -d mysql:8.0