DROP PROCEDURE IF exists p_update_goal;

DELIMITER //
CREATE PROCEDURE p_update_goal(IN data JSON)
BEGIN
    DECLARE error_message VARCHAR(255) DEFAULT '';
    DECLARE update_type VARCHAR(50) DEFAULT '';
    DECLARE user_login_id BIGINT DEFAULT NULL;

    SET update_type = JSON_UNQUOTE(JSON_EXTRACT(data, '$.update_type'));
    SET user_login_id = JSON_EXTRACT(data, '$.user_login_id');

    CASE update_type
        WHEN 'cancel' THEN
            UPDATE goal
            SET canceled_dtm = CURRENT_TIMESTAMP(), canceling_user = user_login_id
            WHERE goal_id = JSON_EXTRACT(data, '$.item_id');
        ELSE
            SET error_message = CONCAT(
                'Unsupported update_type in p_update_goal: ',
                COALESCE(update_type, 'NULL')
            );

            SIGNAL SQLSTATE '45000'
            SET MESSAGE_TEXT = error_message;
    END CASE;
END //
