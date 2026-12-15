pipeline {
    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
    }

    environment {
        ARM_CLIENT_ID       = credentials('azure-client-id')
        ARM_CLIENT_SECRET   = credentials('azure-client-secret')
        ARM_TENANT_ID       = credentials('azure-tenant-id')
        ARM_SUBSCRIPTION_ID = credentials('azure-subscription-id')
        TF_IN_AUTOMATION    = 'true'
    }

    stages {

        stage('Checkout') {
            steps {
                echo 'Source code already checked out by Jenkins'
                bat 'dir'
            }
        }

        stage('Check Tools') {
            steps {
                bat 'git --version'
                bat 'terraform version'
                bat 'az version'
            }
        }

        stage('Azure Authentication') {
            steps {
                bat 'az login --service-principal --username "%ARM_CLIENT_ID%" --password "%ARM_CLIENT_SECRET%" --tenant "%ARM_TENANT_ID%" --output none'
                bat 'az account set --subscription "%ARM_SUBSCRIPTION_ID%"'
                bat 'az account show --query "{name:name, id:id}" --output table'
            }
        }

        stage('Terraform Format') {
            steps {
                bat 'terraform fmt -check -recursive'
            }
        }

        stage('Terraform Init') {
            steps {
                bat 'terraform init -input=false'
            }
        }

        stage('Terraform Validate') {
            steps {
                bat 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                bat 'terraform plan -input=false -out=tfplan'
            }
        }

        stage('Manual Approval') {
            steps {
                input message: 'Review Terraform Plan. Approve Azure infrastructure creation?'
            }
        }

        stage('Terraform Apply') {
            steps {
                bat 'terraform apply -input=false -auto-approve tfplan'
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
            echo 'SUCCESS: Azure infrastructure deployment completed.'
        }

        failure {
            echo 'FAILED: Check the stage error in Jenkins Console Output.'
        }

        always {
            echo 'Jenkins pipeline execution finished.'
        }
    }
}
