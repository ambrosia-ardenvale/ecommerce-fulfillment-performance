/*
  00_Setup.sql
  Creates the two schemas the other scripts expect.
  Run this first, against a scratch or personal database.
*/
IF SCHEMA_ID('OpenData')  IS NULL EXEC('CREATE SCHEMA OpenData');
IF SCHEMA_ID('Analytics') IS NULL EXEC('CREATE SCHEMA Analytics');
GO
