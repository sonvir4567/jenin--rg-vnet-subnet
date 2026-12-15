pipeline DIL0
pipeline {
    agent any

    environment {
        ARM_CLIENT_ID       = credentials('azure-client-id')
        ARM_CLIENT_SECRET   = credentials('azure-client-secret')
        ARM_TENANT_ID       = credentials('azure-tenant-id')
        ARM_SUBSCRIPTION_ID = credentials('azure-subscription-id')
    }

    stages {

        stage('Checkout GitHub') {
            steps {
                echo 'GitHub Terraform code downloaded'
            }
        }

        stage('Check Tools') {
            steps {
                bat 'git --version'
                bat 'terraform version'
                bat 'az version'
            }
        }

        stage('Terraform Format') {
            steps {
                bat 'terraform fmt -recursive'
            }
        }

        stage('Terraform Init') {
            steps {
                bat 'terraform init'
            }
        }

        stage('Terraform Validate') {
            steps {
                bat 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                bat 'terraform plan -out=tfplan'
            }
        }

        stage('Approval') {
            steps {
                input message: 'Approve Azure Infrastructure Creation?'
            }
        }

        stage('Terraform Apply') {
            steps {
                bat 'terraform apply -auto-approve tfplan'
            }
        }

        stage('Terraform Output') {
            steps {
                bat 'terraform output'
            }
        }
    }

    post {
        success {
            echo 'Azure Infrastructure Created Successfully!'
        }
        failure {
            echo 'Pipeline failed. Check Jenkins console output.'
        }
    }
}

