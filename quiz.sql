--punto 1

DELIMITER //

CREATE PROCEDURE sp_reservar_clase (
    IN p_id_cliente INT,
    IN p_id_clase INT,
    OUT p_cupos_restantes INT
)
BEGIN
    -- Verificar si ya existe la reserva
    IF (SELECT COUNT(*) FROM Reservas WHERE id_cliente = p_id_cliente AND id_clase = p_id_clase) > 0 THEN
        SET p_cupos_restantes = -1; -- -1 indica que ya está reservado
    ELSE
        -- Calcular cupos disponibles
        SET p_cupos_restantes = (
            SELECT cupo FROM Clases WHERE id_clase = p_id_clase
        ) - (
            SELECT COUNT(*) FROM Reservas WHERE id_clase = p_id_clase AND estado = 'RESERVADA'
        );

        -- Si hay cupos, insertar la reserva
        IF p_cupos_restantes > 0 THEN
            INSERT INTO Reservas (id_cliente, id_clase, estado)
            VALUES (p_id_cliente, p_id_clase, 'RESERVADA');
        END IF;
    END IF;
END //

DELIMITER ;

-- punto 2

DELIMITER //

CREATE PROCEDURE sp_cancelar_reserva (
    IN p_id_reserva INT
)
BEGIN
    -- Solo cancelar si está en estado RESERVADA
    IF (SELECT estado FROM Reservas WHERE id_reserva = p_id_reserva) = 'RESERVADA' THEN
        UPDATE Reservas SET estado = 'CANCELADA' WHERE id_reserva = p_id_reserva;
    END IF;
END //

DELIMITER ;

-- punto 3

DELIMITER //

CREATE PROCEDURE sp_porcentaje_asistencia_instructor (
    IN p_id_instructor INT,
    OUT p_porcentaje DECIMAL(5,2)
)
BEGIN
    DECLARE total INT;
    DECLARE asistidas INT;

    -- Total de reservas de clases dictadas por el instructor
    SET total = (
        SELECT COUNT(*) FROM Reservas
        WHERE id_clase IN (
            SELECT id_clase FROM Clases WHERE id_instructor = p_id_instructor
        )
    );

    -- Total de asistencias
    SET asistidas = (
        SELECT COUNT(*) FROM Reservas
        WHERE id_clase IN (
            SELECT id_clase FROM Clases WHERE id_instructor = p_id_instructor
        ) AND estado = 'ASISTIDA'
    );

    -- Calcular porcentaje
    IF total > 0 THEN
        SET p_porcentaje = (asistidas / total) * 100;
    ELSE
        SET p_porcentaje = 0;
    END IF;
END //

DELIMITER ;

-- vistas ----

--- clases de aforo

CREATE OR REPLACE VIEW vw_clases_con_aforo AS
SELECT
    c.id_clase,
    c.nombre AS clase,
    c.cupo,
    (SELECT COUNT(*) FROM Reservas r WHERE r.id_clase = c.id_clase AND r.estado = 'RESERVADA') AS reservas_activas,
    (c.cupo - (SELECT COUNT(*) FROM Reservas r WHERE r.id_clase = c.id_clase AND r.estado = 'RESERVADA')) AS cupos_disponibles
FROM Clases c
ORDER BY cupos_disponibles ASC;

--- resumen de reservsa porcliente premium 

CREATE OR REPLACE VIEW vw_resumen_reservas_cliente AS
SELECT
    cl.id_cliente,
    cl.nombre,
    cl.membresia,
    (SELECT COUNT(*) FROM Reservas r WHERE r.id_cliente = cl.id_cliente) AS total_reservas,
    (SELECT COUNT(*) FROM Reservas r WHERE r.id_cliente = cl.id_cliente AND r.estado = 'CANCELADA') AS canceladas
FROM Clientes cl
WHERE cl.membresia = 'PREMIUM'
ORDER BY canceladas DESC;


----pruebas---

-- E1
CALL sp_reservar_clase(3, 1, @cupos);
SELECT @cupos;


-- E2
SELECT * FROM vw_clases_con_aforo;
CALL sp_cancelar_reserva(1);
SELECT * FROM vw_clases_con_aforo;

-- E3
CALL sp_porcentaje_asistencia_instructor(1, @porcentaje);
SELECT @porcentaje;

-- E4
SELECT * FROM vw_clases_con_aforo;


-- E5
SELECT * FROM vw_resumen_reservas_cliente;

