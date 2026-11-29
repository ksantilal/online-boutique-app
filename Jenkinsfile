// Online Boutique Jenkins CI Pipeline
pipeline {

    agent {
        label 'docker && k8s'
    }

    options {

        skipDefaultCheckout(true)

        disableConcurrentBuilds()

        buildDiscarder(
            logRotator(
                numToKeepStr: '20'
            )
        )

        timeout(
            time: 45,
            unit: 'MINUTES'
        )

    }

    stages {

        stage('Checkout') {

            steps {

                deleteDir()

                checkout scm

            }

        }

        stage('Build Metadata') {

            steps {

                sh './jenkins/scripts/generate-build-metadata.sh'

                script {

                    env.GIT_SHORT_SHA = sh(
                        script: 'git rev-parse --short=8 HEAD',
                        returnStdout: true
                    ).trim()

                    currentBuild.displayName =
                        "#${BUILD_NUMBER}-${env.GIT_SHORT_SHA}"

                }

            }

        }

        stage('Repository Validation') {

            steps {

                sh './jenkins/scripts/validate-repository.sh'

            }

        }

        stage('Kubernetes Manifest Validation') {

            steps {

                sh '''
                    kubectl apply \
                      --dry-run=client \
                      -n online-boutique \
                      -f release/kubernetes-manifests.yaml
                '''

            }

        }

        stage('Unit Tests') {

            steps {

                sh './jenkins/scripts/run-unit-tests.sh'

            }

        }

        stage('Archive CI Metadata') {

            steps {

                archiveArtifacts(
                    artifacts: 'build/ci-metadata.env',
                    fingerprint: true
                )

            }

        }

    }

    post {

        success {

            echo '========================================'

            echo 'CI PIPELINE SUCCESS'

            echo 'Repository validation passed.'

            echo 'Kubernetes manifest validation passed.'

            echo 'Unit tests passed.'

            echo '========================================'

        }

        failure {

            echo '========================================'

            echo 'CI PIPELINE FAILED'

            echo 'Review the failed Jenkins stage.'

            echo '========================================'

        }

    }

}
