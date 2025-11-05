```terraform
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.51.0"
    }
  }
}

variable "project_id" {
  description = "The GCP project ID to deploy resources into."
  type        = string
}

variable "region" {
  description = "The GCP region to deploy resources into."
  type        = string
  default     = "us-central1"
}

variable "zone" {
  description = "The GCP zone to deploy resources into."
  type        = string
  default     = "us-central1-a"
}

provider "google" {
  project = var.project_id
  region  = var.region
}

resource "google_compute_network" "vpc_network" {
  name                    = "debian-vm-network"
  auto_create_subnetworks = false
}

resource "google_compute_subnetwork" "default_subnet" {
  name          = "debian-vm-subnet"
  ip_cidr_range = "10.0.1.0/24"
  region        = var.region
  network       = google_compute_network.vpc_network.id
}

resource "google_compute_firewall" "allow_http_8080" {
  name    = "allow-http-8080"
  network = google_compute_network.vpc_network.name
  direction = "INGRESS"

  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["web-server-8080"]
}

resource "google_compute_instance" "vm_instance" {
  name         = "debian-instance"
  machine_type = "e2-medium"
  zone         = var.zone
  tags         = ["web-server-8080"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network    = google_compute_network.vpc_network.id
    subnetwork = google_compute_subnetwork.default_subnet.id
    access_config {
      // Ephemeral public IP
    }
  }

  metadata_startup_script = <<-EOT
    #!/bin/bash
    echo "Hello, World" > index.html
    nohup python3 -m http.server 8080 &
  EOT

  service_account {
    scopes = ["cloud-platform"]
  }
}

output "instance_name" {
  description = "The name of the VM instance."
  value       = google_compute_instance.vm_instance.name
}

output "instance_external_ip" {
  description = "The external IP address of the VM instance."
  value       = google_compute_instance.vm_instance.network_interface[0].access_config[0].nat_ip
}
```