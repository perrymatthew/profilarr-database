-- @operation: export
-- @entity: batch
-- @name: Set sensible quality size limits (MB per minute)
-- @exportedAt: 2026-12-30T19:00:00.000Z
-- @opIds: 90002

-- --- BEGIN op 90002 ( Set sensible quality size limits (MB per minute) )
UPDATE radarr_quality_definitions SET min_size = 40, preferred_size = 150, max_size = 300 WHERE name = 'Radarr' AND quality_name = 'Bluray-2160p';
UPDATE radarr_quality_definitions SET min_size = 40, preferred_size = 150, max_size = 300 WHERE name = 'Radarr' AND quality_name = 'WEBDL-2160p';
UPDATE radarr_quality_definitions SET min_size = 15, preferred_size = 60, max_size = 150 WHERE name = 'Radarr' AND quality_name = 'Bluray-1080p';
UPDATE radarr_quality_definitions SET min_size = 15, preferred_size = 60, max_size = 150 WHERE name = 'Radarr' AND quality_name = 'WEBDL-1080p';
UPDATE radarr_quality_definitions SET min_size = 200, preferred_size = 700, max_size = 1200 WHERE name = 'Radarr' AND quality_name = 'Remux-2160p';
UPDATE sonarr_quality_definitions SET min_size = 30, preferred_size = 110, max_size = 300 WHERE name = 'Sonarr' AND quality_name = 'Bluray-2160p';
UPDATE sonarr_quality_definitions SET min_size = 30, preferred_size = 110, max_size = 250 WHERE name = 'Sonarr' AND quality_name = 'WEBDL-2160p';
UPDATE sonarr_quality_definitions SET min_size = 10, preferred_size = 50, max_size = 120 WHERE name = 'Sonarr' AND quality_name = 'Bluray-1080p';
UPDATE sonarr_quality_definitions SET min_size = 10, preferred_size = 50, max_size = 120 WHERE name = 'Sonarr' AND quality_name = 'WEBDL-1080p';
UPDATE sonarr_quality_definitions SET min_size = 100, preferred_size = 400, max_size = 800 WHERE name = 'Sonarr' AND quality_name = 'Remux-2160p';
-- --- END op 90002
