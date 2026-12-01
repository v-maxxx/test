pipeline {
  agent any
  options { timestamps() }
  environment {
    IMAGE_NAME = 'vmaxxx/container-security-web'
    IMAGE      = "${IMAGE_NAME}:${env.BUILD_NUMBER}"
    NAMESPACE  = 'webapp'
    PATH       = "/snap/bin:/usr/local/bin:${env.PATH}"
  }
  stages {
    stage('Checkout') {
      steps { checkout scm }
    }
    stage('Build image') {
      steps { sh 'docker build -t $IMAGE .' }
    }
    stage('Trivy scan') {
      steps {
        sh 'trivy image --timeout 20m --scanners vuln --exit-code 1 --severity HIGH,CRITICAL --ignore-unfixed --skip-version-check $IMAGE'
      }
    }
    stage('Push to Docker Hub') {
      steps {
        withCredentials([usernamePassword(credentialsId: 'dockerhub-creds',
                                          usernameVariable: 'DH_USER',
                                          passwordVariable: 'DH_TOKEN')]) {
          sh '''
            echo "$DH_TOKEN" | docker login -u "$DH_USER" --password-stdin
            docker push $IMAGE
          '''
        }
      }
    }
    stage('Deploy to Kubernetes') {
      steps {
        withCredentials([file(credentialsId: 'kubeconfig', variable: 'KUBECONFIG')]) {
          sh '''
            kubectl apply -f k8s/service.yaml
            sed "s|image: .*|image: $IMAGE|" k8s/deployment.yaml | kubectl apply -f -
            kubectl rollout status deployment/webapp -n $NAMESPACE --timeout=120s
          '''
        }
      }
    }
  }
  post {
    always { sh 'docker logout || true' }
  }
}
