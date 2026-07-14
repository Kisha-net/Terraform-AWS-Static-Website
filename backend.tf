terraform {
  backend "s3" {
    bucket = "antoinette-tsate-bucket"
    key    = "terraform/backend" //path
    region = "us-east-1"
  }
}