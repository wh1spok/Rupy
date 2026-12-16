# Rupy

![description](images/my-image.png)

![Python](https://img.shields.io/badge/python-3.8%2B-blue?logo=python&logoColor=white)
![Ruby](https://img.shields.io/badge/ruby-3.0%2B-red?logo=ruby&logoColor=white)
![Platform](https://img.shields.io/badge/platform-windows-lightgrey?logo=windows)
![License](https://img.shields.io/badge/license-MIT-green)
![Status](https://img.shields.io/badge/status-alpha-orange)


> **⚠️ For lab, CTF, and authorized testing only.**
> Do not run this against any machine you do not own or have written
> permission to test. See [Disclaimer](#disclaimer).

Rupy is a lightweight Remote Code Executor and a Command sender. 
It works by starting an local-hosted HTTP Server in the background which listens for POST Requests with a **Powershell** command sent as attached **JSON**
sent from the controller: **Controller.rb** | The Server will only accept and parse the JSON it has the specific header **"rupy"**. You can change the header to anything you want, but the base header is "rupy". 

Then after it's parsed, the json is listed as a variable called **data**, and executed through subprocess on the client's machine. The output of the command **"stderr"**
is then sent to either a Self Hosted Webhook or as backup - a second forward URL.

# Builder
Rupy also comes with a client builder, just asks the User for certain information.

**1** - Required Header
**2** - Webhook URL
**3** - Backup URL
**4** - Filename

Then, it'll write the file using a preset Template identical to the code of **Rupy.py**


# argparse Calling/CLI Flags

You can call Rupy from your terminal instead of going to the menu and selecting through the menu.

## CLI flags
Rupy.py also works non-interactively:

bash
python Rupy.py --startserver    # start the listener
python Rupy.py --infocheck      # show current config
python Rupy.py --build          # run the client builder
No flag → interactive menu.



# Configuring Rupy.py

required_header   = "rupy"                          # change this
POTENTIAL_WEBHOOK = "WEBHOOK"   # your webhook ( stray from using a discord webhook )
FORWARD_URL       = "https://example.com/endpoint"  # optional backup; leave as-is to disable


# Configuring Controller.rb
SERVER            = "http://127.0.0.1:8080"
AUTH_HEADER_NAME  = "X-Required-Header"
AUTH_HEADER_VALUE = "rupy"        # must equal required_header above


## Requirements

- **Python 3.8+** with `requests` and `colorama`
- **Ruby 3.0+**
- **Windows** (the server shells out to `powershell`)

```bash
pip install requests colorama


