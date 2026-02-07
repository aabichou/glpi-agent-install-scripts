# GLPI Agent Installation Scripts

[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

Simple, automated installation scripts for deploying
[GLPI Agent](https://github.com/glpi-project/glpi-agent) on Windows and macOS
systems. These scripts make it easy to install and configure GLPI Agent with
support for custom GLPI server URLs and version selection.

## About

GLPI Agent is an inventory and monitoring agent that collects hardware and
software information from computers and sends it to a GLPI server or any other
compatible asset management solution. These scripts simplify the installation
and configuration process across different operating systems and architectures.

## Usage

All scripts accept optional parameters for server URL and version:

### Mac (ARM)

```bash
# With defaults (server and version 1.16)
./glpi-mac.sh

# With custom server URL
./glpi-mac.sh https://glpi.example.com/

# With custom server URL and version
./glpi-mac.sh https://glpi.example.com/ 1.15
./glpi-mac.sh https://192.168.1.100/glpi/ 1.17

# With default server but custom version
./glpi-mac.sh '' 1.17

# Show help
./glpi-mac.sh --help
```

### Mac (Intel)

```bash
# With defaults
./glpi-mac-intel.sh

# With custom server URL and version
./glpi-mac-intel.sh https://glpi.example.com/ 1.15
./glpi-mac-intel.sh https://192.168.1.100/glpi/ 1.17

# With default server but custom version
./glpi-mac-intel.sh '' 1.17

# Show help
./glpi-mac-intel.sh --help
```

### Windows

```batch
REM With defaults
glpi-windows.bat

REM With custom server URL and version
glpi-windows.bat https://glpi.example.com/ 1.15
glpi-windows.bat https://192.168.1.100/glpi/ 1.17

REM With default server but custom version
glpi-windows.bat "" 1.17

REM Show help
glpi-windows.bat --help
```

## One Liners !!

For convenient remote deployment, you can use these one-liners:

### Mac ARM

```bash
# Default server and version
curl -s https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-mac.sh | sudo bash

# Custom server only
curl -s https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-mac.sh -o /tmp/glpi-install.sh && sudo bash /tmp/glpi-install.sh https://your-glpi-server.com/ && rm /tmp/glpi-install.sh

# Custom server and version
curl -s https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-mac.sh -o /tmp/glpi-install.sh && sudo bash /tmp/glpi-install.sh https://your-glpi-server.com/ 1.15 && rm /tmp/glpi-install.sh

# Default server, custom version
curl -s https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-mac.sh -o /tmp/glpi-install.sh && sudo bash /tmp/glpi-install.sh '' 1.17 && rm /tmp/glpi-install.sh
```

### Mac Intel

```bash
# Default server and version
curl -s https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-mac-intel.sh | sudo bash

# Custom server and version
curl -s https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-mac-intel.sh -o /tmp/glpi-install.sh && sudo bash /tmp/glpi-install.sh https://your-glpi-server.com/ 1.15 && rm /tmp/glpi-install.sh
```

### Windows

```powershell
# Default server and version
powershell -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-windows.bat' -OutFile '$env:TEMP\setup.bat'; Start-Process '$env:TEMP\setup.bat' -Wait; Remove-Item '$env:TEMP\setup.bat'"

# Custom server and version
powershell -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-windows.bat' -OutFile '$env:TEMP\setup.bat'; Start-Process '$env:TEMP\setup.bat' -ArgumentList 'https://your-glpi-server.com/','1.15' -Wait; Remove-Item '$env:TEMP\setup.bat'"

# Default server, custom version  
powershell -Command "Invoke-WebRequest -Uri 'https://raw.githubusercontent.com/aabichou/glpi-agent-install-scripts/main/glpi-windows.bat' -OutFile '$env:TEMP\setup.bat'; Start-Process '$env:TEMP\setup.bat' -ArgumentList '','1.17' -Wait; Remove-Item '$env:TEMP\setup.bat'"
```

## Contributing

Contributions are welcome! Here's how you can help:

- 🐛 Report bugs and issues
- 💡 Suggest new features or improvements
- 📝 Improve documentation
- 🔧 Submit pull requests

### How to Contribute

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

Please ensure your code follows the existing style and includes appropriate
comments.

## Support

If you encounter any issues or have questions:

- Open an issue on
  [GitHub](https://github.com/aabichou/glpi-agent-install-scripts/issues)
- Check existing issues to see if your question has been answered
- Provide detailed information about your environment and the problem

## License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file
for details.

## Acknowledgments

- [GLPI Project](https://glpi-project.org/) for the excellent asset management
  solution
- [GLPI Agent](https://github.com/glpi-project/glpi-agent) developers for the
  inventory agent
- All contributors who help improve these scripts

## Disclaimer

These scripts are provided as-is, without warranty of any kind. Always test in a
non-production environment before deploying to production systems.
