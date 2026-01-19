// Centralized variable defaults and descriptions for the Talos XCP-ng Packer build

variable "xcp_host" {
	type        = string
	description = "XCP-ng host or pool master IP or hostname"
}

variable "xcp_username" {
	type        = string
	description = "XCP-ng username (usually root)"
	default     = "root"
}

variable "xcp_password" {
	type        = string
	description = "XCP-ng password"
	sensitive   = true
}

variable "vm_name" {
	type        = string
	description = "Name for the temporary VM/template"
	default     = "talos-template"
}

variable "vm_description" {
	type        = string
	description = "Description placed on the VM/template"
	default     = "Talos Linux image written via Alpine"
}

variable "vm_memory" {
	type        = number
	description = "Memory (MB)"
	default     = 2048
}

variable "vcpus" {
	type        = number
	description = "vCPU count"
	default     = 2
}

variable "disk_size" {
	type        = number
	description = "Disk size (MB) for the VM during build (Talos image will overwrite)"
	default     = 16384
}

variable "firmware" {
	type        = string
	description = "Boot firmware for the VM: 'bios' or 'uefi'"
	default     = "uefi"
}

variable "enable_secure_boot" {
	type        = bool
	description = "Enable UEFI Secure Boot on the created VM using 'xe' over SSH after the build"
	default     = true
}

variable "install_device" {
	type        = string
	description = "Block device to write Talos raw image to (inside Alpine). Set to a path like /dev/xvda or use 'auto' to auto-detect the primary disk."
	default     = "auto"
}

# Provide a Alpine (or similar) ISO and its sha256 checksum.
variable "alpine_iso_url" {
	type        = string
	description = "URL to Alpine ISO (or other small Linux live ISO)"
}

variable "alpine_iso_checksum" {
	type        = string
	description = "Alpine ISO checksum; can be plain or prefixed (e.g., sha256:abcdef...) per vatesfr plugin docs"
}

# One of the following must be provided:
# - talos_image_path: Path under the Packer http_directory to the Talos raw image (.raw/.raw.zst), e.g. images/talos-worker.raw.zst
# - talos_image_url:  Full external URL to download the Talos raw image directly (e.g., Talos Image Factory)
variable "talos_image_path" {
	type        = string
	description = "Relative path in repo served by Packer HTTP (e.g. images/talos-worker.raw.zst). Leave empty if using talos_image_url."
	default     = ""
}

variable "talos_image_url" {
	type        = string
	description = "Full external URL to Talos raw image (.raw/.raw.zst). If empty, talos_image_path is used."
	default     = ""
}

# Optional: URL to fetch the helper script (dd-talos.sh) during the live ISO phase.
# Leave empty to serve it from Packer's local HTTP server (works on a developer machine).
# In CI/CD, set this to an HTTP(S) URL reachable by the XCP-ng host/VM network (e.g., object storage or a raw Git URL).
variable "dd_script_url" {
	type        = string
	description = "External URL for dd-talos.sh; leave empty to use Packer's local HTTP server during local builds."
	default     = ""
}

# Networks to attach the VM to (first should have DHCP)
variable "network_names" {
	type        = list(string)
	default     = ["Pool-wide network associated with eth0"]
}

# Optional: if true, after build, SSH to host and mark VM as template
variable "convert_to_template_via_ssh" {
	type    = bool
	default = false
}

variable "ssh_to_host_port" {
	type    = number
	default = 22
}

# Optional: path to a private key used for SSH to the XCP host in post-config steps.
# If empty, we attempt password auth via sshpass when available, otherwise we skip post-config.
variable "xcp_ssh_private_key_path" {
	type        = string
	description = "Local path to the SSH private key for connecting to the XCP-ng host (used by shell-local post steps)."
	default     = ""
}

# XCP-ng host SSH port (to communicate with pool master)
variable "remote_ssh_port" {
	type        = number
	description = "SSH port for the XenServer/XCP-ng pool primary"
	default     = 22
}

# Storage Repositories (optional)
variable "sr_name" {
	type        = string
	description = "Name of SR for VM disks (uses default SR if empty)"
	default     = ""
}

variable "sr_iso_name" {
	type        = string
	description = "Name of ISO SR for uploading ISO (uses default ISO SR if empty)"
	default     = ""
}

variable "format" {
	type        = string
	description = "Export format: 'xva', 'xva_compressed', 'vdi_raw', or 'none' to keep the VM on the host"
	default     = "none"
}

variable "output_directory" {
	type        = string
	description = "If exporting, local output directory for artifacts; ignored when format is 'none'"
	default     = ""
}

variable "source_template" {
	type        = string
	description = "XCP-ng VM template to clone for the build (e.g., 'Other install media (UEFI + Secure Boot)')"
	default     = ""
}

# Template Export
 
