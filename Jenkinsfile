// Pipeline unique de SmartCampus : admin, etudiant et professeur.
// Fonctionne sur un agent Windows (bat) comme sur un agent Linux (sh).

def executer(String commande) {
    if (isUnix()) {
        sh commande
    } else {
        bat commande
    }
}

// Les quatre images du projet et le dossier de leur Dockerfile
def imagesDocker() {
    return [
        [nom: 'smartcampus-admin',    dossier: 'admin'],
        [nom: 'smartcampus-frontend', dossier: 'admin/auth-admin/frontend'],
        [nom: 'smartcampus-etudiant', dossier: 'etudiant'],
        [nom: 'smartcampus-prof',     dossier: 'professeur']
    ]
}

pipeline {
    agent any

    options {
        skipDefaultCheckout(true)
        disableConcurrentBuilds()
        buildDiscarder(logRotator(numToKeepStr: '10'))
    }

    // Noms a creer dans Jenkins : Administrer Jenkins > Tools
    tools {
        maven 'Maven'
        jdk 'JDK 21'
    }

    parameters {
        booleanParam(name: 'IMAGES', defaultValue: false,
            description: 'Construire les quatre images Docker')
        booleanParam(name: 'PUBLIER', defaultValue: false,
            description: 'Envoyer les images sur Docker Hub (avec IMAGES)')
        string(name: 'COMPTE_DOCKERHUB', defaultValue: '',
            description: 'Compte Docker Hub, obligatoire pour PUBLIER')
        booleanParam(name: 'DEPLOYER', defaultValue: false,
            description: 'Deployer dans Kubernetes (avec IMAGES)')
    }

    environment {
        IMAGE_TAG = "1.${env.BUILD_NUMBER}"
        IMAGE_PREFIX = "${params.COMPTE_DOCKERHUB ? params.COMPTE_DOCKERHUB + '/' : ''}"
    }

    stages {
        stage('Checkout') {
            steps {
                deleteDir()
                checkout scm
            }
        }

        stage('Build') {
            steps {
                executer 'mvn -B clean package -DskipTests'
            }
        }

        stage('Test') {
            steps {
                executer 'mvn -B test'
            }
            post {
                always {
                    junit testResults: '**/target/surefire-reports/*.xml'
                }
            }
        }

        stage('Docker Build') {
            when { expression { params.IMAGES } }
            steps {
                // docker build et non docker compose : Jenkins lance en service Windows n'a pas le plugin compose
                script {
                    imagesDocker().each { image ->
                        executer "docker build -t ${env.IMAGE_PREFIX ?: ''}${image.nom}:${env.IMAGE_TAG} ${image.dossier}"
                    }
                }
            }
        }

        stage('Docker Push') {
            when { expression { params.IMAGES && params.PUBLIER } }
            steps {
                script {
                    if (!params.COMPTE_DOCKERHUB) {
                        error 'Renseigner COMPTE_DOCKERHUB pour publier les images.'
                    }
                    withCredentials([usernamePassword(
                        credentialsId: 'dockerhub',
                        usernameVariable: 'DOCKER_USER',
                        passwordVariable: 'DOCKER_PASS'
                    )]) {
                        if (isUnix()) {
                            sh 'echo "$DOCKER_PASS" | docker login --username "$DOCKER_USER" --password-stdin'
                        } else {
                            powershell '$env:DOCKER_PASS | docker login --username $env:DOCKER_USER --password-stdin; exit $LASTEXITCODE'
                        }
                        imagesDocker().each { image ->
                            executer "docker push ${env.IMAGE_PREFIX ?: ''}${image.nom}:${env.IMAGE_TAG}"
                        }
                    }
                }
            }
            post {
                always { executer 'docker logout' }
            }
        }

        stage('Deploy Kubernetes') {
            when { expression { params.IMAGES && params.DEPLOYER } }
            steps {
                script {
                    // Les manifestes restent la reference ; seule la version de l'image est remplacee
                    ['configmap', 'admin', 'etudiant', 'professeur', 'frontend'].each { nom ->
                        def manifeste = readFile("k8s/${nom}.yaml")
                            .replace('image: smartcampus-', "image: ${env.IMAGE_PREFIX ?: ''}smartcampus-")
                            .replace("smartcampus-${nom == 'professeur' ? 'prof' : nom}:1.0", "smartcampus-${nom == 'professeur' ? 'prof' : nom}:${env.IMAGE_TAG}")
                        writeFile file: "target/k8s/${nom}.yaml", text: manifeste
                    }
                    withCredentials([file(credentialsId: 'docker-desktop-kubeconfig', variable: 'KUBECONFIG')]) {
                        executer 'kubectl get secret smartcampus-db'
                        executer 'kubectl apply -f target/k8s'
                        ['admin', 'etudiant', 'prof', 'frontend'].each { nom ->
                            executer "kubectl rollout status deployment/smartcampus-${nom} --timeout=300s"
                        }
                    }
                }
            }
        }
    }

    post {
        success {
            archiveArtifacts artifacts: '**/target/*.jar', fingerprint: true
        }
        failure {
            echo 'Echec : ouvrir la Console Output et lire le premier stage en rouge.'
        }
    }
}
