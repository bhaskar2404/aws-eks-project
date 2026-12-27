// Infrastructure pipeline. Never used for application releases.
pipeline {
    agent none

    parameters {
        choice(name: 'ENVIRONMENT', choices: ['dev', 'staging', 'production'], description: 'Target environment')
        choice(name: 'ACTION', choices: ['plan', 'apply'], description: 'apply works only on the main branch')
    }

    options {
        disableConcurrentBuilds()
        skipDefaultCheckout()
        timestamps()
        buildDiscarder(logRotator(numToKeepStr: '30'))
    }

    environment {
        TF_IN_AUTOMATION = 'true'
        TF_INPUT         = 'false'
        AWS_REGION       = 'us-east-1'
        TF_DIR           = 'terraform'
    }

    stages {
        stage('Check and plan') {
            agent { label 'terraform' }
            stages {
                stage('Checkout') {
                    steps {
                        deleteDir()
                        checkout scm
                    }
                }
                stage('Format') {
                    steps { sh 'terraform -chdir=$TF_DIR fmt -check -recursive' }
                }
                stage('Validate and test') {
                    steps {
                        sh '''
                            terraform -chdir=$TF_DIR init -backend=false
                            terraform -chdir=$TF_DIR validate
                            terraform -chdir=$TF_DIR test
                            terraform -chdir=$TF_DIR/modules/vpc init -backend=false
                            terraform -chdir=$TF_DIR/modules/vpc test
                        '''
                    }
                }
                stage('Plan') {
                    steps {
                        script {
                            tfInit()
                            def code = sh(returnStatus: true, script:
                                'terraform -chdir=$TF_DIR plan -lock-timeout=5m -detailed-exitcode ' +
                                '-var-file=environments/$ENVIRONMENT.tfvars -out=tfplan')
                            // 0 = no changes, 1 = error, 2 = changes
                            if (code == 1) { error('terraform plan failed') }
                            env.HAS_CHANGES = (code == 2).toString()
                            sh 'terraform -chdir=$TF_DIR show -no-color tfplan > plan.txt'
                        }
                        archiveArtifacts artifacts: 'plan.txt'
                        stash name: 'plan', includes: 'terraform/tfplan,terraform/.terraform.lock.hcl'
                    }
                }
            }
        }

        stage('Production approval') {
            when {
                beforeInput true
                allOf {
                    branch 'main'
                    expression { params.ACTION == 'apply' && params.ENVIRONMENT == 'production' && env.HAS_CHANGES == 'true' }
                }
            }
            options { timeout(time: 4, unit: 'HOURS') }
            // No agent here, so waiting does not occupy a build machine.
            input {
                message 'Review plan.txt. Apply to PRODUCTION?'
                ok 'Apply'
                submitter 'infra-approvers'
            }
            steps { echo 'Approved' }
        }

        stage('Apply') {
            when {
                beforeAgent true
                allOf {
                    branch 'main'
                    expression { params.ACTION == 'apply' && env.HAS_CHANGES == 'true' }
                }
            }
            agent { label 'terraform' }
            steps {
                deleteDir()
                checkout scm
                unstash 'plan'
                script { tfInit() }
                // Applies exactly the reviewed plan. Terraform rejects it if state has changed.
                sh 'terraform -chdir=$TF_DIR apply -lock-timeout=5m tfplan'
            }
        }
    }
}

def tfInit() {
    sh '''
        ACCOUNT=$(aws sts get-caller-identity --query Account --output text)
        terraform -chdir=$TF_DIR init -reconfigure \
          -backend-config=environments/$ENVIRONMENT.backend.hcl \
          -backend-config="bucket=orders-tfstate-$ACCOUNT-$AWS_REGION"
    '''
}
