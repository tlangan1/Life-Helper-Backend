DROP TRIGGER if exists trigger_goal_task_insert;

DELIMITER //

CREATE TRIGGER trigger_goal_task_insert
AFTER INSERT
ON goal_task FOR EACH ROW
	BEGIN
    DECLARE local_goal_id BIGINT DEFAULT NULL;
    DECLARE local_completed_dtm DATETIME DEFAULT NULL;
    DECLARE local_canceled_dtm DATETIME DEFAULT NULL;

	Insert into trigger_log (statement) select "In the trigger, trigger_goal_task_insert";
    
    SET local_goal_id = NEW.goal_id;
    SELECT completed_dtm, canceled_dtm
    INTO local_completed_dtm, local_canceled_dtm
    FROM goal
    WHERE goal_id = local_goal_id;

    IF local_completed_dtm IS NOT NULL OR local_canceled_dtm IS NOT NULL THEN
		-- This logic enforces the integrity of the data. It ensures
        -- that if a task is added to a goal which is in the completed
        -- state or the canceled state, then the appropriate column
        -- , completed_dtm or canceled_dtm, of that goal is set to null
        -- Analogous logic is applied to the relationship between
        -- objectives and goals in the objective_goal insert trigger.
        IF local_completed_dtm IS NOT NULL THEN
            UPDATE goal SET completed_dtm = NULL WHERE goal_id = local_goal_id;
        ELSE
            UPDATE goal SET canceled_dtm = NULL WHERE goal_id = local_goal_id;
        END IF;
    END IF;
    END //

DELIMITER ;