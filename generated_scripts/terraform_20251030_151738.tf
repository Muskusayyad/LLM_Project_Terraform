```terraform
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

variable "gcp_project_id" {
  description = "The Google Cloud project ID to deploy resources into."
  type        = string
}

variable "gcp_region" {
  description = "The Google Cloud region for the resources."
  type        = string
  default     = "us-central1"
}

variable "gcp_zone" {
  description = "The Google Cloud zone for the VM instance."
  type        = string
  default     = "us-central1-a"
}

resource "google_compute_firewall" "allow_8080" {
  project = var.gcp_project_id
  name    = "allow-tcp-8080"
  network = "default"

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  target_tags   = ["allow-8080"]
  source_ranges = ["0.0.0.0/0"]
  description   = "Allow incoming TCP traffic on port 8080"
}

resource "google_compute_instance" "debian_vm" {
  project      = var.gcp_project_id
  name         = "debian-vm-instance"
  machine_type = "e2-medium"
  zone         = var.gcp_zone
  tags         = ["allow-8080"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = "default"
    access_config {
      // Ephemeral public IP will be assigned
    }
  }

  service_account {
    scopes = ["https://www.googleapis.com/auth/cloud-platform"]
  }
}

output "vm_public_ip" {
  description = "The public IP address of the VM instance."
  value       = google_compute_instance.debian_vm.network_interface[0].access_config[0].nat_ip
}

output "vm_name" {
  description = "The name of the VM instance."
  value       = google_compute_instance.debian_vm.name
}
```