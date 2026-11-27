# Linux Server Administration Lab

## Project Overview

A hands-on personal IT project focused on developing practical skills in Linux system administration, virtualization, networking, and automation.

The main objective was to deploy, configure, and administer a Linux server in a local virtual environment, implement user access management, and develop an automated backup solution with data recovery testing.

## Technical Environment

| Component | Configuration |
|---|---|
| Host OS | Ubuntu Desktop 24.04.5 LTS |
| Guest OS | Ubuntu Server 26.04.1 LTS |
| Virtualization | KVM, QEMU |
| Virtualization management | libvirt |
| Management interface | Virt-Manager |
| RAM | 2 GiB |
| Virtual CPUs | 2 |
| Virtual disk | 20 GiB (QCOW2) |
| Filesystem | ext4 |
| Storage management | LVM |
| Network mode | NAT |
| Remote access | OpenSSH |
| Scripting language | Bash |
| Task scheduling | Cron |

## Project Architecture

The Ubuntu Server runs inside a virtual machine hosted on Ubuntu Desktop. The server is connected to a local virtual network and administered remotely through SSH.

The environment includes user accounts with different access privileges, a shared data directory, and an automated backup mechanism.

## 1. Server Installation and Configuration

- Installed and configured the KVM/QEMU virtualization environment.
- Configured libvirt and Virt-Manager.
- Created a virtual machine and installed Ubuntu Server.
- Configured virtual storage using LVM and ext4.
- Configured networking using NAT and DHCP.
- Verified system configuration and network connectivity.
- Performed system and package updates.

### System Verification

The following commands were used to inspect the installed system:

```bash
hostnamectl
ip -br a
df -h
lsblk
groups
systemctl status ssh
```

## 2. Remote Administration via SSH

OpenSSH was installed during the server installation.

A remote connection was established from the host system to the guest server through the local virtual network.

The remote session was verified using:

```bash
whoami
hostname
echo "$SSH_CONNECTION"
```

After establishing the connection, further administrative tasks were performed remotely through the command line.

## 3. User and Permission Management

A group-based access control configuration was implemented to separate administrative privileges from standard user privileges.

### User Accounts and Groups

| Account / Group | Purpose |
|---|---|
| adminlab | Administrator with sudo privileges |
| userlab | Standard user |
| labgroup | Shared access group |

The standard user and shared group were created using:

```bash
sudo adduser userlab
sudo groupadd labgroup
```

Both users were added to the shared group:

```bash
sudo usermod -aG labgroup adminlab
sudo usermod -aG labgroup userlab
```

### Shared Directory Configuration

A shared directory was created for project data:

```bash
sudo mkdir -p /srv/labdata
sudo chown root:labgroup /srv/labdata
sudo chmod 2770 /srv/labdata
```

Permission configuration:

| Category | Permissions |
|---|---|
| Owner | Read, write, execute |
| Group | Read, write, execute |
| Others | No access |
| SetGID | Enabled |

The SetGID bit ensures that newly created files inherit the group ownership of the parent directory.

### Access Control Testing

The configuration was tested using authorized and unauthorized users.

```bash
id adminlab
id userlab
getent group labgroup
ls -ld /srv/labdata
```

File creation by an authorized user:

```bash
sudo -u userlab touch /srv/labdata/test.txt
```

Access attempt by an unauthorized user:

```bash
sudo -u nobody ls /srv/labdata
```

Expected result:

```text
Permission denied
```

The tests confirmed that authorized users could access the shared directory, while unauthorized users were denied access.

## 4. Automated Backup Solution

A Bash script was created to automate the backup of the shared data directory.

### Backup Configuration

| Parameter | Value |
|---|---|
| Source directory | `/srv/labdata/` |
| Backup directory | `/var/backups/labdata/` |
| Script location | `/usr/local/sbin/backup.sh` |
| Log file | `/var/log/lab-backup.log` |
| Archive format | TAR.GZ |
| Scheduler | Cron |

