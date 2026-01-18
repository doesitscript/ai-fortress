#!/bin/bash
# Clear PostgreSQL schema completely
psql -U langfuse -d langfuse << 'SQL'
DROP SCHEMA IF EXISTS public CASCADE;
CREATE SCHEMA public;
GRANT ALL ON SCHEMA public TO langfuse;
GRANT ALL ON SCHEMA public TO public;
SQL




