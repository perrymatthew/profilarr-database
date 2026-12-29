-- @operation: export
-- @entity: batch
-- @name: Add EMUWAREZ to Banned Language Groups
-- @exportedAt: 2026-12-29T06:31:18.969Z
-- @opIds: 17319, 17320, 17321

-- --- BEGIN op 17319 ( create regular_expression "EMUWAREZ" )
insert into "regular_expressions" ("name", "pattern", "description", "regex101_id") values ('EMUWAREZ', '(?<=^|[\s.-])4kHdHub\b', NULL, NULL);

insert into "tags" ("name") values ('Release Group') on conflict ("name") do nothing;

INSERT INTO regular_expression_tags (regular_expression_name, tag_name) VALUES ('EMUWAREZ', 'Release Group');

insert into "tags" ("name") values ('WEB-DL') on conflict ("name") do nothing;

INSERT INTO regular_expression_tags (regular_expression_name, tag_name) VALUES ('EMUWAREZ', 'WEB-DL');
-- --- END op 17319

-- --- BEGIN op 17320 ( update regular_expression "EMUWAREZ" )
update "regular_expressions" set "pattern" = '(?<=^|[\s.-])EMUWAREZ\b' where "name" = 'EMUWAREZ' and "pattern" = '(?<=^|[\s.-])4kHdHub\b';
-- --- END op 17320

-- --- BEGIN op 17321 ( update custom_format "Banned Language Groups" )
INSERT INTO custom_format_conditions (custom_format_name, name, type, arr_type, negate, required)
VALUES ('Banned Language Groups', 'EMUWAREZ', 'release_group', 'all', 0, 0);

INSERT INTO condition_patterns (custom_format_name, condition_name, regular_expression_name) VALUES ('Banned Language Groups', 'EMUWAREZ', 'EMUWAREZ');
-- --- END op 17321