### Script Features

- Automated creation of compressed backup archives.
- Timestamp-based archive naming.
- Source directory validation.
- Archive readability verification.
- Logging of backup operations.
- Error handling and removal of failed archives.
- Restricted permissions for backup files.

The backup script is available in [scripts/backup.sh](scripts/backup.sh).

### Manual Backup Test

Before implementing automation, the backup mechanism was tested manually:

```bash
sudo tar -czf /var/backups/labdata/manual-backup.tar.gz \
    -C /srv labdata
```

The archive contents were inspected using:

```bash
sudo tar -tzf /var/backups/labdata/manual-backup.tar.gz
```

### Script Validation

The Bash script was checked for syntax errors:

```bash
sudo bash -n /usr/local/sbin/backup.sh
```

The script was assigned restrictive ownership and permissions:

```bash
sudo chown root:root /usr/local/sbin/backup.sh
sudo chmod 750 /usr/local/sbin/backup.sh
```

The script was executed manually before configuring automatic execution.

## 5. Backup Scheduling

Automatic backup execution was configured using the root user's crontab.

```bash
sudo crontab -e
```

Daily backup schedule:

```cron
0 2 * * * /usr/local/sbin/backup.sh
```

The backup script is scheduled to run every day at 02:00 according to the server's system time.

Automatic execution was tested using a temporary one-minute interval.

Backup operations were verified by inspecting the generated archives and log entries.

```bash
sudo ls -lh /var/backups/labdata/
sudo tail -n 10 /var/log/lab-backup.log
```

## 6. Data Recovery and Integrity Verification

A recovery test was performed to verify that the backup solution could restore deleted data.

### Test Procedure

1. Created a test file containing sample data.
2. Calculated the original SHA-256 checksum.
3. Created a backup archive.
4. Deleted the test file.
5. Restored the file from the backup archive.
6. Calculated the SHA-256 checksum of the restored file.
7. Compared both checksums.

Checksum verification:

```bash
sha256sum /srv/labdata/report.txt
```

File restoration:

```bash
sudo tar -xzf /var/backups/labdata/BACKUP_FILENAME.tar.gz \
    -C /srv labdata/report.txt
```

### Result

The SHA-256 checksums of the original and restored files matched.

The test confirmed that the file content was successfully recovered without modification.

## 7. Troubleshooting

### Issue 1: Ubuntu 26.04 Missing from Virt-Manager

**Problem:** Ubuntu 26.04 was not available in the operating system selection list.

**Possible cause:** The installed operating system metadata database did not yet include Ubuntu 26.04.

**Solution:** Selected the Ubuntu 24.04 hardware profile while using the Ubuntu Server 26.04 installation ISO.

**Result:** Ubuntu Server 26.04 was installed successfully.

### Issue 2: Permission Denied After Group Membership Change

**Problem:** The administrator could not access the shared directory despite being added to the labgroup group.

```text
Permission denied
```

**Cause:** The existing SSH session had not inherited the updated supplementary group membership.

**Solution:** Terminated the existing SSH session and established a new connection.

**Result:** The updated group membership became effective, and access to the shared directory was restored.

## 8. Current Limitations

This project was implemented as a local learning environment rather than a production-ready server.

- Backups are stored on the same virtual disk as the original data.
- A complete virtual disk failure would result in the loss of both original data and backups.
- Cron jobs require the virtual machine to be running at the scheduled time.
- Old backup archives are not automatically removed.
- Automated failure notifications are not implemented.
- SSH security hardening has not yet been completed.

## 9. Future Improvements

- SSH key-based authentication.
- Disabling SSH password authentication.
- Firewall configuration using UFW.
- External or off-site backup storage.
- Automated backup retention policy.
- Disk space monitoring.
- Log rotation.
- Automated error notifications.
- System monitoring.
