packer {
  required_version = " >= 1.9.0"
  required_plugins {
    xenserver = {
      version = " >= 0.8.1"
      source  = "github.com/vatesfr/xenserver"
    }
  }
}

locals {
  talos_image_url   = var.talos_image_url != "" ? var.talos_image_url : "http://{{ .HTTPIP }}:{{ .HTTPPort }}/${var.talos_image_path}"
  shell_enter       = "<enter>"
}

source "xenserver-iso" "talos" {
  remote_host     = var.xcp_host
  remote_ssh_port = var.remote_ssh_port
  remote_username = var.xcp_username
  remote_password = var.xcp_password

  vm_name        = var.vm_name
  vm_description = var.vm_description

  vcpus_max       = var.vcpus
  vcpus_atstartup = var.vcpus
  vm_memory       = var.vm_memory

  disk_size = var.disk_size

  # Use the generic Other install media template
  clone_template = var.source_template
  # Boot firmware: bios or uefi
  firmware       = var.firmware

  # Boot a small alpine ISO then run commands to dd the Talos image
  iso_url       = var.alpine_iso_url
  iso_checksum  = var.alpine_iso_checksum

  network_names = var.network_names

  # Optional SR selection
  sr_name     = var.sr_name
  sr_iso_name = var.sr_iso_name

  boot_wait = "15s"
  # Prefer guest tools for IP discovery to complete this step as soon as xe-guest-utilities starts
  ip_getter = "tools"
  

  # After Alpine boots to a root shell, bring up DHCP, fetch our script, execute it.
  boot_command = [
    "<enter><wait10>",
    "root<enter><wait5>",

    # Bring up networking (so the daemon can publish the IP)
    "ip link set eth0 up && (udhcpc -i eth0 -n -q -t 5 || dhcpcd -4 -t 10 eth0 || dhclient -v eth0)<enter>",

  # Ensure 'main' + 'community' are enabled for the running Alpine version
  "V=$(cut -d. -f1-2 /etc/alpine-release); ",
  "printf 'http://dl-cdn.alpinelinux.org/alpine/v%s/main\\nhttp://dl-cdn.alpinelinux.org/alpine/v%s/community\\n' \"$V\" \"$V\" > /etc/apk/repositories; ",
    "apk update<enter>",

  # Install tools needed
  "apk add --no-cache zstd xe-guest-utilities<enter>",

  # (Guests tools not required; skipping xe-guest-utilities to avoid repo/package dependency)

    # (Optional) sanity check xenstore presence (non-fatal)
    "xenstore-read name >/dev/null 2>&1 || true<enter>",

  # Stream, decompress, write; flush and power off
  "wget -qO- \"${local.talos_image_url}\" | zstd -d -c | dd of=/dev/xvda bs=4M conv=fsync && sync<enter>",

  # Start Guest Daemon
  "rc-service xe-guest-utilities start<enter>",

  # Power off the VM
  "poweroff -f<enter>"
  ]

  # We don’t use SSH to the guest; disable communicator and detect completion by VM shutdown.
  communicator = "none"
  # Some versions of the xenserver-iso builder still require ssh_username to be set at validate-time
  # even when not used (completion is detected via VM shutdown). Set a benign default.
  ssh_username = "root"

  # Don’t export an artifact; keep the VM on the host so we can template it
  format  = var.format
  output_directory = var.output_directory
  keep_vm = "always"

  # Increase install timeout to allow image write
  install_timeout = "120m"
}

build {
  sources = ["source.xenserver-iso.talos"]

  // Local post-shutdown step: via XAPI Python, force HVM/UEFI boot (order "dc") and enable Secure Boot (qemu-upstream-uefi) on the created VM.
  // Runs on the Packer host (communicator=none); needs HTTPS access to XCP-ng/XenServer and valid credentials.
  # Run locally on the Packer host after the VM shuts down
  provisioner "shell-local" {
    # run even if the guest communicator is "none"
    inline = [
      "python3 - <<'PY'\nimport ssl, xmlrpc.client\nhost='${var.xcp_host}'; user='${var.xcp_username}'; pw='${var.xcp_password}'; vmname='${var.vm_name}'\nctx=ssl._create_unverified_context()\nsrv=xmlrpc.client.ServerProxy(f'https://{host}/', context=ctx)\ns = srv.session.login_with_password(user, pw)['Value']\n# find the VM Packer just created\nvms = srv.VM.get_by_name_label(s, vmname)['Value']\nassert vms, f'VM {vmname} not found'\nvm = vms[0]\n# force HVM + UEFI boot order (disk then cd, no PXE)\nsrv.VM.set_domain_type(s, vm, 'hvm')\nsrv.VM.set_HVM_boot_params(s, vm, {'firmware':'uefi','order':'dc'})\n# enable Secure Boot on upstream OVMF (this is the key bit Packer drops)\nplat = srv.VM.get_platform(s, vm)['Value']\nplat.update({'device-model':'qemu-upstream-uefi','secureboot':'true'})\nsrv.VM.set_platform(s, vm, plat)\nsrv.session.logout(s)\nprint('OK: UEFI + Secure Boot asserted via XAPI')\nPY"
    ]
  }
}
