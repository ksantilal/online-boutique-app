// dockerfile images

pipeline {

    agent {
        label 'docker && k8s'
    }

    environment {

        DOCKER_NAMESPACE = 'kapil'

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
            time: 120,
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

                    env.IMAGE_TAG = "${BUILD_NUMBER}-${env.GIT_SHORT_SHA}"

                    currentBuild.displayName =
                        "#${BUILD_NUMBER}-${env.GIT_SHORT_SHA}"

                }

                sh '''
                    echo "IMAGE_TAG=${IMAGE_TAG}"
                '''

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

        stage('Docker Hub Login') {

            steps {

                withCredentials([
                    usernamePassword(
                        credentialsId: 'dockerhub-creds',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_TOKEN'
                    )
                ]) {

                    sh '''
                        set +x

                        mkdir -p "$WORKSPACE/.docker-ci"

                        export DOCKER_CONFIG="$WORKSPACE/.docker-ci"

                        printf '%s\\n' "$DOCKER_TOKEN" | \
                          docker login \
                          --username "$DOCKER_USER" \
                          --password-stdin
                    '''

                }

            }

        }

        stage('Build Docker Images') {

            steps {

                sh '''
                    export DOCKER_CONFIG="$WORKSPACE/.docker-ci"

                    ./jenkins/scripts/container-images.sh \
                      build \
                      "$DOCKER_NAMESPACE" \
                      "$IMAGE_TAG"
                '''

            }

        }

        stage('Verify Local Images') {

            steps {

                sh '''
                    echo "Images created by this CI build:"
                    cat build/images.txt

                    echo
                    docker image ls
                '''

            }

        }

        stage('Push Docker Images') {

            steps {

                sh '''
                    export DOCKER_CONFIG="$WORKSPACE/.docker-ci"

                    ./jenkins/scripts/container-images.sh \
                      push \
                      "$DOCKER_NAMESPACE" \
                      "$IMAGE_TAG"
                '''

            }

        }

        stage('Verify Published Images') {

            steps {

                sh '''
                    export DOCKER_CONFIG="$WORKSPACE/.docker-ci"

                    ./jenkins/scripts/container-images.sh \
                      verify \
                      "$DOCKER_NAMESPACE" \
                      "$IMAGE_TAG"
                '''

            }

        }

        stage('Archive CI Metadata') {

            steps {

                archiveArtifacts(
                    artifacts: 'build/ci-metadata.env,build/images.txt',
                    fingerprint: true
                )

            }

        }

    }

    post {

        always {

            sh '''
                if [ -f build/images.txt ]; then

                    ./jenkins/scripts/container-images.sh \
                      cleanup \
                      "$DOCKER_NAMESPACE" \
                      "${IMAGE_TAG:-unknown}"

                fi
            '''

            sh '''
                export DOCKER_CONFIG="$WORKSPACE/.docker-ci"

                docker logout || true

                rm -rf "$WORKSPACE/.docker-ci"
            '''

        }

        success {

            echo '========================================'

            echo 'CI PIPELINE SUCCESS'

            echo 'Tests passed.'

            echo 'Docker images built.'

            echo 'Docker images published.'

            echo 'Registry verification passed.'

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
