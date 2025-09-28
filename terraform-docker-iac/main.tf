# main.tf

# 1. Terraform Block: Specify the required provider
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0" # Use a compatible version
    }
  }
}

# 2. Provider Block: Configure the Docker provider
# The 'host' may vary based on your OS/Docker setup.
# For Docker Desktop on Windows/Mac, or Linux, it often defaults correctly or uses the Unix socket.
provider "docker" {} 

# For Windows/Docker Desktop users who configured it to expose the daemon:
/*
provider "docker" {
  host = "tcp://localhost:2375" 
}
*/

# 3. Resource: Pull a Docker image (e.g., NGINX)
# This ensures the image is available locally before the container is created.
resource "docker_image" "nginx_image" {
  name         = "nginx:latest"
  keep_locally = true # Keep the image after terraform destroy
}

# 4. Resource: Create and run a Docker container
resource "docker_container" "webserver_container" {
  name  = "terraform-nginx-webserver"
  image = docker_image.nginx_image.name

  # Expose port 80 in the container to port 8088 on the host
  ports {
    internal = 80
    external = 8088
  }

  # Ensure the container is kept running
  must_run = true
}

# 5. Output: Display the container's name after creation
output "container_name" {
  value = docker_container.webserver_container.name
  description = "The name of the provisioned Docker container."
}