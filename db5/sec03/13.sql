-- [05]
-- Buffer Pool 크기 확인
SELECT @@innodb_buffer_pool_size / 1024 / 1024 AS buffer_pool_mb;