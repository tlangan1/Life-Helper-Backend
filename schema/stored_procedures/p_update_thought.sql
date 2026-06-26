DROP PROCEDURE IF exists p_update_thought;

DELIMITER //
CREATE PROCEDURE p_update_thought(IN data JSON)
BEGIN
	DECLARE error_message VARCHAR(255) DEFAULT '';
	DECLARE update_type VARCHAR(30);

	set update_type = JSON_UNQUOTE(JSON_EXTRACT(data, '$.update_type'));

	CASE update_type
		WHEN "delete" THEN
			update thought set deleted_dtm = now() where thought_id = JSON_EXTRACT(data, '$.thought_id');
		WHEN "update" THEN
			update thought set thought = JSON_UNQUOTE(JSON_EXTRACT(data, '$.thought'))
            where thought_id = JSON_EXTRACT(data, '$.thought_id');
		ELSE
			SET error_message = CONCAT(
				'Unsupported update_type in p_update_thought: ',
				COALESCE(update_type, 'NULL')
		    );
	
		    SIGNAL SQLSTATE '45000'
			SET MESSAGE_TEXT = error_message;
	END CASE;
END //

DELIMITER ;
