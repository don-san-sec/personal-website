terraform {
  backend "s3" {
    bucket  = "tf-state-donsan-personal-web"
    key     = "terraform.tfstate"
    region  = "us-east-1"
    encrypt = true
  }
}

terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}
