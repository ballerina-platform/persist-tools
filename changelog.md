# Changelog
This file contains all the notable changes done to the Ballerina Persist Tools through the releases.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added

- [Add HTTP data service generation from a persist model](https://github.com/ballerina-platform/ballerina-spec/issues/1503)
- [Add GraphQL data service generation from a persist model](https://github.com/ballerina-platform/ballerina-spec/issues/1520)

### Changed

- [Build with Ballerina Swan Lake Update 14 and Java 25, and add the native dependency as `platform.java25.dependency`](https://github.com/ballerina-platform/ballerina-library/issues/9153)
- [Create an index for each foreign key in the generated PostgreSQL and MSSQL scripts](https://github.com/ballerina-platform/ballerina-library/issues/9945)

### Fixed

- [Keep every `ballerina/constraint` annotation of the model in the generated types](https://github.com/ballerina-platform/ballerina-library/issues/9376)
- [Fix `bal persist` appending a duplicate table to `Config.toml` when the existing table key is quoted](https://github.com/ballerina-platform/ballerina-library/issues/10042)

## [1.10.1] - 2026-12-04

### Fixed

- [Fix `bal persist` dropping the doc comment of a foreign key field declared in the model](https://github.com/ballerina-platform/ballerina-library/issues/9996)
- [Fix `bal build` regenerating the persist client on every build when the model and the tool entry have not changed](https://github.com/ballerina-platform/ballerina-library/issues/9817)

## [1.10.0] - 2026-11-05

### Added

- [Generate the `offsetClause` argument on the `get` resources of SQL clients](https://github.com/ballerina-platform/ballerina-library/issues/5846)
- [Add doc comments to the generated types, carrying the model's doc comments](https://github.com/ballerina-platform/ballerina-library/issues/9390)

### Fixed

- [Fix database introspection failure when a foreign key references a table outside the introspected schema](https://github.com/ballerina-platform/ballerina-library/issues/9255)
- [Fix `bal persist pull --tables` generating enums of tables that were not selected](https://github.com/ballerina-platform/ballerina-library/issues/9393)
- [Fix `bal persist pull` crashing when the input ends before a prompt is answered](https://github.com/ballerina-platform/ballerina-library/issues/9392)
- [Return `persist:ReadBackError` from generated `put` when the update is saved but the record cannot be read back](https://github.com/ballerina-platform/ballerina-library/issues/9439)

## [1.9.3] - 2026-09-23

### Fixed

- [Fix compilation errors in generated Google Sheets clients caused by resolving an incompatible `ballerinax/googleapis.sheets` version](https://github.com/ballerina-platform/ballerina-library/issues/9167)

## [1.9.2] - 2026-03-20

### Fixed

- [Fix invalid model generation when entity or field names match Ballerina reserved keywords (e.g. `class`)](https://github.com/ballerina-platform/ballerina-library/issues/8531)

## [1.9.0] - 2026-02-24

### Added

- [Add multi-model support for persist](https://github.com/ballerina-platform/ballerina-library/issues/8503)

## [1.8.0] - 2025-01-07

### Added

- [Add documentation for generated client](https://github.com/ballerina-platform/ballerina-library/issues/8467)
- [Support eager loading for get all methods in generated client](https://github.com/ballerina-platform/ballerina-library/issues/8488)
- [Add support for selecting tables in ballerina persist pull command](https://github.com/ballerina-platform/ballerina-library/issues/8468)
- [Add support for individual init parameters support in persist clients](https://github.com/ballerina-platform/ballerina-library/issues/8505)

### Changed
- [Fix an SQL script generation order issue when there are multiple associations](https://github.com/ballerina-platform/ballerina-library/issues/7921)

## [1.4.0] - 2024-08-20

### Changed
- Fix an issue where client API is still generated even if all entities contain unsupported field(s)
- Fix an issue where unique indexes are declared twice in script.sql in one-to-one associations
- Fix an issue where the cardinality of the first association is taken as the cardinality of all the other associations between same entities
- [Fix an issue where table name of the entity becomes empty when doc comments are above the entity definition](https://github.com/ballerina-platform/ballerina-library/issues/6497)

### Added
- [Add introspection support for PostgreSQL databases](https://github.com/ballerina-platform/ballerina-library/issues/6333)
- [Add introspection support for MSSQL databases](https://github.com/ballerina-platform/ballerina-library/issues/6460)
- [Add h2 database support as a datastore](https://github.com/ballerina-platform/ballerina-library/issues/5715)
- [Add support for generating client APIs for the test datastore](https://github.com/ballerina-platform/ballerina-library/issues/5840)

## [1.3.0] - 2024-05-03

### Changed
- [Refactor migrate command and test cases to support more scenarios](https://github.com/ballerina-platform/ballerina-library/issues/6189)
- [Fix a bug in the `migrate` command where tables with `@sql:Name` annotations are recreated](https://github.com/ballerina-platform/ballerina-library/issues/6374)

### Added
- [Added support for PostgreSQL as a datasource](https://github.com/ballerina-platform/ballerina-standard-library/issues/5829)
- [Integrate the persist code generation to the bal build command](https://github.com/ballerina-platform/ballerina-library/issues/5784)
- [Added introspection support for MySQL databases](https://github.com/ballerina-platform/ballerina-library/issues/6014)
- [Added advanced annotation support for SQL databases](https://github.com/ballerina-platform/ballerina-library/issues/6013)
- [Added support for name, type, generated and relation annotations in migrate command](https://github.com/ballerina-platform/ballerina-library/issues/6189)
- [Added support for index and unique index annotations in migrate command](https://github.com/ballerina-platform/ballerina-library/issues/6189)

## [1.2.1] - 2021-11-21

### Changed
- [Fixed the issue related to existing configurations in Config.toml file](https://github.com/ballerina-platform/persist-tools/issues/314)
- [Fix the logic in persist client generation with respect to refColumns in the joinMetadata](https://github.com/ballerina-platform/persist-tools/issues/312)

## [1.2.0] - 2023-09-19

### Added
- [Added support for module names with module seperator](https://github.com/ballerina-platform/persist-tools/issues/273)

## [1.1.0] - 2023-07-04

### Added
- [Added support for MSSQL as a datasource](https://github.com/ballerina-platform/ballerina-standard-library/issues/4506)

### Changed
- [Updated error messages to be consistent across all data sources](https://github.com/ballerina-platform/ballerina-standard-library/issues/4360)
- [Removed constraint ID from foreign keys in generated SQL scripts](https://github.com/ballerina-platform/ballerina-standard-library/issues/4581)


## [1.0.0] - 2021-06-01

### Added

### Changed
- [Fix bug in generated types when there are byte[] typed fields](https://github.com/ballerina-platform/ballerina-standard-library/issues/4075)
- [Fix bug in supporting optional byte[] type](https://github.com/ballerina-platform/ballerina-standard-library/issues/4074)
- [Migrate the generation of database_configuration.bal to generate command](https://github.com/ballerina-platform/ballerina-standard-library/issues/4118)
- [Change Ballerina.toml configs generation in persist tooling](https://github.com/ballerina-platform/ballerina-standard-library/issues/4135)

## [0.1.0] - 2023-02-21

### Added
 
- Support to for `bal persist init` command
- Support to for `bal persist generate` command
- Support to for `bal persist push` command
