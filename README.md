# Audio Studio Pro (C# / WPF)

Convertitore audio con download da YouTube, riscritto in **C# + WPF (.NET 8)**
partendo dall'originale Python/Tkinter. Stessa interfaccia dark con sidebar,
resa nativa, professionale e con installer.

![formats](https://img.shields.io/badge/formati-MP3%20WAV%20FLAC%20OGG%20AAC-2563eb)

## Funzionalità

- Conversione file locali tra **MP3, WAV, FLAC, OGG, AAC** (via ffmpeg)
- Download audio da **YouTube** (via yt-dlp)
- Selettore **qualità** dinamico per formato (bitrate / lossless)
- **Auto-provisioning**: ffmpeg *e* yt-dlp vengono scaricati automaticamente al
  primo avvio in `%LOCALAPPDATA%\AudioStudioPro` (nessun `pip`, nessun admin)
- UI dark con progress bar animata, pulse dot di stato e dialoghi coerenti
- **Annullamento** conversione in corso
- **Cronologia** persistente di tutto ciò che è stato convertito/scaricato
  (`%LOCALAPPDATA%\AudioStudioPro\history.json`), consultabile dal pulsante 🕘
- Finestra che si adatta all'area di lavoro (barra del titolo sempre visibile,
  anche su display ad alto DPI)
- Output in `Musica\AudioStudio_Output`

## Requisiti

- Windows 10 (2004+) / 11, x64
- Per **sviluppare/compilare**: [.NET 8 SDK](https://dotnet.microsoft.com/download/dotnet/8.0)
- Per **generare l'installer**: [Inno Setup 6](https://jrsoftware.org/isdl.php)
- L'app finale è **self-contained**: l'utente NON deve installare .NET.

## Struttura

```
AudioStudioPro/
├─ AudioStudioPro.sln
├─ global.json                 # pin SDK .NET 8
├─ build.ps1                   # publish + installer one-click
├─ installer/installer.iss     # script Inno Setup
└─ src/AudioStudioPro/
   ├─ App.xaml(.cs)            # entrypoint + handler eccezioni globali
   ├─ MainWindow.xaml(.cs)     # UI principale + logica coda/conversione
   ├─ Dialogs.cs               # dialoghi dark (Info/Error/Confirm/Prompt)
   ├─ Themes/Theme.xaml        # palette + stili (pill button, scrollbar…)
   ├─ Controls/                # ShimmerProgressBar, PulseDot
   └─ Services/                # AudioFormats, DependencyManager, ConversionService, QueueItem
```

## Compilare ed eseguire

```powershell
# Avvio in sviluppo
dotnet run --project src/AudioStudioPro/AudioStudioPro.csproj
```

## Generare l'eseguibile + installer

```powershell
powershell -ExecutionPolicy Bypass -File build.ps1
```

Produce:
- `publish/AudioStudioPro.exe` — eseguibile singolo, self-contained
- `dist/AudioStudioPro-Setup-1.0.0.exe` — installer Windows

## Note tecniche / bug corretti rispetto all'originale Python

| # | Bug originale (Python)                                              | Correzione (C#) |
|---|--------------------------------------------------------------------|-----------------|
| 1 | `_add_files`: `insert` fuori dal ciclo → aggiungeva solo l'ultimo file | ogni file viene aggiunto (con dedup) |
| 2 | Download ffmpeg con **verifica TLS disabilitata** (`CERT_NONE`)    | HTTPS standard e validato via `HttpClient` |
| 3 | `root.mainloop()` chiamato **due volte**                            | N/A (ciclo WPF) |
| 4 | yt-dlp richiedeva `pip install` manuale                             | scaricato automaticamente come `yt-dlp.exe` |
| 5 | Nessuna gestione errori per-file / UI bloccata su eccezione         | errori raccolti e mostrati, UI sempre ripristinata |
| 6 | Nessun modo per annullare una conversione                          | pulsante **Annulla** + `CancellationToken` |
| 7 | Progresso YouTube grezzo, nessun progresso reale su file locali     | parsing `time=`/`Duration:` (ffmpeg) e `%` (yt-dlp) |
| 8 | Errori mostrati solo come "codice N"; stderr non letto (rischio deadlock pipe) | cattura stderr + drain di entrambi gli stream → messaggio reale |
| 9 | yt-dlp obsoleto nel PATH → YouTube fallisce ("Please sign in")      | copia **gestita** con priorità + **self-heal**: aggiorna e riprova i falliti |

## Licenza

ffmpeg e yt-dlp sono software di terze parti scaricati a runtime dai rispettivi
progetti ufficiali; valgono le loro licenze.
