# Workshop Setup for Windows Using `uv`

This guide will help you install the correct Python version and create a clean virtual environment for the workshop.

We will use [`uv`](https://github.com/astral-sh/uv), a fast Python installer, package manager, and virtual environment tool.

---

## Required Python Version

For this workshop, we will use:

```text
Python 3.14
```

If your instructor gives you a different version, replace `3.14` in the commands below with that version.

---

# Step 1: Open PowerShell

Open **PowerShell** from the Windows Start Menu.

You do **not** need to open it as Administrator unless your computer blocks the installation.

---

# Step 2: Install `uv`

Copy and paste this command into PowerShell:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

After the installation finishes:

1. Close PowerShell.
2. Open PowerShell again.

Then check that `uv` installed correctly:

```powershell
uv --version
```

You should see a version number, for example:

```text
uv 0.x.x
```

If you see an error saying `uv` is not recognized, see the troubleshooting section at the bottom of this file.

---

# Step 3: Install the Correct Python Version

Install Python 3.14 using `uv`:

```powershell
uv python install 3.14
```

Check that Python 3.14 is available:

```powershell
uv python list
```

You should see a Python `3.14` version listed.

---

# Step 4: Go to the Workshop Project Folder

Use `cd` to move into the workshop folder.

For example, if your workshop folder is in Downloads:

```powershell
cd C:\Users\YourName\Downloads\workshop
```

Replace the path above with the actual location of your workshop files.

Examples:

```powershell
cd C:\Users\YourName\Desktop\workshop
```

or:

```powershell
cd C:\Users\YourName\Documents\workshop
```

To check that you are in the correct folder, run:

```powershell
dir
```

You should see the workshop files listed.

---

# Step 5: Remove Any Old Virtual Environment

If you already have a `.venv` folder from a previous attempt, remove it.

Run this command from inside the workshop folder:

```powershell
Remove-Item -Recurse -Force .venv
```

If you get an error saying the folder does not exist, that is fine. Continue to the next step.

---

# Step 6: Create a New Virtual Environment

Create a new virtual environment using Python 3.14:

```powershell
uv venv --python 3.14
```

This creates a folder named:

```text
.venv
```

inside your workshop project folder.

---

# Step 7: Activate the Virtual Environment

Activate the virtual environment:

```powershell
.\.venv\Scripts\Activate.ps1
```

After activation, your PowerShell prompt should start with:

```text
(.venv)
```

For example:

```text
(.venv) PS C:\Users\YourName\Downloads\workshop>
```

---

# Step 8: Confirm the Python Version

Run:

```powershell
python --version
```

Expected output:

```text
Python 3.14.x
```

For example:

```text
Python 3.14.9
```

If you do not see Python 3.14, stop and ask for help.

---

# Step 9: Install Workshop Dependencies

Your workshop may provide either a `requirements.txt` file or a `pyproject.toml` file.

## Option A: If the project has `requirements.txt`

Run:

```powershell
uv pip install -r requirements.txt
```

## Option B: If the project has `pyproject.toml`

Run:

```powershell
uv sync
```

Your instructor will tell you which option to use.

---

# Step 10: Verify the Setup

Check Python again:

```powershell
python --version
```

Expected output:

```text
Python 3.14.x
```

Check installed packages:

```powershell
uv pip list
```

If the package list appears without errors, your environment is ready.

---

# Quick Setup Commands

If you want the short version, run these commands in PowerShell.

First, install `uv`:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Then close PowerShell and open it again.

Next, run:

```powershell
uv python install 3.14
cd C:\Users\YourName\Downloads\workshop
Remove-Item -Recurse -Force .venv
uv venv --python 3.14
.\.venv\Scripts\Activate.ps1
python --version
```

Then install dependencies using one of these:

```powershell
uv pip install -r requirements.txt
```

or:

```powershell
uv sync
```

---

# Troubleshooting

## Problem: `uv` is not recognized

If you see this error:

```text
uv is not recognized as the name of a cmdlet
```

First, close PowerShell completely and open it again.

Then try:

```powershell
uv --version
```

If it still does not work, reinstall `uv`:

```powershell
powershell -ExecutionPolicy ByPass -c "irm https://astral.sh/uv/install.ps1 | iex"
```

Close and reopen PowerShell again.

---

## Problem: PowerShell says scripts are disabled

If this command fails:

```powershell
.\.venv\Scripts\Activate.ps1
```

and you see an error about scripts being disabled, run:

```powershell
Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser
```

Then try activating the virtual environment again:

```powershell
.\.venv\Scripts\Activate.ps1
```

---

## Problem: `python --version` shows the wrong version

Make sure the virtual environment is activated.

Your prompt should start with:

```text
(.venv)
```

If it does not, run:

```powershell
.\.venv\Scripts\Activate.ps1
```

Then check again:

```powershell
python --version
```

Expected output:

```text
Python 3.14.x
```

---

## Problem: The virtual environment was created with the wrong Python version

Delete the old virtual environment:

```powershell
Remove-Item -Recurse -Force .venv
```

Create it again with Python 3.14:

```powershell
uv venv --python 3.14
```

Activate it:

```powershell
.\.venv\Scripts\Activate.ps1
```

Check the Python version:

```powershell
python --version
```

Expected output:

```text
Python 3.14.x
```

---

## Problem: `requirements.txt` is missing

If this command fails:

```powershell
uv pip install -r requirements.txt
```

check whether the file exists:

```powershell
dir
```

If you do not see `requirements.txt`, ask the instructor whether you should use:

```powershell
uv sync
```

instead.

---

# Final Checklist

Before the workshop starts, make sure:

- [ ] `uv --version` works
- [ ] `uv python install 3.14` completed successfully
- [ ] You are inside the workshop folder
- [ ] A `.venv` folder exists
- [ ] The virtual environment is activated
- [ ] Your prompt starts with `(.venv)`
- [ ] `python --version` shows `Python 3.14.x`
- [ ] Dependencies installed successfully

You are now ready for the workshop.
