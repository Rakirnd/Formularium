# profession-records Specification

## Purpose

Keeps everything about one profession together, so that it can be worked on without the others.

## Requirements

### Requirement: A folder for each profession
Every supported profession SHALL have a folder with the same files: what is incomplete, what is hidden and why, its changes by version, and what to test in game. Each file SHALL concern only that profession.

#### Scenario: Working on one profession
- **WHEN** the user opens the folder of Enchanting
- **THEN** it holds the incomplete records, hidden recipes, changes and tests of Enchanting, and none of another profession

#### Scenario: Nothing to list
- **WHEN** a profession has no hidden recipes
- **THEN** its file exists and says so

### Requirement: Overview of all professions
There SHALL be one page that lists every profession with the number of its recipes, recipes without a source, hidden recipes and open tests, and with links to its files, data and spec.

#### Scenario: Choosing where to start
- **WHEN** the user wants to know which profession lacks the most sources
- **THEN** the overview shows it without opening another file

### Requirement: Each change is written once
The changelog SHALL sort the changes of a version by profession, with those that concern all of them first. The changelog of a profession SHALL be generated from it, and SHALL point to the main one for changes that concern all.

#### Scenario: Change to one profession
- **WHEN** a change is written under Cooking in the main changelog and the files are generated
- **THEN** it is in the changelog of Cooking, and in that of no other profession

#### Scenario: Change to several professions
- **WHEN** a change concerns Alchemy and Enchanting
- **THEN** it is written under both, and is in the changelog of both

#### Scenario: Unknown heading
- **WHEN** the main changelog has a heading that is not a profession
- **THEN** the generation stops, names the heading and changes nothing

### Requirement: Generated files are up to date
The tests SHALL fail when a generated file of a profession, or the overview, no longer matches the data.

#### Scenario: Recipe hidden without generating
- **WHEN** a recipe is hidden and the files are not generated again
- **THEN** the tests report which file is out of date

### Requirement: Tests of a profession
The tests of a profession SHALL use recipes of that profession, and together SHALL cover each kind of source that it has. Tests that concern the whole addon SHALL be in one shared list, and no test SHALL be in both.

#### Scenario: Profession without tests so far
- **WHEN** the user opens the tests of Herbalism
- **THEN** there is a test of its list and one of each kind of source that it has, with the recipe to open and what to expect
