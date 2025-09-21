job "hello-world" {
  datacenters = ["dc1"]
  type = "service"

  group "web" {
    count = 2

    network {
      port "http" {
        static = 8080
      }
    }

    task "webserver" {
      driver = "docker"

      config {
        image = "hashicorp/http-echo"
        args = [
          "-text", "Hello from Nomad!",
          "-listen", ":8080"
        ]
        ports = ["http"]
      }

      resources {
        cpu    = 100 # 100 MHz
        memory = 64  # 64 MB
      }

      service {
        name = "hello-world"
        tags = ["web"]
        port = "http"

        check {
          type     = "http"
          path     = "/"
          interval = "10s"
          timeout  = "2s"
        }
      }
    }
  }
}