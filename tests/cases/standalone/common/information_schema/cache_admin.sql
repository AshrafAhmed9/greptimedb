DESC TABLE information_schema.caches;

DESC TABLE information_schema.ssts_cache;

CREATE TABLE cache_admin_demo (
    host STRING PRIMARY KEY,
    ts TIMESTAMP TIME INDEX,
    val DOUBLE
) ENGINE=mito;

INSERT INTO cache_admin_demo VALUES ('a', 1000, 1.0), ('b', 2000, 2.0);

ADMIN FLUSH_TABLE('cache_admin_demo');

ADMIN WARMUP_TABLE('public.cache_admin_demo', 'start_time=1970-01-01T00:00:01Z,end_time=1970-01-01T00:00:02Z');

SELECT file_format, min_ts, max_ts, cached_size <= file_size AS data_valid,
       cached_index_size <= index_file_size AS index_valid
FROM information_schema.ssts_cache
WHERE table_id = (SELECT table_id FROM information_schema.tables
                  WHERE table_schema = 'public' AND table_name = 'cache_admin_demo')
  AND max_ts >= '1970-01-01T00:00:02Z'
  AND min_ts < '1970-01-01T00:00:02Z';

SELECT count(*) FROM information_schema.ssts_cache WHERE region_id = 18446744073709551615;

SELECT count(*) FROM information_schema.caches WHERE cache_name = 'sst_meta' AND node_id = 18446744073709551615;

ADMIN WARMUP_TABLE('cache_admin_demo', 'start_time=1970-01-01T00:00:00Z');

-- SQLNESS REPLACE \|\s+[0-9]+\s+\| NODES
ADMIN CLEAR_CACHE('memory');

ADMIN CLEAR_CACHE('unknown_cache');

DROP TABLE cache_admin_demo;
