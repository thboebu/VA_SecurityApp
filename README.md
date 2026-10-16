# SecureCheck – erster WPF-Prototyp

## Voraussetzungen
- Windows 10 oder Windows 11
- .NET 8 SDK
- Visual Studio 2022 mit Workload **.NET-Desktopentwicklung** (empfohlen)

## Öffnen und starten
1. ZIP-Datei entpacken.
2. `SecureCheck.csproj` in Visual Studio öffnen.
3. Falls Visual Studio danach fragt, das .NET 8 SDK installieren.
4. Mit **F5** starten.

Alternativ im Ordner des Projekts in PowerShell:
```powershell
dotnet run
```

## Was diese Version macht
- Zeigt das erste Fenster und die geplanten Sicherheitsbereiche.
- Die Schaltflächen reagieren.
- **Noch keine echten Sicherheitsprüfungen** und keine Änderungen an Windows-Einstellungen. Der Trust Score wird deshalb nicht vorgetäuscht.

## Portable EXE (später)
Wenn das Projekt funktioniert, kann eine eigenständige EXE erstellt werden:
```powershell
dotnet publish -c Release -r win-x64 --self-contained true -p:PublishSingleFile=true
```
Die Ausgabe befindet sich im Ordner `bin\Release\net8.0-windows\win-x64\publish\`.

Hinweis: Bei WPF kann es je nach Publish-Einstellungen zusätzliche Dateien geben. Testet die veröffentlichte Version auf einem zweiten Windows-Gerät.
