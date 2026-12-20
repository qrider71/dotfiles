# dotfiles

Persönliche Shell-Konfiguration (Zsh, Starship, tmux, Git) – primär für VS Code Dev Containers des Agentic AI Lab.

## Nutzung

VS Code User Settings:

```json
"dotfiles.repository": "qrider71/dotfiles",
"dotfiles.installCommand": "install.sh"
```

Beim Erstellen eines Dev Containers wird das Repo nach `~/dotfiles` geklont und `install.sh` ausgeführt.

## Verhalten von `install.sh`

- Idempotent; vorhandene Dateien werden nach `~/.dotfiles-backup/<timestamp>/` verschoben, bevor Symlinks gesetzt werden.
- Git-Einstellungen werden per `include.path` eingebunden, damit eine von VS Code in den Container kopierte `.gitconfig` (Credential Helper) erhalten bleibt.
- Installiert Starship unter Debian per `apt`, wenn passwortloses `sudo` verfügbar ist; sonst Standard-Prompt.
- Maschinenlokale Ergänzungen gehören in `~/.zshrc.local` (nicht versioniert).

Keine Secrets in diesem Repository.

## Secret Scanning

Versionierter Git-Hook `.githooks/pre-commit` (gitleaks 8.30.1, lokal oder via Docker) blockiert Commits mit Secrets. Nach dem Klonen einmalig aktivieren: `git config core.hooksPath .githooks`.
