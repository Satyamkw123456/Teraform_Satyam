 provider "aws" {
  region = "ap-southeast-2"
 }

 resource "aws_s3_bucket" "tf_state" {
  bucket = "satyam-tf-state-213102790305"
  

  tags = {
    Name        = "My bucket"
   }
 }
 resource "aws_s3_bucket_versioning" "tf_state_versioning" {
  bucket = aws_s3_bucket.tf_state.id

  versioning_configuration {
    status = "Enabled"
  }
 }