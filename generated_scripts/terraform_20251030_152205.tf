```terraform
terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = ">= 4.51.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

variable "gcp_project_id" {
  description = "The GCP project ID."
  type        = string
}

variable "gcp_region" {
  description = "The GCP region to deploy resources in."
  type        = string
  default     = "us-central1"
}

variable "gcp_zone" {
  description = "The GCP zone to deploy the VM in."
  type        = string
  default     = "us-central1-c"
}

resource "google_compute_network" "vpc_network" {
  name                    = "debian-vm-network"
  auto_create_subnetworks = true
}

resource "google_compute_firewall" "allow_tcp_8080" {
  name    = "allow-tcp-8080"
  network = google_compute_network.vpc_network.name
  
  allow {
    protocol = "tcp"
    ports    = ["8080"]
  }

  source_ranges = ["0.0.0.0/0"]
  target_tags   = ["allow-8080"]
}

resource "google_compute_instance" "vm_instance" {
  name         = "debian-instance"
  machine_type = "e2-medium"
  zone         = var.gcp_zone
  tags         = ["allow-8080"]

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-11"
    }
  }

  network_interface {
    network = google_compute_network.vpc_network.id
    
    access_config {
      // Ephemeral public IP
    }
  }
}
```