TERRAFORM_VERSION=1.13.3

install-terraform:
	@echo "Installing Terraform ${TERRAFORM_VERSION}"
	curl -fsSL https://releases.hashicorp.com/terraform/${TERRAFORM_VERSION}/terraform_${TERRAFORM_VERSION}_linux_amd64.zip -o /tmp/terraform.zip
	unzip -o /tmp/terraform.zip -d /tmp/terraform
	sudo install /tmp/terraform/terraform /usr/local/bin/terraform
	terraform version