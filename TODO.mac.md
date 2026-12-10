One of the first things I change on a new MacBook is making sudo work with Touch ID.

Commands:
sudo cp /etc/pam.d/sudo_local.template /etc/pam.d/sudo_local
sudo nano /etc/pam.d/sudo_local

Uncomment this line:
auth sufficient pam_tid.so

Then save it, open a fresh Terminal window, and run a sudo command.
Just do not freestyle PAM files unless you know what you are changing.

Source: instagram
