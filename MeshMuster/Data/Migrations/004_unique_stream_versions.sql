-- Firmware details distinguish board bundles. OTAFIX base and package are metadata.
CREATE TEMP TABLE release_duplicates AS
SELECT id, keeper FROM (
    SELECT id, first_value(id) OVER (
        PARTITION BY stream_id, version_label,
                     CASE WHEN version_label GLOB 'OTAFIX *' THEN '' ELSE detail END
        ORDER BY is_prerelease, published_at DESC, github_id DESC
    ) AS keeper FROM releases
) WHERE id <> keeper;

UPDATE devices SET firmware_release_id = d.keeper
  FROM release_duplicates d WHERE firmware_release_id = d.id;
UPDATE devices SET bootloader_release_id = d.keeper
  FROM release_duplicates d WHERE bootloader_release_id = d.id;

-- Only the winning publication's downloads are current.
DELETE FROM release_assets WHERE release_id IN (SELECT id FROM release_duplicates);
DELETE FROM releases WHERE id IN (SELECT id FROM release_duplicates);
DROP TABLE release_duplicates;

CREATE UNIQUE INDEX ux_releases_stream_version ON releases (
    stream_id, version_label, CASE WHEN version_label GLOB 'OTAFIX *' THEN '' ELSE detail END
);
