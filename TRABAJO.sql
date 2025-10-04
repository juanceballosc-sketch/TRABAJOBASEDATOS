1. Procedimiento para inscribir un estudiante en un curso

CREATE PROCEDURE InscribirEstudiante(
    IN p_id_estudiante INT,
    IN p_id_curso INT,
    IN p_fecha_inscripcion DATE
)
BEGIN
    IF NOT EXISTS (SELECT 1 FROM Inscripciones WHERE id_estudiante = p_id_estudiante AND id_curso = p_id_curso) THEN
        INSERT INTO Inscripciones (id_estudiante, id_curso, fecha_inscripcion)
        VALUES (p_id_estudiante, p_id_curso, p_fecha_inscripcion);
    ELSE
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'El estudiante ya está inscrito en este curso';
    END IF;
END;

2. Procedimiento para calcular el promedio de notas de un estudiante

CREATE PROCEDURE PromedioNotasEstudiante(
    IN p_id_estudiante INT,
    OUT p_promedio DECIMAL(5,2)
)
BEGIN
    SELECT AVG(c.nota) INTO p_promedio
    FROM Calificaciones c
    JOIN Inscripciones i ON c.id_inscripcion = i.id_inscripcion
    WHERE i.id_estudiante = p_id_estudiante;
END;

3. Procedimiento para obtener la lista de cursos en los que está inscrito un estudiante

CREATE PROCEDURE ListaCursosEstudiante(
    IN p_id_estudiante INT
)
BEGIN
    SELECT c.id_curso, c.nombre, c.descripcion, c.duracion
    FROM Cursos c
    JOIN Inscripciones i ON c.id_curso = i.id_curso
    WHERE i.id_estudiante = p_id_estudiante;
END;

4. Procedimiento para actualizar la calificación de un estudiante en un curso

CREATE PROCEDURE ActualizarCalificacion(
    IN p_id_estudiante INT,
    IN p_id_curso INT,
    IN p_nueva_nota DECIMAL(5,2)
)
BEGIN
    UPDATE Calificaciones c
    JOIN Inscripciones i ON c.id_inscripcion = i.id_inscripcion
    SET c.nota = p_nueva_nota
    WHERE i.id_estudiante = p_id_estudiante AND i.id_curso = p_id_curso;
END;

5. Procedimiento para eliminar la inscripción de un estudiante en un curso

CREATE PROCEDURE EliminarInscripcion(
    IN p_id_estudiante INT,
    IN p_id_curso INT
)
BEGIN
    DELETE FROM Inscripciones
    WHERE id_estudiante = p_id_estudiante AND id_curso = p_id_curso;
END;