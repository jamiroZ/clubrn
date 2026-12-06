DROP PROCEDURE IF EXISTS reporte_deuda_periodo;

DELIMITER $$

CREATE PROCEDURE reporte_deuda_periodo(
    IN p_fecha_desde DATE,
    IN p_fecha_hasta DATE
)
BEGIN
    SELECT
        CONCAT(
            'El socio ', p.nombre, ' ', p.apellido,
            ' (', c.tipo_dni, ' ', c.nro_dni, ')',
            ' acumula ', COUNT(*),
            ' cuotas impagas entre el ',
            DATE_FORMAT(p_fecha_desde, '%Y-%m-%d'),
            ' y el ',
            DATE_FORMAT(p_fecha_hasta, '%Y-%m-%d'),
            ', por un monto total adeudado de $',
            CAST(SUM(c.monto) AS DECIMAL(12,2))
        ) AS formato
    FROM cuota c
    JOIN socio s
      ON s.tipo_dni = c.tipo_dni
     AND s.nro_dni  = c.nro_dni
    JOIN persona p
      ON p.tipo_dni = c.tipo_dni
     AND p.nro_dni  = c.nro_dni
    WHERE c.fecha BETWEEN p_fecha_desde AND p_fecha_hasta
      AND c.estado_de_pago = 'No saldada'
    GROUP BY c.tipo_dni, c.nro_dni, p.nombre, p.apellido;
END$$

DELIMITER ;