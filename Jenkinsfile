pipeline {
    agent any
    triggers { githubPush() }

    environment {
        NET = 'app-net'
        TAG = "${env.BUILD_NUMBER}"
    }

    stages {
        stage('Build images') {
            steps {
                sh '''
                    docker build -t myapp-backend:${TAG}  -t myapp-backend:latest  ./backend
                    docker build -t myapp-frontend:${TAG} -t myapp-frontend:latest ./frontend
                '''
            }
        }

        stage('Deploy') {
            steps {
                withCredentials([
                    file(credentialsId: 'database-env', variable: 'DB_ENV'),
                    file(credentialsId: 'backend-env',  variable: 'BACKEND_ENV'),
                    file(credentialsId: 'frontend-env', variable: 'FRONTEND_ENV')
                ]) {
                    sh '''
                        docker network inspect ${NET} >/dev/null 2>&1 || docker network create ${NET}
                        docker volume inspect pgdata  >/dev/null 2>&1 || docker volume create pgdata

                        if ! docker ps -a --format '{{.Names}}' | grep -qx db; then
                            docker run -d --name db --network ${NET} \
                              --env-file "$DB_ENV" \
                              -v pgdata:/var/lib/postgresql/data \
                              --restart unless-stopped postgres:16-alpine
                        else
                            docker start db || true
                        fi

                        docker rm -f backend || true
                        docker run -d --name backend --network ${NET} \
                          --env-file "$BACKEND_ENV" \
                          -p 127.0.0.1:5000:5000 --restart unless-stopped \
                          myapp-backend:${TAG}

                        docker rm -f frontend || true
                        docker run -d --name frontend --network ${NET} \
                          --env-file "$FRONTEND_ENV" \
                          -p 127.0.0.1:3000:80 --restart unless-stopped \
                          myapp-frontend:${TAG}
                    '''
                }
            }
        }

        stage('Health check') {
            steps {
                sh '''
                    for i in $(seq 1 15); do
                        curl -fs http://127.0.0.1:5000/health && exit 0
                        sleep 2
                    done
                    echo "Backend health check failed"; docker logs backend; exit 1
                '''
            }
        }
    }

    post { success { sh 'docker image prune -f' } }
}
