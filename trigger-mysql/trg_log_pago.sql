DELIMITER $$

CREATE TRIGGER trg_log_pago_insert
AFTER INSERT ON pago FOR EACH ROW
BEGIN
    INSERT INTO log_planilla_control (operacion) VALUES ('INSERT');
END$$

CREATE TRIGGER trg_log_pago_update
AFTER UPDATE ON pago FOR EACH ROW
BEGIN
    INSERT INTO log_planilla_control (operacion) VALUES ('UPDATE');
END$$

CREATE TRIGGER trg_log_pago_delete
AFTER DELETE ON pago FOR EACH ROW
BEGIN
    INSERT INTO log_planilla_control (operacion) VALUES ('DELETE');
END$$

DELIMITER ;