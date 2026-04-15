
**Requirements**: 
- Kali Linux
- Windows 11
- VMWare or VirtualBox

# HoneyPot Setup

1. Download the `.iso` file from Microsoft
	(https://www.microsoft.com/en-us/software-download/windows11)
2. Install the Windows 11 virtual Machine into your VMware or Virtualbox 
3. Setup a Local account as follows:
	1. Name: "`admin`"  (or any preferred name)
	2. Password "`admin1234`" (*Note: this will be your SSH password*)

### Network Management
Ensures both VMs are using '**NAT**' or '**Host Only**' for this to work.

### Enabling SSH inside Windows

We know SSH works in port 22.

Windows does not host SSH in default. However, we can turn this virtual machine into a server using 'OpenSSH Server'. To install, simply go `Settings` --> `System` --> `Optional Features` --> `View Features`.  Search for 'OpenSSH Server' and install.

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

Output:

```
Name                          : sshd                                                                                    DisplayName                   : Allow SSH                                                                               Description                   :                                                                                         DisplayGroup                  :                                                                                         Group                         :                                                                                         Enabled                       : True                                                                                    Profile                       : Any                                                                                     Platform                      : {}                                                                                      Direction                     : Inbound                                                                                 Action                        : Allow                                                                                   EdgeTraversalPolicy           : Block                                                                                   LooseSourceMapping            : False                                                                                   LocalOnlyMapping              : False                                                                                   Owner                         :                                                                                         PrimaryStatus                 : OK                                                                                      Status                        : The rule was parsed successfully from the store. (65536)                                EnforcementStatus             : NotApplicable                                                                           PolicyStoreSource             : PersistentStore                                                                         PolicyStoreSourceType         : Local                                                                                   RemoteDynamicKeywordAddresses : {}                                                                                      PolicyAppId                   :                                                                                         PackageFamilyName             :
```

---

### Log Analysis

After a successful login, a log will be written directly into the Windows Event Viewer. The table below shows the different types of **Event IDs** that could show in the log file.

| **Event ID** | **Meaning**            | **What the "Hacker" did**                           |
| ------------ | ---------------------- | --------------------------------------------------- |
| **4625**     | Logon Failure          | The Brute Force phase (Hydra is running).           |
| **4624**     | Logon Success          | The "Break-in" (Hydra found the password).          |
| **4688**     | Process Created        | They ran a command (e.g., `whoami` or `dir`).       |
| **4663**     | Object Access          | They opened or copied your "Honey-file."            |
| **4698**     | Scheduled Task Created | They are trying to stay in the system (Persistence) |
before brute forcing, Windows only allow for 10 login attempts before it lockouts the account. After this lockout, you will have to wait at least 10 mins before trying again. We will turn this using:

![[Pasted image 20260413120247.png|697]]

Set the lockout threshold to "**0 invalid logon attempts**"
![[Pasted image 20260413120505.png|697]]

Change some of the Audit policy to success and failure.

![[Pasted image 20260413120946.png]]

# Creating a Decoy File
Hackers like to explore things around, so we will place a decoy file full of fake credentials to attract them. The file will also be audited as the event ID 4663, whenever it's read, write and executed.
#### Create a file type
Create a decoy file example: `credentials.txt`, `keys.xlsx` etc. Next, add content to the file such login credentials and keys to make it seem like a legit file.

#### Audit the file
Once your `credentials.txt` or `keys.xlsx` has been created, right click on the file and select "**Properties**". In the properties tab, select **Security** --> **Advanced** --> **Add**.

![[Pasted image 20260414141932.png|697]]

![[Pasted image 20260414142204.png]]

Next, click on '**Select a principal**'. A window pop-up should appear then type in '**Everyone**' underneath the '**Enter the object name to select**' section.

![[Pasted image 20260414142435.png]]

Finally, enable these **3 basic permissions**.

![](Pasted_image_20260414142514.png)

Anytime the hacker access, write or execute the file in through cmd or PowerShell, Window's Event Viewer will label it as ID 4663 (object access).
(*Note: You must set the audit policy for object access to success and failure or for this to work.*)
## What to study in the Honeypot:

- **Enumeration:** Did they immediately type `whoami`, `net user`, or `dir`?
- **Persistence:** Did they try to create a new user or modify the registry?
- **Lateral Movement:** Did they try to ping other machines in your VMware network (like your Kali box) to see if anything else is open?

---
# Penetration Testing

There will be 3 steps achieve this break in.
#### Scanning Port with Nmap
Let's say, the hacker has connected to the same network and has identified his victim's admin PC. Then, he will attempt to login remotely. He's searching for any doors or potential Open ports to get it. He turns on Kali Linux and start scanning his victim's device.

```shell
nmap -p 22 admin@(ip_address)
```

Example usage: `nmap -p 22 admin@192.168.1.10`

#### Brute forcing using Hydra
Hydra is a brute forcing tool used for testing passwords.


In kali Create a text file list full of random passwords and name it `password_list.txt`


He begins the process using this command:

```shell
hydra -l user -P /usr/share/wordlists/rockyou.txt <Windows_IP> ssh
```

Note: (Don't use lower "-p" or hydra might take the whole dir as a string instead)

#### Copying files
```shell
scp admin@192.16.X.X:"C:/Users/../file" /home/.../..
```

---
<img src="image.png" alt="Alt text" width="100"/> <img src="Wireshark_logo.png" alt="Alt text" width="70"/> <img src="Wireshark_logo.png" alt="Alt text" width="70"/>

We are using Kali linux and Windows for this analysis!

# Contributors
<img src="https://avatars.githubusercontent.com/u/192026930?v=4" alt="Alt text" width="50"/>
<img src="https://avatars.githubusercontent.com/u/196742361?v=4" alt="Alt text" width="50"/>
<img src="https://avatars.githubusercontent.com/u/192773343?v=4" alt="Alt text" width="50"/>