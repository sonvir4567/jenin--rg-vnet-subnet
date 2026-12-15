
pipeline {

    agent any

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

environment {
    ARM_CLIENT_ID = credentials('azure-client-id')
    ARM_CLIENT_SECRET = credentials('azure-client-secret')
    ARM_TENANT_ID = credentials('azure-tenant-id')
    ARM_SUBSCRIPTION_ID = credentials('azure-subscription-id')
}

    stages {

        stage('Checkout GitHub') {
            steps {
                checkout scm

                echo 'GitHub Terraform code downloaded'
            }
        }

        stage('Terraform Format') {
            steps {
                sh 'terraform fmt -check -recursive'
            }
        }

        stage('Terraform Init') {
            steps {
                sh 'terraform init -input=false'
            }
        }

        stage('Terraform Validate') {
            steps {
                sh 'terraform validate'
            }
        }

        stage('Terraform Plan') {
            steps {
                sh '''
                    terraform plan \
                    -input=false \
                    -out=tfplan
                '''
            }
        }

        stage('Approval') {
            steps {
                input message: 'Do you want to create Azure Linux VM?',
                      ok: 'Deploy VM'
            }
        }

        stage('Terraform Apply') {
            steps {
                sh '''
                    terraform apply \
                    -input=false \
                    -auto-approve \
                    tfplan
                '''
            }
        }

        stage('Terraform Output') {
            steps {
                sh 'terraform output'
            }
        }
    }

    post {
        success {
            echo 'Azure Linux VM deployment successful!'
        }

        failure {
            echo 'Pipeline failed. Check Jenkins console output.'
        }
    }
}
