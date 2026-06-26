DROP PROCEDURE IF exists p_get_notes;

DELIMITER //
CREATE PROCEDURE p_get_notes(IN data JSON)
BEGIN
    DECLARE item_type VARCHAR(64) DEFAULT '';
    DECLARE item_id BIGINT DEFAULT NULL;
    DECLARE sql_text TEXT DEFAULT '';

    SET item_type = JSON_UNQUOTE(JSON_EXTRACT(data, '$.item_type'));
    SET item_id = JSON_EXTRACT(data, '$.item_id');

    SET sql_text = CONCAT('SELECT n.note_id, n.note FROM ', item_type);
    SET sql_text = CONCAT(sql_text, ' x INNER JOIN ', item_type);
    SET sql_text = CONCAT(sql_text, '_note xn ON x.', item_type);
    SET sql_text = CONCAT(sql_text, '_id = xn.', item_type, '_id');
    SET sql_text = CONCAT(sql_text, ' INNER JOIN note n ON xn.note_id = n.note_id');
    SET sql_text = CONCAT(sql_text, ' WHERE x.', item_type, '_id = ', item_id);
    SET sql_text = CONCAT(sql_text, ' ORDER BY n.created_dtm DESC');

    -- See note in p_get_items.sql regarding the use of a user/session variable for the PREPARE statement.
    SET @sql_text = sql_text;
    PREPARE prepared_statement FROM @sql_text;
    EXECUTE prepared_statement;
    DEALLOCATE PREPARE prepared_statement;
END //
DELIMITER ;
