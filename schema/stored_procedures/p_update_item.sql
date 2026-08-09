DROP PROCEDURE IF exists p_update_item;

DELIMITER //
CREATE PROCEDURE p_update_item(IN item_type varchar(30), IN data JSON)
BEGIN
	DECLARE error_message VARCHAR(255) DEFAULT '';

	DECLARE EXIT HANDLER FOR SQLSTATE '45000'
		BEGIN
			ROLLBACK;
			RESIGNAL;
		END;

	DECLARE EXIT HANDLER FOR SQLEXCEPTION
		BEGIN
			DECLARE local_sqlstate CHAR(5) DEFAULT '00000';
			DECLARE local_errno INT DEFAULT -1;
			DECLARE local_text TEXT DEFAULT 'Unknown SQL exception';
			DECLARE local_error_information JSON;
			DECLARE local_params JSON;

			-- This handler rolls back the transaction for unhandled SQL exceptions in this procedure.
			-- That guarantee only holds if called procedures do not commit or roll back independently.            
			GET STACKED DIAGNOSTICS CONDITION 1 local_sqlstate = RETURNED_SQLSTATE,
				local_errno = MYSQL_ERRNO, local_text = MESSAGE_TEXT;

            ROLLBACK;

			-- Route system errors through the generic centralized handler
			SET local_error_information = JSON_OBJECT('error_number', local_errno, 'sql_state', local_sqlstate, 'error_text', local_text);
			SET local_params = JSON_OBJECT('sp_name', 'p_update_item', 'error_information', local_error_information, 'additional_information', data);
			call p_handle_db_error(local_params);
        END;
	START TRANSACTION;

	CASE item_type
		WHEN "objective" THEN
            call p_update_objective(data);
		WHEN "goal" THEN
			call p_update_goal(data);
		WHEN "task" THEN
			call p_update_task(data);
		WHEN "thought" THEN
			call p_update_thought(data);
-- 		WHEN "web_push_subscription" THEN
-- 		WHEN "note" THEN
-- 		WHEN "user_login" THEN
	    ELSE
			SET error_message = CONCAT(
        		'Unsupported item_type in p_update_item: ',
        		COALESCE(item_type, 'NULL')
    	    );
    
    	    SIGNAL SQLSTATE '45000'
        	SET MESSAGE_TEXT = error_message;
	END CASE;
    COMMIT;
END //
DELIMITER ;