# Seabird CTD Data Processing Toolkit

This project contains scripts and interactive apps for converting and checking
Sea-Bird CTD cast data from SFER cruises. It supports the full workflow, from
preparing a cruise folder and checking file names to processing casts with the
Sea-Bird SBE Data Processing software. All casts are converted with both the
downcast and the upcast in the `CNV` folder. The tools help review data
quality with pump status, let you test and compare conductivity and oxygen
alignment values, and browse the converted CNV files as interactive plots.

## Software requirements

- **Windows.** The Sea-Bird processing software runs only on Windows.
- [**Sea-Bird SBE Data Processing.**](https://242648281.fs1.hubspotusercontent-na2.net/hubfs/242648281/Software/SBE_Data_Processing.zip) Used for all CTD conversions. The alignment
experiment scripts run its batch program, `SBEBatch.exe`, so the SBE Data
Processing installation folder must be on the `PATH` of the terminal.
- **Python 3.11 or newer**, with the packages in 
`requirements.txt` (`dash`, `pandas`, `plotly`). See [Installation](#installation).
- **A bash terminal** with `perl`, `sed`, and `awk`, for the shell scripts
(`init_cruise_folder.sh`, `experiment_TC_delays.sh`, and
`experiment_O_delays.sh`). They run in WSL, Git Bash, MSYS2, Cygwin, and probably on many other flavors. Git
Bash includes `perl`; in Cygwin, install the `perl` package.
- **A web browser**, for the interactive apps (`plot_alignment.py`,
`plot_cnv_files.py`, `plot_single_folder.py`, and `app_pump_status.py`).

Documentation for the Sea-Bird SBE Data Processing software is in the `DOC`
folder:

- `SBE_Data_Processing_Training.pdf` page 335 covers conductivity alignment.
- `SBE_Data_Processing_Training.pdf` page 343 covers oxygen alignment.
- `SBE_parameters.xlsx` lists default values for several SBE Data Processing
steps.



## Installation

The scripts and apps need Python 3 with the packages listed in
`requirements.txt`. Install them in a virtual environment so they stay
separate from other Python projects. Run these commands in this folder. The
environment name `.venv` is only an example.

In Windows PowerShell:

```powershell
python -m venv .venv
.\.venv\Scripts\Activate.ps1
python -m pip install -r requirements.txt
```

If PowerShell refuses to run `Activate.ps1`, allow local scripts for your user
once with `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`, then activate
again.

In bash on WSL or Linux:

```bash
python3 -m venv .venv
source .venv/bin/activate
python -m pip install -r requirements.txt
```

In Git Bash on Windows, the activation script is in a different folder:

```bash
python -m venv .venv
source .venv/Scripts/activate
python -m pip install -r requirements.txt
```

Activate the environment again in each new terminal before running the scripts.
Run `deactivate` to leave it.

With conda, create an environment and choose the Python 3 version. The name
`sbe-ctd` and the version `3.14` are only examples; use any unused environment name and any Python 3.11 or newer:

```powershell
conda create -n sbe-ctd python=3.14
conda activate sbe-ctd
python -m pip install -r requirements.txt
```

The same commands work in bash. Activate the conda environment again in each
new terminal. Run `conda deactivate` to leave it.

## Recommended CTD conversion workflow



### Prepare the cruise folder

Do these steps for both options below.

1. Initialize the cruise folder for conversion with `init_cruise_folder.sh`.
  Run it in a bash terminal from this directory:
2. Copy the original CTD cast files to the `CNV` directory.
3. Read the cruise field notes or data sheet, and rename the files in the
  `CNV` folder if necessary.
4. Make sure the filenames follow the naming convention
  `<cruise_name>_Stn.<station_name>[_running_cast_number]`. Running cast number is optional in this SW, except when necessary to separate two or more casts at the same station.
5. Convert all data in the `CNV` directory with the Sea-Bird SBE Data
  Processing software, **always including both the downcast and the upcast**.
   Include the pump status variable if it is available. Keeping both casts in
   `CNV` means no cast is lost to faulty downcast detection, and the alignment
   experiments read their input from `CNV`.

Then choose one of the two options.

### Option 1: Use the default alignment values

Use this option if the default conductivity and oxygen alignment values are
good enough. No alignment steps are needed after preparing the cruise folder;
continue with [Remove the surface soak](#remove-the-surface-soak).

### Option 2: Find the best alignment values

Use this option to test and choose the conductivity and oxygen alignment
values.

1. If the pump status variable is available, run `pump_status_report.py` (see
  [Command-line pump report](#command-line-pump-report)) to review the data
   quality of the converted casts.
2. Run `experiment_TC_delays.sh` (see
  [Conductivity alignment experiment](#conductivity-alignment-experiment))
   and `experiment_O_delays.sh` (see
   [Oxygen alignment experiment](#oxygen-alignment-experiment)) to test the
   temperature-conductivity and oxygen alignment values. Both read their
   input, `.psa`, and `.xmlcon` files from the `CNV` folder. Review the results
   with `plot_alignment.py`.
3. Run the conversion once more in the `CNV` folder, using the chosen
  alignment values and still including both the downcast and the upcast.

### Remove the surface soak

After either option, remove the surface soak from the processed casts with
`soak_removal/review_app.py` (see
[Surface soak removal app](#surface-soak-removal-app)). Review each cast in
`CNV/06-drv` and save the trimmed files, which are written to the
`SOAK_REMOVED` folder next to `CNV`.

```mermaid
flowchart TD
    P1["Initialize cruise folder<br/>init_cruise_folder.sh"]
    P2["Copy original cast files to CNV"]
    P3["Check field notes / data sheet<br/>and rename files if necessary"]
    P4["Check naming convention<br/>cruise_Stn.station_castnumber"]
    P5["Convert down- and upcast in CNV<br/>(include pump status)"]
    CHOICE{"Alignment values?"}

    SOAK["Remove surface soak<br/>soak_removal/review_app.py<br/>(output in SOAK_REMOVED)"]

    B1["Step 1: Review data quality<br/>pump_status_report.py<br/>(if pump status available)"]
    B2["Step 2: Run experiment_TC_delays.sh and<br/>experiment_O_delays.sh, review with plot_alignment.py"]
    B3["Step 3: Rerun conversion in CNV<br/>with chosen alignment values"]

    P1 --> P2 --> P3 --> P4 --> P5 --> CHOICE
    CHOICE -- "Option 1: defaults" --> SOAK
    CHOICE -- "Option 2: find best values" --> B1 --> B2 --> B3 --> SOAK
```





## Inspect CNV file lengths

Use the pump status report to review the data quality of the converted casts.
`compare_cnv_lengths.py` is only needed for cruises that were converted the
earlier way, with downcast-only files in `CNV` and down- and upcast files in
`UPDOWN`. In the current workflow, `CNV` always holds both casts, so there is
nothing to compare.

### Command-line pump report

To produce a pump status report in a terminal for a directory and all its
subfolders, run the script from the directory that contains the cruise folder
and give the path to the converted CNV files. For example:

```powershell
python pump_status_report.py HG26139\CNV\01-cnv
```

By default, the script writes `pump_status_report.txt` inside the analyzed
directory. Specify another output file with:

```powershell
python pump_status_report.py HG26139\CNV\01-cnv `
  --output HG26139\pump_status_report.txt
```

Pump-on files are ordered from shortest to longest duration. The same report
is also available as an interactive app; see
[Pump status report app](#pump-status-report-app).

### Compare CNV data lengths

This script applies to cruises converted the earlier way, where `CNV` held
downcast-only files and `UPDOWN` held the down- and upcast files. To compare
matching filenames in `CNV/01-cnv` and `UPDOWN/01-cnv`, run the
script from the directory that contains the cruise folder and give the cruise
folder name:

```powershell
python compare_cnv_lengths.py HG26139
```

The tab-separated output shows the filename, then the `CNV/01-cnv` length as a
percentage of the corresponding `UPDOWN/01-cnv` length, both row counts, their
signed row difference, and the maximum pressure (`prDM`) in the
`UPDOWN/01-cnv` file. Results with the smallest relative CNV length are shown
first. Filename matching is case-insensitive.

## Conductivity alignment experiment

`experiment_TC_delays.sh` reprocesses a cruise with several
conductivity alignment values so you can compare the results. Run it in a bash
terminal (WSL, Git Bash, MSYS2, or Cygwin on Windows) from the directory that
contains the cruise folder, giving the cruise folder name as the argument:

```bash
bash experiment_TC_delays.sh <cruise_name> [<start_delay> <end_delay> <number_of_values>]
```

The optional delay arguments are in seconds. The tested values are spread
evenly from the start delay to the end delay, including both. Give all three
or none. Without them, the script tests 4 values from 0.03 to 0.09 seconds
(0.03, 0.05, 0.07, 0.09). The Sea-Bird default for conductivity is
0.073 seconds.

For example, to use the default values, or to test 5 values from 0.06 to 0.08
seconds (0.06, 0.065, 0.07, 0.075, 0.08):

```bash
bash experiment_TC_delays.sh HG26139
bash experiment_TC_delays.sh HG26139 0.06 0.08 5
```

The script needs the Sea-Bird batch program `SBEBatch.exe` to be available
from the terminal. It copies the `.psa` files from the cruise's `CNV` folder
and the `.xmlcon` files from `CNV/05-loop`, and reads its input data from
`CNV/02-flt`, so the Convert and Filter steps in `CNV` must already be done
for all casts, including both the downcast and the upcast. Each tested
alignment value gets its own folder under `<cruise_name>/ALIGN_TC/OUT/`.
Compare those folders with the
[Alignment profile explorer](#alignment-profile-explorer).

The script stops with an error if `SBEBatch.exe` is not on the PATH, if
`CNV/02-flt` contains no `.cnv` files, or if any of its output folders already
exist under `ALIGN_TC/OUT/`. Remove or rename earlier results before rerunning
it.

The earlier WSL-only version is kept as `experiment_TC_delays_obsolete.sh`.

## Oxygen alignment experiment

`experiment_O_delays.sh` reprocesses a cruise with several oxygen
alignment values. Run it the same way as the conductivity experiment, in a bash
terminal from the directory that contains the cruise folder:

```bash
bash experiment_O_delays.sh <cruise_name> [<start_delay> <end_delay> <number_of_values>]
```

The optional delay arguments work the same way as for the conductivity
experiment. Without them, the script tests 5 values from 2 to 6 seconds
(2.0, 3.0, 4.0, 5.0, 6.0). The Sea-Bird default for oxygen is 3.5 seconds.

For example, to use the default values, or to test 5 values from 2 to 3
seconds (2.0, 2.25, 2.5, 2.75, 3.0):

```bash
bash experiment_O_delays.sh HG26139
bash experiment_O_delays.sh HG26139 2 3 5
```

Like the conductivity experiment, it needs `SBEBatch.exe` and copies the
`.psa` and `.xmlcon` files from the cruise's `CNV` folder. Its input data come
from `<cruise_name>/CNV/01-cnv`, so the Convert step must already be done in
`CNV` for all casts, including both the downcast and the upcast. Each tested
alignment value gets its own folder under `<cruise_name>/ALIGN_O/OUT/`, which
you can compare with the
[Alignment profile explorer](#alignment-profile-explorer).

The script stops with an error if `SBEBatch.exe` is not on the PATH, if
`CNV/01-cnv` contains no `.cnv` files, or if any of its output folders
already exist under `ALIGN_O/OUT/`. Remove or rename earlier results before
rerunning it.

The earlier WSL-only version is kept as `experiment_O_delays_obsolete.sh`.

## Alignment profile explorer

Run the alignment comparison app with:

```powershell
python plot_alignment.py "D:\path\to\alignment-root"
```

The app finds `.cnv` files in `OUT/*/06-drv`, presents the filenames shared by
all folders once, and creates one interactive pressure profile per folder
directly under `OUT`.

The path can be an alignment folder that directly contains
`OUT/*/06-drv`, or a parent whose immediate subfolders contain that structure.
If several matching subfolders are found, the app lists them in the terminal
and prompts you to select one by number. If the path is omitted, the app uses
the directory containing `plot_alignment.py`.

Open the local address printed in the terminal, normally
[http://127.0.0.1:8050](http://127.0.0.1:8050).

Select one CNV filename, the scan range to keep, and up to
five variables. The same selections are applied to every folder plot. Pressure
is plotted downward, and each selected variable has its own x-axis scale.
The **Custom X/Y axes** tab lets you select one X variable and one Y variable
for a single-axis plot of each alignment folder. It defaults to oxygen (ml/l)
on X and temperature on Y. Its Y axis is inverted.

## Surface soak removal app

`soak_removal/review_app.py` removes the surface soak from processed CNV
files, usually the files in `CNV/06-drv`. It is the CNV version of the
NetCDF soak review app (`main.py review-soak`) in the CTD_QARTOD project. Run
it with the input folder, which is required:

```powershell
python soak_removal\review_app.py HG26193\CNV\06-drv
```

Open [http://127.0.0.1:8051](http://127.0.0.1:8051) (change it with
`--port`). The input folder must be the `CNV` folder or a folder inside it.
Trimmed files are written to a `SOAK_REMOVED` folder next to the `CNV`
folder, for example `HG26193\SOAK_REMOVED`. The app also keeps its review
state there in `review_progress.json`.

The app suggests the rows to keep from the depth profile and plots depth,
temperature, conductivity, salinity, and dissolved oxygen against the scan
number. Set the kept range with the slider or by clicking the plot, then
select **Accept & Save**. The output file has the original header and only the
data rows in the kept range. In the header, `# nvalues` is set to the number of
kept rows and each `# span` line to the minimum and maximum of the kept rows;
other header lines are unchanged.
Rows are removed from the beginning, the end, or both.

The plotted variables are recognized from the CNV column names: depth
(`depSM`), temperature (`t090C`), conductivity (`c0S/m`), salinity
(`sal00`), and dissolved oxygen concentration (`sbeox0ML/L` or
`sbeox0Mg/L`). If a file has no matching column, its plot stays empty. Use
the dropdown above the plots to select any column of the file instead. A
column you select is kept for the next files that have it. The soak
detection uses the column selected for depth; without one, the whole cast is
kept as the suggested range.

To apply a batch file of accepted and problematic casts without opening the
app, add `--apply-batch batch.json`.

## Other tools

These optional tools help with browsing CNV files and checking the results
outside the main workflow.

### Rename file prefixes

Some older cruises use file names that do not follow the expected naming
convention. `rename_prefix.sh` replaces a leading prefix on the files directly
inside one folder (it does not descend into subfolders):

```bash
./rename_prefix.sh --dir ./files --old-prefix oldprefix --new-prefix newprefix
```

All three arguments are required; `--dir=PATH` style is also accepted. Only
files whose names start with the old prefix are renamed, and the rest of each
filename is kept unchanged. The script prints each rename and skips any file
whose new name already exists, so nothing is overwritten. Run it with `--help`
to show the usage.

### CNV file summary

To recursively list each CNV file's variables and number of data rows:

```powershell
python cnv_file_summary.py "D:\path\to\cnv-directory"
```

The tab-separated results include each file's variables, data-row count, and
maximum pressure (`prDM`), printed from shortest to longest data length.

### CNV file viewer

Run the searchable CNV visualization app with:

```powershell
python plot_cnv_files.py "D:\path\to\cnv-directory"
```

Open [http://127.0.0.1:8053](http://127.0.0.1:8053). Files beneath the supplied folder are ordered by
data length, shortest first, in the left sidebar. Select a filename, search the
list, or use **Next file** to cycle through files. Each included variable is
plotted against the zero-based data index in its own vertically stacked plot.
Pressure is shown first with an inverted y-axis; all other y-axes use their
normal direction. `timeS`, `latitude`, `longitude`, and `flag` are omitted.
To switch datasets without restarting the app, choose another folder from the
searchable **First-column folder** list and select **Load folder**. The folder
lists include the directory that contains `plot_cnv_files.py` and the
subfolders beneath it. The command-line folder is the one opened at startup.

To compare matching files side by side, choose a **Second-column folder** and
select **Add / update**. The app finds a file with the same case-insensitive
filename and displays it in a second plot column. Select **Remove** to return
to one column.

### Single-folder profile explorer

`plot_single_folder.py` is a separate version of the profile explorer that
loads CNV files directly from one selected leaf folder. It does not search
below the selected folder.

```powershell
python plot_single_folder.py
```

Open [http://127.0.0.1:8052](http://127.0.0.1:8052). The app does not search for CNV files when it
starts and does not select a folder automatically. Select any folder from the
subfolder tree, including folders nested at arbitrary depth, or enter a custom
folder path. Select **Load folder** to find the CNV files directly inside that
folder.

The custom path field accepts native Windows paths such as
`D:\data\cruise\CNV\02-flt`, including paths copied from Explorer with quotes.
When the app runs under WSL/Linux, a Windows drive path is translated to its
WSL mount automatically (for example, `D:\data` becomes `/mnt/d/data`).
Environment variables and paths relative to the app directory are also
accepted.

The inverted y-axis can be switched between pressure and the original
zero-based data-row index. The original `plot_alignment.py` is unchanged.

### Pump status report app

`app_pump_status.py` shows the same pump status report as the
[Command-line pump report](#command-line-pump-report) in an interactive app.
Run it with:

```powershell
python app_pump_status.py "D:\path\to\search-root"
```

The folder argument is optional and defaults to the directory containing the
app. The app discovers CNV files only beneath this search root. Custom paths
must also be inside it; relative custom paths are resolved from the search
root.

Open [http://127.0.0.1:8054](http://127.0.0.1:8054). Select a discovered CNV folder or enter a custom
path, then select **Analyze folder**. The report separates files whose pump
status contains only zeroes from files containing a value of one. For pump-on
files, the results table shows the first zero-to-one transition index, pressure
at that transition with the file's maximum pressure in parentheses, last
pump-on index, number of pump-on rows, sampling interval, pump-on duration in
seconds, and total row count.

To export short pump-on results, enter a maximum pump-on time in seconds and
select **Write CSV report** after analyzing the folder. The downloaded CSV
contains zero-only files and files whose calculated pump-on duration is at or
below the threshold. Files without a sampling interval cannot be compared and
are excluded.
