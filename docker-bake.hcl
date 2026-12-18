variable "IMAGE_NAME" {
  default = "sinfallas/remote-graphify"
}

variable "PY_VERSION" {
  default = "3.15"
}

variable "BASE_RUNTIME_DISTRO" {
  default = "slim-trixie"
}

variable "UV_VERSION" {
  default = "latest"
}

variable "BUILD_DATE" {
  default = ""
}

variable "HOST_PLATFORM" {
  default = "linux/amd64"
}

variable "PLATFORMS" {
  default = "linux/arm64,linux/amd64"
}

group "default" {
  targets = ["validate"]
}

target "_common" {
  context    = "."
  dockerfile = "Dockerfile"
  pull       = true
  args = {
    PY_VERSION          = PY_VERSION
    BASE_RUNTIME_DISTRO = BASE_RUNTIME_DISTRO
    UV_VERSION          = UV_VERSION
    BUILD_DATE          = BUILD_DATE != "" ? BUILD_DATE : timestamp()
  }
}

target "validate" {
  inherits  = ["_common"]
  platforms = [HOST_PLATFORM]
  tags      = ["${IMAGE_NAME}:validate"]
  output    = ["type=docker,compression=uncompressed"]
}

target "validate-arm64" {
  inherits  = ["_common"]
  platforms = ["linux/arm64"]
  tags      = ["${IMAGE_NAME}:validate-arm64"]
  output    = ["type=docker,compression=uncompressed"]
}

target "release" {
  inherits  = ["_common"]
  platforms = split(",", PLATFORMS)
  tags      = ["${IMAGE_NAME}:latest"]
}
