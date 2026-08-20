pipeline {

    agent any

    environment {
        TF_VERSION = '1.13.3'
        PATH = "${WORKSPACE}:${env.PATH}"
    }

    stages {

        stage('Install Terraform') {
            steps {
                sh '''
                    echo "Installing Terraform ${TF_VERSION}"

                    curl -fsSL \
                    https://releases.hashicorp.com/terraform/${TF_VERSION}/terraform_${TF_VERSION}_linux_amd64.zip \
                    -o terraform.zip

                    unzip -o terraform.zip

                    chmod +x terraform

                    echo "Terraform installed:"
                    ./terraform version
                '''
            }
        }

        // stage('AWS Identity') {
        //     steps {
        //         withCredentials([
        //             [$class: 'AmazonWebServicesCredentialsBinding',
        //              credentialsId: 'AWS_Creds']
        //         ]) {
        //             sh '''
        //                 aws sts get-caller-identity
        //             '''
        //         }
        //     }
        // }

        stage('Terraform Init') {
            steps {
                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'AWS_Creds']
                ]) {
                    sh '''
                        terraform init -reconfigure
                    '''
                }
            }
        }

        stage('Terraform Validate') {
            steps {
                sh '''
                    terraform validate
                '''
            }
        }

        stage('Terraform Plan') {
            steps {
                withCredentials([
                    [$class: 'AmazonWebServicesCredentialsBinding',
                     credentialsId: 'AWS_Creds']
                ]) {
                    sh '''
                        terraform plan -out=tfplan
                    '''
                }
            }
        }

        stage('Create Artifact') {
            steps {
                sh '''
                    echo "Creating Terraform artifact"

                    mkdir -p /tmp/terraform-artifact

                    cp -r . /tmp/terraform-artifact/

                    rm -rf /tmp/terraform-artifact/.terraform
                    rm -f /tmp/terraform-artifact/terraform.zip
                    rm -f /tmp/terraform-artifact/terraform.tfstate
                    rm -f /tmp/terraform-artifact/terraform.tfstate.backup
                    rm -f /tmp/terraform-artifact/tfplan
                    rm -f /tmp/terraform-artifact/terraform-package.tar.gz
                    rm -f /tmp/terraform-artifact/terraform

                    tar -czf terraform-package.tar.gz \
                        -C /tmp terraform-artifact

                    echo "Artifact created:"
                    ls -lh terraform-package.tar.gz
                '''

                archiveArtifacts artifacts: 'terraform-package.tar.gz',
                                fingerprint: true

                archiveArtifacts artifacts: 'tfplan',
                                fingerprint: true
            }
        }
    }

    post {
        success {
            echo 'Terraform Build completed successfully.'
        }

        failure {
            echo 'Terraform Build failed.'
        }

        always {
            echo 'Terraform Build completed.'
        }
    }
}