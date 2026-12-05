# Bash DBMS

A database management system I wrote in pure Bash, with a GUI built on [YAD](https://github.com/v1cont/yad) (Yet Another Dialog).

There is no real database engine behind it. A database is a folder, a table is a folder inside it, and the rows live in a plain text file. Everything else (validation, primary keys, WHERE conditions, updates, deletes) is done with Bash, `awk` and the file system.

I started this as a terminal project and later moved the whole thing to YAD windows, because typing table names and operators in a terminal got annoying fast and it was too easy to make mistakes. With the GUI most choices are picked from lists and drop-downs, so a lot of bad input never reaches the code in the first place.

---

## Contents

- [Requirements](#requirements)
- [Getting started](#getting-started)
- [Walkthrough](#walkthrough)
- [Features](#features)
- [Data types and rules](#data-types-and-rules)
- [Architecture](#architecture)
- [How the data is stored](#how-the-data-is-stored)
- [How it works inside](#how-it-works-inside)
- [Project structure](#project-structure)
- [Troubleshooting](#troubleshooting)
- [Limitations](#limitations)
- [What I'd add next](#what-id-add-next)

---

## Requirements

- Linux with a graphical desktop (GTK 3). It also works inside a VM.
- Bash 4 or newer (the code uses arrays and `${var^^}`)
- `yad`
- `awk`
- GNU `date` (used to check that a date is real, e.g. it rejects `2024-02-30`)

Most distros already have everything except YAD:

```bash
# Ubuntu / Debian / Mint
sudo apt install yad

# Fedora / RHEL / CentOS
sudo dnf install yad

# Arch
sudo pacman -S yad
```

Check it's installed:

```bash
yad --version
```

## Getting started

```bash
git clone <repo-url>
cd Bashscript-DBMS
chmod +x main.sh
./main.sh
```

You can run it from any folder. `main.sh` works out its own location, so the `databases/` folder is always created next to it, not in the folder you ran it from.

## Walkthrough

A quick example to try everything once:

1. **Create Database** and call it `shop`.
2. **Connect to Database** and pick `shop`. The window title changes to `BASH-DBMS - shop` so you always know which database you're in.
3. **Create Table** called `customers` with 3 columns:
   - `id` as `INT`
   - `name` as `VARCHAR`
   - `joined` as `DATE`

   Choose `id` as the primary key. Before anything is written you get a summary of the columns to confirm.
4. **Insert Record** a few times. All the columns show up in one form, and `joined` opens a calendar so you don't have to type the date.
5. **Select Records**, untick `joined`, then add a condition like `id greater than 1`. The result comes back as a table.
6. **Update Records** where `name equals Youssef`, choose the `name` column and give it a new value.
7. **Delete Records** with any condition. It tells you how many rows match and asks before deleting.
8. **Disconnect** to go back to the main menu.

## Features

### Databases

| Action              | What it does                                                         |
|---------------------|----------------------------------------------------------------------|
| Create Database     | Asks for a name, checks it, and creates the folder                    |
| List Databases      | Shows every database with a total count                               |
| Connect to Database | Pick one from the list, then opens the database menu                  |
| Drop Database       | Deletes the database and all its tables after a confirmation          |

### Tables

| Action       | What it does                                                                 |
|--------------|------------------------------------------------------------------------------|
| Create Table | Name, number of columns (1 to 15), name and type for each column, primary key |
| List Tables  | Shows the tables in the connected database                                    |
| Drop Table   | Deletes the table and all its rows after a confirmation                       |

### Records

| Action         | What it does                                                               |
|----------------|----------------------------------------------------------------------------|
| Insert Record  | One form with a field per column, every value is validated before saving     |
| Select Records | Choose the columns to show, optional WHERE condition, result shown as a table |
| Update Records | WHERE condition, then the column to change and its new value                 |
| Delete Records | WHERE condition, shows how many rows match, asks before deleting             |

Anything destructive (drop database, drop table, update, delete) asks for confirmation first. Cancelling at any step just takes you back to the menu without changing anything.

## Data types and rules

### Types

| Type    | Accepts                                   | Rejects                     |
|---------|-------------------------------------------|-----------------------------|
| INT     | `42`, `-7`, `0`                           | `4.5`, `12a`                |
| FLOAT   | `3.14`, `-0.5`, `10`                      | `3.`, `.5`, `1,5`           |
| VARCHAR | any text                                  | text containing `\|`        |
| DATE    | a real date in `YYYY-MM-DD`               | `2024-13-01`, `01-05-2024`  |

### Names

Database, table and column names:
- must start with a letter
- can only have letters, numbers and `_`
- can't be repeated (two tables with the same name, or two columns in the same table)

So `customers`, `order_items` and `table2` are fine, while `2table`, `my table` and `my-table` are rejected.

### Values

- No empty values. Every column needs something.
- No `|` anywhere, because it's the separator in the data file.
- The primary key must be unique. This is checked on insert and on update.

### Conditions

WHERE conditions are built from drop-downs instead of being typed:

| Column type          | Operators available                                                         |
|----------------------|-----------------------------------------------------------------------------|
| INT, FLOAT, DATE     | equals, not equals, greater than, less than, greater or equal, less or equal |
| VARCHAR              | equals, not equals                                                          |

INT and FLOAT values are compared as numbers, so `10 > 9` works as expected. Everything else is compared as text. That's also why dates are stored as `YYYY-MM-DD`: in that format, comparing them as text gives the same order as comparing them as dates.

## Architecture

The app is split into three layers. The GUI only shows windows and returns what the user picked, the logic layer checks the input and does the work, and the storage is just folders and text files.

```mermaid
flowchart LR
    U((User)) -->|clicks / input| P

    subgraph P[Presentation layer - YAD GUI]
        MM[main_menu.sh]
        DM[db_menu.sh]
        G[lib/gui.sh]
    end

    P -->|chosen action| L

    subgraph L[Logic layer - Bash + awk]
        M[main.sh]
        D[database/]
        T[table/]
        R[records/]
        H[lib/helpers.sh]
        V[lib/validation.sh]
    end

    L -->|read / write files| S

    subgraph S[Storage - file system]
        DB[(databases/)] --> DBF["shop/ (database)"] --> TF["customers/ (table)"] --> F[metadata + data]
    end
```

### Menu flow

```mermaid
flowchart LR
    MM[Main Menu] --> CDB[Create Database]
    MM --> LDB[List Databases]
    MM --> CON[Connect to Database]
    MM --> DDB[Drop Database]
    MM --> EX[Exit]

    CON -->|connected| DM[Database Menu]

    DM --> CT[Create Table]
    DM --> LT[List Tables]
    DM --> DT[Drop Table]
    DM --> IR[Insert Record]
    DM --> SR[Select Records]
    DM --> UR[Update Records]
    DM --> DR[Delete Records]
    DM --> DC[Disconnect]

    DC -.->|back| MM
```

The editable version of both diagrams is in [`docs/bash-dbms-diagram.drawio`](docs/bash-dbms-diagram.drawio). Open it with [draw.io](https://app.diagrams.net).

## How the data is stored

```
databases/
└── shop/                 <- database
    ├── customers/        <- table
    │   ├── metadata
    │   └── data
    └── orders/
        ├── metadata
        └── data
```

**`metadata`** describes the columns, one per line: name, type, and `PRIMARY_KEY` or `NONE`.

```
id INT PRIMARY_KEY
name VARCHAR NONE
joined DATE NONE
```

**`data`** holds the rows, one per line, with the fields in the same order as `metadata` and separated by `|`.

```
1|Youssef|2024-03-01
2|Lamia|2024-05-17
```

Because it's all plain text you can open these files in any editor and see exactly what the program did. That helped me a lot while testing.

## How it works inside

### Startup

`main.sh` finds its own folder, sets `DATABASES_DIR`, creates it if needed, then sources every `.sh` file in this order:

```
lib -> database -> table -> records -> menus
```

Each file only defines functions, nothing runs on load. After everything is loaded, `main.sh` calls `main_menu` and the app starts. The order matters because the menus call functions from all the other folders.

### Menus

Both menus are `while true` loops. Each loop refreshes the list (databases or tables), shows the menu, and runs the chosen action. When an action finishes, or fails, or gets cancelled, you're back at the same menu. Closing the window or pressing Exit/Disconnect breaks the loop.

The connected database is kept in one global variable, `CURRENT_DB`. Every table and record action calls `check_connection` first, and the variable is cleared on disconnect.

### Reading a table

`load_table_metadata` reads the `metadata` file line by line and fills three things:

- `COL_NAMES`: column names
- `COL_TYPES`: column types
- `PK_INDEX`: position of the primary key column (starting from 1, same as `awk` fields)

Every record operation starts with this, so the rest of the code never has to read `metadata` again.

### WHERE conditions with awk

Select, update and delete all filter rows the same way, so I wrote the comparison once as an `awk` function, `matches()`, stored in `AWK_MATCH` in `helpers.sh`:

```awk
function matches(a, op, b, t,   x, y) {
    if (t == "INT" || t == "FLOAT") { x = a + 0; y = b + 0 }
    else                            { x = a ""; y = b "" }
    if (op == "=")  return x == y
    ...
}
```

Adding `+ 0` forces a number comparison and adding `""` forces a text comparison. Each operation glues this function in front of its own `awk` program, for example delete keeps only the rows that don't match:

```bash
awk -F'|' ... "$AWK_MATCH"'!matches($i, op, v, t)' data > data.tmp
```

All the values are passed with `awk -v`, never pasted into the awk code, so whatever the user types can't break the script.

### Insert

All the fields are shown in one YAD form. The result comes back one value per line, gets read into an array, and each value is validated against its column type. For the primary key column, the existing keys are pulled out with `cut` and searched with `grep -Fxq` (exact, whole-line match, so `1` doesn't match `10`). If everything passes, the values are joined with `|` and appended to `data`.

### Update

Update was the hardest part, mostly because of the primary key:

- It counts the matching rows first, so it can tell you the number before changing anything.
- If you're updating the primary key column and more than one row matches, it stops, since they would all end up with the same key.
- It checks that the new key isn't already used by a row that is **not** being updated.
- The new content is written to `data.tmp` and then moved over `data`. If anything fails along the way, the temp file is deleted and the original file is left as it was.

Delete uses the same temp file and `mv` approach.

### The GUI layer

All YAD calls go through `yad_window` in `gui.sh`, which adds the shared options (centered window, padding, title, icon, date format). On top of that there are small helpers like `gui_entry`, `gui_pick_one`, `gui_confirm`, `gui_error` and `gui_show_table`, so the feature files read like normal logic instead of long YAD commands.

A few YAD things I had to work around:

- YAD uses `!` to split items in a drop-down, so an operator like `!=` breaks the list. That's why the drop-down shows words ("not equals") and `operator_from_label` turns them back into symbols.
- For the same reason, drop-down items are joined with `@` using `--item-separator="@"`.
- YAD sometimes adds a trailing `|` to its output, so results are cleaned with `${result%%|}` before they're used.

### Theme

The colors come from `src/theme/gtk-3.0/gtk.css`. `yad_window` sets `XDG_CONFIG_HOME` to `src/theme` only for the YAD command it runs, so GTK picks up my CSS for these windows and nothing in your own desktop settings is changed.

## Project structure

```
main.sh                     entry point
src/
├── lib/
│   ├── gui.sh              YAD wrappers: windows, menus, dialogs, lists, tables
│   ├── helpers.sh          connection check, listing, metadata, WHERE conditions, awk matcher
│   └── validation.sh       is_valid_name and validate_value
├── menus/
│   ├── main_menu.sh        database-level menu
│   └── db_menu.sh          menu shown after connecting
├── database/
│   ├── create_database.sh
│   ├── list_database.sh
│   ├── connect_database.sh
│   └── drop_database.sh
├── table/
│   ├── create_table.sh
│   ├── list_table.sh
│   └── drop_table.sh
├── records/
│   ├── insert_record.sh
│   ├── select_record.sh
│   ├── update_record.sh
│   └── delete_record.sh
└── theme/
    ├── gtk-3.0/gtk.css     window colors
    ├── cat.png             image shown on the menus
    └── cat-small.png       image shown on the other windows
```

One function per file, and the file is named after the function. If you want to add a feature, you add a file in the right folder and a row in the menu, and `main.sh` picks it up on its own.

## Troubleshooting

**`yad: command not found`**
YAD isn't installed. See [Requirements](#requirements).

**`cannot open display` or no window shows up**
YAD needs a graphical session. It won't work over plain SSH or in a terminal-only server. Run it from a desktop session, or use `ssh -X` if you need it remotely.

**`Permission denied` when running `./main.sh`**
Run `chmod +x main.sh`, or start it with `bash main.sh`.

**Valid dates are rejected**
The date check uses GNU `date -d`. On systems that don't have GNU date (macOS for example) it will reject every date.

**The windows look plain**
The theme needs GTK 3. On older YAD builds that use GTK 2, the CSS is ignored and you get the default look. Everything still works.

## Limitations

These are things I knowingly left out to keep the project in Bash:

- One condition per query, no `AND` / `OR`
- No NULL values
- No joins, indexes, or foreign keys
- No transactions, and no locking if two copies of the app edit the same table at the same time
- Every operation reads the whole `data` file, so it's fine for small tables and gets slow on big ones
- `|` can't be used inside values
- A table can't be changed after it's created (no adding or removing columns)

## What I'd add next

- `AND` / `OR` in conditions
- Sorting the select result by a column
- Alter table (add, rename or drop a column)
- Export a table to CSV
- A terminal mode for machines without a desktop
