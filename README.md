# Terraform Static Website on AWS EC2 with rsync

This project provisions an AWS EC2 instance with nginx to serve a static website. You can update the website using rsync from your local machine.

## Structure
- `terraform/` — All Terraform configuration files
- `site/` — Your static website (HTML, CSS, images, etc.)

## Usage

### 1. Prerequisites
- AWS account and credentials
- **SSH key pair imported to AWS (see below)**
- Terraform installed

#### Generate and Import SSH Key
You need an SSH key to access your EC2 instance. If you don't have one, run:
```sh
ssh-keygen -t rsa -b 4096 -f ~/.ssh/my-terraform-key -N ""
aws ec2 import-key-pair --key-name my-terraform-key --public-key-material fileb://~/.ssh/my-terraform-key.pub
```
Set `key_name = "my-terraform-key"` in your Terraform variables.

### 2. Deploy Infrastructure
```sh
cd terraform
terraform init
terraform apply
```

### 3. Upload Your Static Site
Replace `<public_ip>` with your EC2 instance's public IP:
```sh
rsync -avz -e "ssh -i ~/.ssh/my-terraform-key" --rsync-path="sudo rsync" ../site/ ubuntu@<public_ip>:/var/www/html/
```

### 4. View Your Site
Go to `http://<public_ip>/` in your browser.

## Security
- **Do NOT commit your private SSH key or AWS credentials.**
- Terraform state files are not tracked in git (see `.gitignore`).

## Notes
- The EC2 instance is configured to allow SSH and HTTP (ports 22 and 80).
- You can use a file watcher to auto-rsync on local changes.

---

**Happy Hosting!**