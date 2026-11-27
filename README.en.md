<p align="center"><img src="docs/icon.png" width="96" alt="Actualizar Impresoras de RED"></p>

<h1 align="center">Actualizar Impresoras de RED</h1>

<h2 align="center"><a href="https://github.com/matcarfer/actualizar-impresoras-de-red/releases/download/v2.5/Actualizar_Impresoras_v2.5.zip">⬇ Download v2.5 (ZIP)</a></h2>

<p align="center">
  <a href="README.md">Español</a> · <b>English</b><br><br>
  <a href="https://cafecito.app/matcarfer">☕ Cafecito</a> · <a href="https://www.matecito.co/matcarfer">🧉 Matecito</a> · <a href="https://link.mercadopago.com.ar/matcarfer">💙 Mercado Pago</a> · <a href="https://ko-fi.com/matcarfer">☕ Ko-fi</a> · <a href="https://www.patreon.com/matcarfer">❤ Patreon</a> · <a href="https://github.com/sponsors/matcarfer">💖 GitHub Sponsors</a>
</p>

<p align="center">
Reinstalls a PC's network printers from scratch: restarts the print spooler, finds the printers on its subnet, removes the old ones and installs each one with the driver the PC already has.<br>
<b>Compatible with Windows 10 to 11 (PowerShell 5.1). Interface in Spanish.</b>
</p>

<p align="center">
  <img src="docs/captura.png" width="90%" alt="Actualizar Impresoras de RED">
</p>

**How to use:** unzip it into a folder and double-click `Actualizar_Impresoras_v2.5.bat`. It asks for administrator rights by itself. At the end it shows a traffic light (**GREEN / YELLOW / RED**), lets you pick the default printer with the arrow keys and open the print panels.

> ⚠️ **Try it on a test PC first.** It removes network printers and their ports before reinstalling them. Provided as is: the author **takes no responsibility for anything**.

**Brands:** HP, Ricoh, Samsung, Lexmark, OKI and Xerox. **Does not touch** USB printers, PDF printers or drivers. **Does not download drivers:** they must already be installed.

<details><summary>What it does, step by step</summary>

| Step | Action |
|---|---|
| 0 | Checks administrator rights and records the current default printer. |
| 1 | Restarts the print spooler and clears stuck jobs. |
| 2 | Detects the PC's main network and subnet (plus additional subnets, if configured). |
| 3 | Parallel ping and SNMP (brand, model, serial, name). Confirms each device **is a printer** (SNMP or ports 9100/631/515): a switch or PC of the same brand is never installed. |
| 4 | Finds the newest **already installed** driver for each brand and shows the device table. |
| 5 | **Only if there is something to install**, removes network printers, connections, TCP/IP and WSD ports, and ghost icons. |
| 6 | Installs each printer on a new TCP/IP port. Name: serial > network name > `IMP_<ip>`. |
| End | Traffic light, CSV inventory, menu to pick the default printer (marks the previous one) and menu to open **Print Management** and/or **Printers & scanners**. |

</details>

<details><summary>Network setup (optional)</summary>

Not needed. It scans the PC's subnet (first 3 numbers of its IP) on hosts `.180` to `.199`. Example: PC `192.168.1.57` → `192.168.1.180` to `192.168.1.199`.

To change it, copy `config.local.ejemplo.ps1` as **`config.local.ps1`** in the same folder and edit:

```powershell
$HostsAEscanear      = @(180..199) + @(230, 231)   # last number of the IPs
$SubredesAdicionales = @('10.20.30')               # other subnets (optional)
```

Every option is explained in the **CONFIGURACION** section of the script.

</details>

<details><summary>Requirements, console and generated files</summary>

- Windows 10 to 11 with **Windows PowerShell 5.1** and administrator rights.
- Drivers for each brand **already installed**.
- Printers with SNMP v1 (community `public`).
- The `.bat` and the `.ps1` must be **the same version**.

From an administrator console:

```powershell
powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1
powershell -NoProfile -ExecutionPolicy Bypass -File .\Script_v2.5.ps1 -SinInventario   # no CSV
Get-Help .\Script_v2.5.ps1 -Full                                                       # full help
```

| File | Content |
|---|---|
| `ScanAndInstall_Log_YYYY-MM-DD_HH-MM-SS.txt` | Full diagnostic log. The first line is the result. |
| `Inventario_Impresoras_YYYY-MM-DD_HH-MM-SS.csv` | Detected devices (`;` separator). Disabled with `-SinInventario`. |

| Exit code | Light | Meaning |
|---|---|---|
| 0 | GREEN | All printers were installed. |
| 1 | YELLOW | Some were not installed, or nothing was installable (then nothing is removed). |
| 2 | RED | No admin rights, the spooler does not start or the PC has no network. |

</details>

<details><summary>Known limitations</summary>

- If rights are elevated with **another** administrator account, the user connections and default printer touched are that account's.
- With several drivers of one brand it uses the highest version in the name (`(vX.Y.Z)`); if none has a version, the first one.
- A device without SNMP is identified by its MAC (same subnet only) and must have a print port open.

</details>

<details><summary>If Windows or the antivirus warns</summary>

The `.bat` and the `.ps1` are not signed. They are plain text: you can open them and read everything they do before running them.

</details>

**Open source**, made with AI assistance (Claude, by Anthropic) under the author's direction, testing and review. Changes: [CHANGELOG.md](CHANGELOG.md) (Spanish).

<p align="center">
  <a href="https://github.com/matcarfer/biblioteca/blob/main/README.en.md">📚 Software library</a>
</p>

---

<sub>By <b>Matías Ferrero</b> (<a href="https://github.com/matcarfer">matcarfer</a>). Free software: <a href="LICENSE.en">GPL-3.0-or-later</a> (<a href="LICENSE">Spanish summary</a>). Provided as is, without warranty; use at your own risk. Donations are voluntary.</sub>
