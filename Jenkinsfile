
pipeline {

    agent {
        label 'linux'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        skipDefaultCheckout(true)
    }

    environment {

        ARM_CLIENT_ID = credentials('AZURE_CLIENT_ID')

        ARM_CLIENT_SECRET = credentials('AZURE_CLIENT_SECRET')

        ARM_TENANT_ID = credentials('AZURE_TENANT_ID')

        ARM_SUBSCRIPTION_ID = credentials('AZURE_SUBSCRIPTION_ID')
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
