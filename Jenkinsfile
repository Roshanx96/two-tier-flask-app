
pipeline {
    agent any

    // ==========================================
    // GLOBAL ENVIRONMENT VARIABLES
    // ==========================================
    environment {
        GITHUB_CREDENTIALS = 'Github-cred'
        DOCKER_CREDENTIALS = 'Dockerhub-cred'

        DOCKERHUB_USERNAME = 'roshanx'
        GITHUB_REPO = 'https://github.com/Roshanx96/two-tier-flask-app.git'

        IMAGE_NAME = 'flask-app'
        IMAGE_TAG = "${BUILD_NUMBER}"

        SONAR_PROJECT_KEY = 'flask-app'
        SONAR_PROJECT_NAME = 'Flask Application'

        // MAIN BRANCH CONFIGURATION
        DEPLOYMENT_ENV = 'production'
        APP_PORT = '5000'
        REPLICAS = '3'
        NOTIFICATION_EMAIL = 'devops-team@gmail.com'
    }

    options {
        timestamps()
        disableConcurrentBuilds()
        buildDiscarder(logRotator(
            numToKeepStr: '10',
            artifactNumToKeepStr: '5'
        ))
        timeout(time: 30, unit: 'MINUTES')
    }

    stages {

        // ==========================================
        // 1. CHECKOUT SOURCE CODE
        // ==========================================
        stage('Checkout Code') {
            steps {
                git branch: 'main',
                    credentialsId: "${GITHUB_CREDENTIALS}",
                    url: "${GITHUB_REPO}"

                sh 'git log -1 --oneline'
            }
        }

        // ==========================================
        // 2. PARALLEL SECURITY SCANS
        // ==========================================
        stage('Security Scans') {
            parallel {

                stage('Trivy Filesystem Scan') {
                    steps {
                        sh '''
                            trivy fs . \
                            --exit-code 1 \
                            --severity HIGH,CRITICAL \
                            --format table \
                            --output trivy-fs-report.txt || true
                        '''
                    }
                    post {
                        always {
                            archiveArtifacts(
                                artifacts: 'trivy-fs-report.txt',
                                allowEmptyArchive: true
                            )
                        }
                    }
                }

                stage('OWASP Dependency Check') {
                    steps {
                        script {
                            def depCheckHome =
                                tool 'OWASP-Dependency-Check'

                            sh """
                                ${depCheckHome}/bin/dependency-check.sh \
                                --project flask-app \
                                --scan . \
                                --format ALL
                            """
                        }
                    }
                    post {
                        always {
                            dependencyCheckPublisher(
                                pattern: 'dependency-check-report.xml'
                            )

                            archiveArtifacts(
                                artifacts: 'dependency-check-report.html',
                                allowEmptyArchive: true
                            )
                        }
                    }
                }
            }
        }

        // ==========================================
        // 3. SONARQUBE CODE ANALYSIS
        // ==========================================
        stage('SonarQube Analysis') {
            steps {
                script {
                    def scannerHome = tool(
                        name: 'SonarScanner',
                        type: 'hudson.plugins.sonar.SonarRunnerInstallation'
                    )

                    withSonarQubeEnv('SonarQube') {
                        sh """
                            ${scannerHome}/bin/sonar-scanner \
                            -Dsonar.projectKey=${SONAR_PROJECT_KEY} \
                            -Dsonar.projectName='${SONAR_PROJECT_NAME}' \
                            -Dsonar.sources=. \
                            -Dsonar.exclusions='**/.git/**,**/.venv/**,**/venv/**'
                        """
                    }
                }
            }
        }

        // ==========================================
        // 4. QUALITY GATE
        // ==========================================
        stage('SonarQube Quality Gate') {
            steps {
                timeout(time: 5, unit: 'MINUTES') {
                    waitForQualityGate abortPipeline: true
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                    -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} \
                    -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest \
                    .
                '''
            }
        }

        stage('Trivy Image Scan') {
            steps {
                sh '''
                    trivy image \
                    --exit-code 1 \
                    --severity HIGH,CRITICAL \
                    --format table \
                    --output trivy-image-report.txt \
                    ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} || true
                '''
            }
            post {
                always {
                    archiveArtifacts(
                        artifacts: 'trivy-image-report.txt',
                        allowEmptyArchive: true
                    )
                }
            }
        }

        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                    -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} \
                    -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest \
                    .
                '''
            }
        }

        stage('Trivy Image Scan') {
            steps {
                sh '''
                    trivy image \
                    --exit-code 1 \
                    --severity HIGH,CRITICAL \
                    --format table \
                    --output trivy-image-report.txt \
                    ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} || true
                '''
            }
            post {
                always {
                    archiveArtifacts(
                        artifacts: 'trivy-image-report.txt',
                        allowEmptyArchive: true
                    )
                }
            }
        }

        // ==========================================
        // 5. DOCKER IMAGE BUILD
        // ==========================================
        stage('Build Docker Image') {
            steps {
                sh '''
                    docker build \
                    -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} \
                    -t ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest \
                    .
                '''
            }
        }

        // ==========================================
        // 6. DOCKER IMAGE SECURITY SCAN
        // ==========================================
        stage('Trivy Image Scan') {
            steps {
                sh '''
                    trivy image \
                    --exit-code 1 \
                    --severity HIGH,CRITICAL \
                    --format table \
                    --output trivy-image-report.txt \
                    ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG} || true
                '''
            }
            post {
                always {
                    archiveArtifacts(
                        artifacts: 'trivy-image-report.txt',
                        allowEmptyArchive: true
                    )
                }
            }
        }

        // ==========================================
        // 7. DOCKER HUB LOGIN
        // ==========================================
        stage('Docker Login') {
            steps {
                withCredentials([
                    usernamePassword(
                        credentialsId: "${DOCKER_CREDENTIALS}",
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )
                ]) {
                    sh '''
                        echo "$DOCKER_PASS" |
                        docker login -u "$DOCKER_USER" --password-stdin
                    '''
                }
            }
        }

        // ==========================================
        // 8. PUSH IMAGE TO DOCKER HUB
        // ==========================================
        stage('Push Docker Image') {
            steps {
                sh '''
                    docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}
                    docker push ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:latest
                '''
            }
        }

        // ==========================================
        // 9. DEPLOY USING DOCKER COMPOSE
        // ==========================================
        stage('Deploy Application') {
            steps {
                sh '''
                    echo "Deploying to Production Environment"

                    docker compose down || true

                    docker compose up -d \
                    --pull never \
                    --no-build
                '''
            }
        }

        stage('Verify Deployment') {
            steps {
                sh '''
                    docker compose ps

                    for i in $(seq 1 12); do
                        if curl -fsS http://localhost:${APP_PORT}/health; then
                            echo "Production application is healthy!"
                            exit 0
                        fi
                        sleep 5
                    done

                    docker compose logs --tail=100
                    exit 1
                '''
            }
        }
    }

    // ==========================================
    // POST BUILD ACTIONS
    // ==========================================
    post {
        success {
            echo "Production Flask Application Deployed Successfully!"
            echo "Environment: ${DEPLOYMENT_ENV}"
            echo "Replicas: ${REPLICAS}"
            echo "Docker Image: ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}"
        }

        success {
            echo "Flask Application CI/CD Pipeline Successful!"
            echo "Docker Image: ${DOCKERHUB_USERNAME}/${IMAGE_NAME}:${IMAGE_TAG}"
        }

        failure {
            echo "Production Flask Pipeline Failed!"
        }

        always {
            sh 'docker logout || true'
            echo "Production Pipeline Execution Completed."
        }
    }
}
