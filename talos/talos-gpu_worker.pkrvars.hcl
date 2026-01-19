# Example variables for building a Talos template on XCP-ng using Packer

# NOTE: This file contained host-specific values and has been sanitized for inclusion in the repository. Do not commit real credentials here; keep them in a local pkrvars file or CI secrets.

# XCP-ng host or pool master to connect to (API and optional SSH)
xcp_host = "example-xcp-host.local"
# Username/password for the XCP host (used by the Packer XenServer builder)
xcp_username = "root"
xcp_password = "" # removed sensitive value; set this in CI or a local pkrvars file

# VM Template
source_template = "Other install media (UEFI + Secure Boot)"

# VM sizing
vm_name        = "tmpl-01-talos_gpu_worker_1.11.3"
vm_description = "Talos 1.11.3 raw image flashed via Alpine Virt"
vm_memory      = 4096
vcpus          = 4
# Disk size is only the temporary virtual disk created before dd; Talos image will overwrite it
# Size must be >= the raw image size
# 20 GiB

disk_size      = 20480
# Let the helper script auto-detect the primary disk (works across UEFI/BIOS and PV/HVM)
install_device = "auto"

# Template SR (Storage Repository) on the XCP host to store the resulting template
sr_name = "example-storage-sr" # sanitized

# A alpine ISO to boot (Alpine Virt)
alpine_iso_url       = "https://dl-cdn.alpinelinux.org/alpine/v3.22/releases/x86_64/alpine-virt-3.22.2-x86_64.iso"
alpine_iso_checksum  = "b6c45d69829b1b0416ada798353805099d57b8bef9093b85a8319fe5373595d5" # sha256

# Source of the Talos raw image
# Option A (local repo path, served by Packer HTTP):
# talos_image_path = "images/talos-worker-1.11.2.raw.zst"
# Option B (direct external URL, e.g., Talos Image Factory):
talos_image_url  = "https://factory.talos.dev/image/6a91a25deb6332092400d32c4364bb5eba96dce8d5642cbb1465c2dc713bdfcc/v1.11.3/metal-amd64-secureboot.raw.zst"

# Attach a network with DHCP so the alpine ISO can fetch the image via HTTP
network_names = [
  "bond0-kub"
]

# Optionally convert the produced VM into a template using xe via SSH to the host
# Requires that SSH is enabled for the root account on the XCP host.
# Converting to template is optional; Secure Boot enabling runs separately over SSH
convert_to_template_via_ssh = true
ssh_to_host_port            = 22
xcp_ssh_private_key_path       = ""  # use password auth if empty

# ISO SR to upload the alpine ISO to (common default: "Local ISO library")
sr_iso_name = "example-iso-sr" # sanitized

# Template Export
format       = "none" # keep VM on host as template
output_directory   = ""     # if exporting, local path to store the exported template.xva
