terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
  required_version = ">= 0.13"
}

provider "yandex" {
  zone      = var.yc_zone
  token     = var.yc_token
  cloud_id  = var.yc_cloud_id
  folder_id = "b1g8r60asks5id3tnddr"
}

//
// Create a new Compute Disk.
//
resource "yandex_compute_disk" "disk" {
  name      = "tf-disk"
  folder_id = "b1g8r60asks5id3tnddr"
  type      = "network-ssd"
  zone      = var.yc_zone
  image_id  = var.image_id
  size      = 20
}

//
// Create a new Compute Instance
//
resource "yandex_compute_instance" "vm" {
  name        = "tf-vm"
  platform_id = "standard-v3"
  zone        = var.yc_zone

  resources {
    cores  = 2
    memory = 4
  }

  boot_disk {
    disk_id = yandex_compute_disk.disk.id
  }

  network_interface {
    subnet_id = yandex_vpc_subnet.subnet.id
    nat       = true
  }

  metadata = {
    ssh-keys = "ubuntu:${var.ssh_public_key}"
  }
}

// Auxiliary resources for Compute Instance
resource "yandex_vpc_network" "network" {
  folder_id = "b1g8r60asks5id3tnddr"
}

resource "yandex_vpc_subnet" "subnet" {
  zone           = var.yc_zone
  network_id     = yandex_vpc_network.network.id
  v4_cidr_blocks = ["192.168.10.0/24"]
}

