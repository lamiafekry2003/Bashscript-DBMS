# Bash DBMS

A small database management system written in Bash, with a GUI built on [YAD](https://github.com/v1cont/yad).

Databases are folders, tables are folders inside them, and every table keeps its rows in a plain text file. No SQL engine and nothing to install apart from YAD. The idea was to see how far you can get with Bash, `awk` and the file system alone.

## Requirements

- Linux with a desktop (GTK 3)
- Bash 4 or newer
- `yad`
- `awk` and GNU `date` (already there on most distros)

Install YAD:

```bash
# Ubuntu / Debian
sudo apt install yad

# Fedora / RHEL
sudo dnf install yad
```

## Running it

```bash
git clone <repo-url>
cd Bashscript-DBMS
chmod +x main.sh
./main.sh
```

The `databases/` folder is created next to `main.sh` on the first run.

## What you can do

**Databases**
- Create, list, connect to and drop a database

**Tables** (after connecting to a database)
- Create a table: choose up to 15 columns, give each one a type, then pick the primary key
- List tables
- Drop a table

**Records**
- Insert a row (date columns open a calendar picker)
- Select rows: choose which columns to show and optionally filter with a WHERE condition
- Update rows that match a condition
- Delete rows that match a condition

Every delete, drop and update asks for confirmation first and shows how many rows it will touch.

### Data types

| Type    | Accepts                          |
|---------|----------------------------------|
| INT     | whole numbers, e.g. `42`, `-7`   |
| FLOAT   | numbers, e.g. `3.14`, `-0.5`     |
| VARCHAR | any text                         |
| DATE    | a real date in `YYYY-MM-DD`      |

### Conditions

WHERE conditions are picked from drop-downs rather than typed:

- INT, FLOAT and DATE columns: `=`, `!=`, `>`, `<`, `>=`, `<=`
- VARCHAR columns: `=` and `!=` only

Numbers are compared as numbers and everything else as text, so dates in `YYYY-MM-DD` sort correctly.

### Rules

- Database, table and column names must start with a letter and contain only letters, numbers and `_`
- Values can't be empty and can't contain `|` (it's the field separator)
- Primary keys must be unique, on insert and on update

## How the data is stored

```
databases/
└── shop/                 <- database
    └── customers/        <- table
        ├── metadata
        └── data
```

`metadata` has one line per column: name, type, and whether it's the primary key.

```
id INT PRIMARY_KEY
name VARCHAR NONE
joined DATE NONE
```

`data` has one line per row, fields separated by `|`, in the same order as `metadata`.

```
1|Ali|2024-03-01
2|Sara|2024-05-17
```

Since it's all plain text, you can open these files and check what the program wrote.

## Project structure

```
main.sh                 entry point, loads everything under src/ and opens the main menu
src/
├── lib/
│   ├── gui.sh          YAD wrappers (menus, dialogs, lists, tables)
│   ├── helpers.sh      shared logic: loading tables, metadata, WHERE conditions
│   └── validation.sh   name and value checks
├── menus/
│   ├── main_menu.sh    database-level menu
│   └── db_menu.sh      menu shown after connecting to a database
├── database/           create / list / connect / drop database
├── table/              create / list / drop table
├── records/            insert / select / update / delete
└── theme/              GTK CSS and images used by the windows
```

`main.sh` sources the folders in order (`lib`, `database`, `table`, `records`, `menus`) and then calls `main_menu`. Each feature lives in its own file as a single function.

The custom theme is loaded by pointing `XDG_CONFIG_HOME` at `src/theme` only for the YAD windows, so it doesn't change anything in your own desktop settings.

## Limitations

- One condition per query (no `AND` / `OR`)
- No NULL values, every column needs a value
- No joins, indexes or transactions
- Every operation reads the whole data file, so it's meant for small tables
