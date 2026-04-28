
![Static Badge](https://img.shields.io/badge/PowerShell-5.1.26100.8115-blue) ![Static Badge](https://img.shields.io/badge/Batch_file-orange) ![Static Badge](https://img.shields.io/badge/OpenSSH-5.1.26100.8115-yellow) ![Static Badge](https://img.shields.io/badge/github-Event_Viewer_Analysis-blue?logo=github)


# Overview

A structured tutorial to brute forcing and log analysis using Hydra (Kali) and Windows Event Viewer.
![](./images/Remote_Access_Simulation_2.svg)

# Scenario
*A user in a company wants to remotely access their computer from a different location. The user decides to find a café and work there. The user is unaware of a malicious actor presented in the same local network. After a while, the user felt suspicious of activities on their computer and decides to check the log through Event Viewer...*

# Requirements

To minimize security risks, we recommend performing this test on a virtual machine.
- Kali Linux
- Windows 11 Pro
- VMWare or VirtualBox

# HoneyPot Setup

Download the `.iso` file from Microsoft (https://www.microsoft.com/en-us/software-download/windows11)

Next, Install the Windows 11 virtual Machine into your VMware or Virtualbox.

## Windows Setup 
In your new Windows, create a Local account as follows:

1. Name: `admin`  (or any preferred name)
2. Password: `admin1234` (*Note: this will be your SSH password*)

## Network Management
| Virtual Machine | Username | IP Address               | Subnet mask   |
| --------------- | -------- | ------------------------ | ------------- |
| Windows 11        | **admin**    | **192.168.134.129** or (any) | 255.255.255.0 |
| Kali Linux      | (any)    | **192.168.134.128** or (any) | 255.255.255.0 |

> Ensures both VMs are using '**NAT**' or '**Host Only**' for this to work.
>

## Enabling SSH inside Windows
Windows has native service called **OpenSSH**. We can turn this virtual machine into a server using **OpenSSH Server**. To install, simply go `Settings` --> `System` --> `Optional Features` --> `View Features`.  Search for 'OpenSSH Server' and install.

### Using OpenSSH
#### Starting OpenSSH Server

Open your windows PowerShell --> **Run as administrator**. Next, enter **cmd** or **PowerShell** and run this command:

```shell
Start-Service sshd
```

This command will allow the VM to act as server, allowing for remote access through the terminal.

#### Automatic Server Startup (Optional)
The server will start automatically during the Windows startup.

```shell
Set-Service -Name sshd -StartupType 'Automatic'
```

### Allow SSH port
By default, windows firewall turns this port off (port 22) for more security. However, we will turn port 22 on for some testing.

In PowerShell, use this commands to tell the firewall to allow port 22 for testing:
```shell
New-NetFirewallRule -Name sshd -DisplayName 'Allow SSH' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22
```

---

Before you attempt to brute force, Windows only allow for 10 login attempts before it lockouts your account. You'll have to wait at least 10 mins before trying again. To remove this issue, run `Win + R` --> `secpol.msc`

![](/images/Pasted_image_20260413120247.png)

Set the lockout threshold to '**0 invalid logon attempts**'

![](/images/Pasted_image_20260413120505.png)

Next, go to **Aduit Policy**, Change some of the Audit policy to '**Success, Failure**'. This will be useful for analysis.

![](/images/Pasted_image_20260413120946.png)

# Creating a Decoy File

Hackers like to explore things around. We will place a decoy file full of fake credentials to make it seem real. (*The file will also be audited as the event ID **4663**, whenever it's read, write and executed.*)

### Create a file type
Create a decoy file with name: `credentials.txt`, `keys.xlsx` etc. Next, add content such as login credentials and keys to pretend it's legitimate.

### Audit the file
Once your `credentials.txt` or `keys.xlsx` has been created, right click on the file and select "**Properties**". In the properties tab, select **Security** --> **Advanced** --> **Add**.

![](/images/Pasted_image_20260414141932.png)

![](/images/Pasted_image_20260414142204.png)

Next, click on '**Select a principal**'. A window pop-up should appear then type in '**Everyone**' underneath the '**Enter the object name to select**' section.

![](/images/Pasted_image_20260414142435.png)

Finally, enable these **3 basic permissions**.

![](/images/Pasted_image_20260414142514.png)

Anytime the hacker access, write or execute the file in through cmd or PowerShell, Window's Event Viewer will label it as ID 4663 (object access).
(*Note: You must set the audit policy for object access to success and failure or for this to work.*)


# 2. Penetration Testing


### Ports Scanning with Nmap
Port scanning is a powerful method for
 
The intruder is connected to the same network as his vitcim admin PC. Then, he will attempt to login remotely. He's searching for any doors or potential Open ports to get it. He turns on Kali Linux and start scanning his victim's device.

```shell
nmap -p 22 <ip_address>
```

Example usage: `nmap -p 22 192.168.1.10`

### Brute forcing using Hydra
Hydra is a brute forcing tool used for testing passwords.


In Kali, create a text file list full of random passwords and name it `password_list.txt` (make sure to add the real password "admin1234" as well)


He begins the process using this command:

```shell
hydra -l user -P /usr/share/wordlists/rockyou.txt <Windows_IP> ssh
```

**Note**: (Don't use lower "-p" or hydra might take the whole dir as a string instead)

### Copying files

Copying file into your local directory using this command:
```shell
scp admin@192.16.X.X:"C:/Users/../file" /home/.../..
```
# 3. Log Analysis

After a successful login, a log will be written directly into the Windows Event Viewer. The table below shows the different types of **Event IDs** that could show in the log file.

| **Event ID** | **Meaning**            | **What the "Hacker" did**                           |
| ------------ | ---------------------- | --------------------------------------------------- |
| **4625**     | Logon Failure          | The Brute Force phase (Hydra is running).           |
| **4624**     | Logon Success          | The "Break-in" (Hydra found the password).          |
| **4688**     | Process Created        | They ran a command (e.g., `whoami` or `dir`).       |
| **4663**     | Object Access          | They opened or copied your "Honey-file."            |
| **4698**     | Scheduled Task Created | They are trying to stay in the system (Persistence) |

#### What to study in the Honeypot:

- **Enumeration:** Did they immediately type `whoami`, `net user`, or `dir`?
- **Persistence:** Did they try to create a new user or modify the registry?
- **Lateral Movement:** Did they try to ping other machines in your VMware network (like your Kali box) to see if anything else is open?

# Contributors
<img src="https://avatars.githubusercontent.com/u/192026930?v=4" alt="Alt text" width="50"/> <img src="https://avatars.githubusercontent.com/u/196742361?v=4" alt="Alt text" width="50"/> <img src="https://avatars.githubusercontent.com/u/192773343?v=4" alt="Alt text" width="50"/>
