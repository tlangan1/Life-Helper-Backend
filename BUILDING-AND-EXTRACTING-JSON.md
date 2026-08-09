This issue can best be avoided by avoiding session variables altogether!!!
As of 8/8/2026 I am working on adding the error handling to the SPs.
The situation I am at is that the task that should be added to the goal
for the business error test 1 script is not occurring. This is because
the type of the @user_login_id session variable is being changed from an
unsigned int to a string in the course of the script.

To solve this problem I m going to stop using session variables in my
stored procedures and in the test scripts.

I am going to make a "wip" commit here and then accomplish this. "wip: see BUILDING-AND-EXTRACTING-JSON.md"

START OF CHANGE: I declared user_login_id in the business errors script and
now the task is being created.

I replaced all session variables with local variables in the scripts in the upgrade_and_test/tests folder.
I ran the test script and all seems well.

I created a "wip" commit here called "wip: testing scripts converted"

<span style="color:cyan">SQL scripts that require the use of user/session variables</span>
./schema/stored_procedures/p_get_items.sql
./schema/stored_procedures/p_get_notes.sql  
./schema/stored_procedures/p_search_items.sql  
./schema/tables/helper_scripts/p_create_table.sql
./schema/scripts/p_search_for_dependencies.sql  
./schema/foreign_keys/p_drop_all_foreign_keys.sql  
<span style="color:cyan">End of SQL scripts that require the use of user/session variables</span>

<span style="color:red">Why is this showing up in the output from my ~/grep_search script?</span>
./schema/scripts/p\*create_table.sql: SET @full_error = CONCAT("ERROR ", @errno, " (", @sqlstate, "): ", @text);  
<span style="color:red">End of list</span>

When you build the JSON with `JSON_OBJECT('user_login_id', @user_login_id)`, the variable type depends on how it was last used.

In your test, @user_login_id is set as an integer at line 10:

```sql
set @user_login_id = 4;
```

However, when later extracted from JSON with `JSON_EXTRACT(data, '$.user_login_id')` in procedures like `p_update_item`, it may be returned as a string `"4"` depending on how the JSON encoding happened.

To ensure it stays numeric in the JSON, explicitly cast it when building the JSON:

```sql
set @JSON = JSON_OBJECT('update_type', 'start', 'item_id', @task_1_id, 'user_login_id', CAST(@user_login_id AS UNSIGNED));
```

Or when extracting it in the receiving procedure, cast it:

```sql
set @user_login_id = CAST(JSON_EXTRACT(data, '$.user_login_id') AS UNSIGNED);
```

The safest approach: cast both when building and extracting JSON to ensure type consistency throughout the call chain.
