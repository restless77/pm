# Container scripts

`start.ps1` and `stop.ps1` are for Windows PowerShell. `start.sh` and `stop.sh` are for macOS and Linux shells. All run Docker Compose from the repository root regardless of the caller's current directory. Stopping does not delete the future `data/` database directory.