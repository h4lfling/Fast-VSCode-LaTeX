[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

# PROJECT OUTLINE 
This project provides a simple script to check for and batch install the following tools aimed at a minimal LaTeX development setup on VS Code.

1. Tools Installed
- MiKTeX [version 24.1]
- Microsoft VS Code [always the latest]
- Strawberry Perl [version 5.42]
- `latex-workshop` VS Code extension [always the latest]

# HOW TO USE
Run `.\LaTeXCode.ps1` on a PowerShell window to start.

- To skip installations of already installed programs run: `.\LaTeXCode.ps1 -SkipExisting`

- To force reinstallation of all necessay programs run: `.\LaTeXCode.ps1 -Force`

- If you run into problems using cached installation files do: `.\LaTeXCode.ps1 -Force -ClearCache`
 